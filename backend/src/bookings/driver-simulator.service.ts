import { Injectable, Logger } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { Interval } from '@nestjs/schedule';
import { DriversService } from '../drivers/drivers.service';
import { haversineKm } from '../maps/maps.service';
import { NotificationType } from '../notifications/notification.entity';
import { NotificationsService } from '../notifications/notifications.service';
import { BookingStatus } from './booking.entity';
import { BookingsService, todayIso } from './bookings.service';

const TICK_MS = 5000;
/** Seconds before a simulated driver accepts a pending booking. */
const ACCEPT_AFTER_S = 10;
/** Distance a simulated driver covers each tick (~36 km/h). */
const STEP_KM = 0.05;

/**
 * Demo helper (SIMULATE_DRIVERS=true) standing in for the future driver app:
 *  - drivers accept pending bookings after a few seconds,
 *  - the driver of each upcoming confirmed booking drives towards the pickup point,
 *    so the tracking screen shows a moving car.
 */
@Injectable()
export class DriverSimulatorService {
  private readonly logger = new Logger(DriverSimulatorService.name);
  private readonly enabled: boolean;
  private readonly arrivingNotified = new Set<string>();
  private running = false;

  constructor(
    config: ConfigService,
    private readonly bookings: BookingsService,
    private readonly drivers: DriversService,
    private readonly notifications: NotificationsService,
  ) {
    this.enabled = config.get('SIMULATE_DRIVERS', 'false') === 'true';
    if (this.enabled) this.logger.log('Driver simulator is ON');
  }

  @Interval(TICK_MS)
  async tick() {
    if (!this.enabled || this.running) return;
    this.running = true;
    try {
      await this.acceptPending();
      await this.moveDrivers();
    } catch (err) {
      this.logger.error((err as Error).message);
    } finally {
      this.running = false;
    }
  }

  private async acceptPending() {
    const pending = await this.bookings.findByStatus([BookingStatus.Pending]);
    for (const b of pending) {
      if (Date.now() - b.createdAt.getTime() < ACCEPT_AFTER_S * 1000) continue;
      b.status = BookingStatus.Confirmed;
      await this.bookings.save(b);
      await this.notifications.notify(
        b.parentId,
        NotificationType.BookingConfirmed,
        'Booking Confirmed',
        `${b.driver.name} accepted your booking on ${b.date} at ${b.time}.`,
      );
    }
  }

  private async moveDrivers() {
    const confirmed = await this.bookings.findByStatus([BookingStatus.Confirmed]);
    const today = todayIso();
    const movedDrivers = new Set<string>();

    // One booking per driver: the earliest upcoming one.
    for (const b of confirmed) {
      if (b.date < today || movedDrivers.has(b.driverId)) continue;
      movedDrivers.add(b.driverId);

      const from = { lat: b.driver.latitude, lng: b.driver.longitude };
      const to = { lat: b.pickupLat, lng: b.pickupLng };
      const remaining = haversineKm(from, to);
      if (remaining < 0.01) continue;

      const t = Math.min(1, STEP_KM / remaining);
      await this.drivers.updateLocation(b.driverId, {
        latitude: from.lat + (to.lat - from.lat) * t,
        longitude: from.lng + (to.lng - from.lng) * t,
      });

      if (remaining - STEP_KM < 0.5 && !this.arrivingNotified.has(b.id)) {
        this.arrivingNotified.add(b.id);
        await this.notifications.notify(
          b.parentId,
          NotificationType.DriverArriving,
          'Driver Arriving',
          `${b.driver.name} is almost at the pickup point.`,
        );
      }
    }
  }
}
