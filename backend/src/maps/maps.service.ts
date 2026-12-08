import { Injectable, Logger } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';

export interface LatLng {
  lat: number;
  lng: number;
}

export interface RouteEstimate {
  distanceKm: number;
  etaMinutes: number;
  /** "google" when the Distance Matrix API answered, "estimate" for the offline fallback. */
  source: 'google' | 'estimate';
}

/** Approximate city centres, used when no Google Maps key is configured. */
const CITY_CENTERS: Record<string, LatLng> = {
  tunis: { lat: 36.8065, lng: 10.1815 },
  ariana: { lat: 36.8625, lng: 10.1956 },
  manouba: { lat: 36.8101, lng: 10.0956 },
  'ben arous': { lat: 36.7531, lng: 10.2189 },
  'la marsa': { lat: 36.8782, lng: 10.3247 },
  sousse: { lat: 35.8256, lng: 10.6084 },
  sfax: { lat: 34.7406, lng: 10.7603 },
  monastir: { lat: 35.7643, lng: 10.8113 },
  nabeul: { lat: 36.4561, lng: 10.7376 },
  bizerte: { lat: 37.2744, lng: 9.8739 },
};

const DEFAULT_CENTER = CITY_CENTERS.tunis;
const AVERAGE_CITY_SPEED_KMH = 30;
/** Roads are longer than a straight line; a usual rule of thumb is ~1.3x. */
const ROAD_FACTOR = 1.3;

@Injectable()
export class MapsService {
  private readonly logger = new Logger(MapsService.name);
  private readonly apiKey: string;

  constructor(config: ConfigService) {
    this.apiKey = config.get<string>('GOOGLE_MAPS_API_KEY', '');
    if (!this.apiKey) {
      this.logger.warn('GOOGLE_MAPS_API_KEY is not set: using offline geocoding/ETA estimates');
    }
  }

  get usesGoogle() {
    return !!this.apiKey;
  }

  /** Address -> coordinates. Uses the Google Geocoding API, falls back to a known city centre. */
  async geocode(address: string, fallbackCity?: string): Promise<LatLng> {
    if (this.apiKey) {
      try {
        const url = new URL('https://maps.googleapis.com/maps/api/geocode/json');
        url.searchParams.set('address', address);
        url.searchParams.set('region', 'tn');
        url.searchParams.set('key', this.apiKey);
        const res = await fetch(url);
        const body = (await res.json()) as { status: string; results: { geometry: { location: LatLng } }[] };
        if (body.status === 'OK' && body.results.length) {
          return body.results[0].geometry.location;
        }
        this.logger.warn(`Geocoding "${address}" returned ${body.status}`);
      } catch (err) {
        this.logger.error(`Geocoding failed: ${(err as Error).message}`);
      }
    }
    return this.cityCenter(`${address} ${fallbackCity ?? ''}`);
  }

  /** Driving distance and time from origin to destination (Google Distance Matrix, or an estimate). */
  async route(origin: LatLng, destination: LatLng): Promise<RouteEstimate> {
    if (this.apiKey) {
      try {
        const url = new URL('https://maps.googleapis.com/maps/api/distancematrix/json');
        url.searchParams.set('origins', `${origin.lat},${origin.lng}`);
        url.searchParams.set('destinations', `${destination.lat},${destination.lng}`);
        url.searchParams.set('departure_time', 'now');
        url.searchParams.set('key', this.apiKey);
        const res = await fetch(url);
        const body = (await res.json()) as {
          status: string;
          rows: { elements: { status: string; distance: { value: number }; duration: { value: number }; duration_in_traffic?: { value: number } }[] }[];
        };
        const el = body.rows?.[0]?.elements?.[0];
        if (body.status === 'OK' && el?.status === 'OK') {
          const seconds = el.duration_in_traffic?.value ?? el.duration.value;
          return {
            distanceKm: round(el.distance.value / 1000, 1),
            etaMinutes: Math.max(1, Math.round(seconds / 60)),
            source: 'google',
          };
        }
        this.logger.warn(`Distance Matrix returned ${body.status}/${el?.status}`);
      } catch (err) {
        this.logger.error(`Distance Matrix failed: ${(err as Error).message}`);
      }
    }
    const km = haversineKm(origin, destination) * ROAD_FACTOR;
    return {
      distanceKm: round(km, 1),
      etaMinutes: Math.max(1, Math.round((km / AVERAGE_CITY_SPEED_KMH) * 60)),
      source: 'estimate',
    };
  }

  cityCenter(text: string): LatLng {
    const lower = text.toLowerCase();
    const match = Object.keys(CITY_CENTERS)
      .sort((a, b) => b.length - a.length)
      .find((city) => lower.includes(city));
    return match ? CITY_CENTERS[match] : DEFAULT_CENTER;
  }
}

export function haversineKm(a: LatLng, b: LatLng): number {
  const R = 6371;
  const dLat = toRad(b.lat - a.lat);
  const dLng = toRad(b.lng - a.lng);
  const h = Math.sin(dLat / 2) ** 2 + Math.cos(toRad(a.lat)) * Math.cos(toRad(b.lat)) * Math.sin(dLng / 2) ** 2;
  return 2 * R * Math.asin(Math.sqrt(h));
}

const toRad = (deg: number) => (deg * Math.PI) / 180;
const round = (n: number, digits: number) => Math.round(n * 10 ** digits) / 10 ** digits;
