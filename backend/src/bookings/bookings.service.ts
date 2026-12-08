import { BadRequestException, Injectable, NotFoundException } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { In, Repository } from 'typeorm';
import { ChildrenService } from '../children/children.service';
import { DriversService } from '../drivers/drivers.service';
import { MapsService } from '../maps/maps.service';
import { NotificationType } from '../notifications/notification.entity';
import { NotificationsService } from '../notifications/notifications.service';
import { Booking, BookingStatus } from './booking.entity';
import { CreateBookingDto } from './dto/booking.dto';

@Injectable()
export class BookingsService {
  constructor(
    @InjectRepository(Booking) private readonly repo: Repository<Booking>,
    private readonly drivers: DriversService,
    private readonly children: ChildrenService,
    private readonly maps: MapsService,
    private readonly notifications: NotificationsService,
  ) {}

  findAll(parentId: string) {
    return this.repo.find({ where: { parentId }, order: { date: 'DESC', time: 'DESC' } });
  }

  async findOne(parentId: string, id: string) {
    const booking = await this.repo.findOneBy({ id, parentId });
    if (!booking) throw new NotFoundException('Booking not found');
    return booking;
  }

  async create(parentId: string, dto: CreateBookingDto) {
    const driver = await this.drivers.findOne(dto.driverId);
    const child = await this.children.findOne(parentId, dto.childId);

    if (dto.date < todayIso()) throw new BadRequestException('The booking date is in the past');
    if (dto.time < driver.availableFrom || dto.time > driver.availableTo) {
      throw new BadRequestException(
        `${driver.name} is only available between ${driver.availableFrom} and ${driver.availableTo}`,
      );
    }

    const pickup =
      dto.pickupLat !== undefined && dto.pickupLng !== undefined
        ? { lat: dto.pickupLat, lng: dto.pickupLng }
        : await this.maps.geocode(dto.pickupAddress, driver.city);
    const destination = await this.maps.geocode(dto.destination, driver.city);

    const booking = await this.repo.save(
      this.repo.create({
        parentId,
        driverId: driver.id,
        childId: child.id,
        pickupAddress: dto.pickupAddress.trim(),
        destination: dto.destination.trim(),
        pickupLat: pickup.lat,
        pickupLng: pickup.lng,
        destinationLat: destination.lat,
        destinationLng: destination.lng,
        date: dto.date,
        time: dto.time,
        notes: dto.notes ?? '',
      }),
    );

    await this.notifications.notify(
      parentId,
      NotificationType.BookingCreated,
      'Booking Sent',
      `Your request for ${child.name} was sent to ${driver.name}.`,
    );
    return this.findOne(parentId, booking.id);
  }

  async cancel(parentId: string, id: string) {
    const booking = await this.findOne(parentId, id);
    if (![BookingStatus.Pending, BookingStatus.Confirmed].includes(booking.status)) {
      throw new BadRequestException(`A ${booking.status.toLowerCase()} booking cannot be cancelled`);
    }
    booking.status = BookingStatus.Cancelled;
    await this.repo.save(booking);
    await this.notifications.notify(
      parentId,
      NotificationType.BookingCancelled,
      'Booking Cancelled',
      `Your booking with ${booking.driver.name} on ${booking.date} was cancelled.`,
    );
    return booking;
  }

  /** Live position of the driver and ETA to the pickup point. */
  async tracking(parentId: string, id: string) {
    const booking = await this.findOne(parentId, id);
    const driver = booking.driver;
    const driverLocation = { lat: driver.latitude, lng: driver.longitude };
    const pickup = { lat: booking.pickupLat, lng: booking.pickupLng };
    const route = await this.maps.route(driverLocation, pickup);

    return {
      bookingId: booking.id,
      status: booking.status,
      driver: { id: driver.id, name: driver.name, car: driver.car, phone: driver.phone, isOnline: driver.isOnline },
      driverLocation,
      pickup: { ...pickup, address: booking.pickupAddress },
      destination: {
        lat: booking.destinationLat,
        lng: booking.destinationLng,
        address: booking.destination,
      },
      distanceKm: route.distanceKm,
      etaMinutes: route.etaMinutes,
      arrived: route.distanceKm < 0.1,
      source: route.source,
      updatedAt: driver.locationUpdatedAt,
    };
  }

  /** Used by the driver simulator. */
  findByStatus(statuses: BookingStatus[]) {
    return this.repo.find({ where: { status: In(statuses) }, order: { date: 'ASC', time: 'ASC' } });
  }

  save(booking: Booking) {
    return this.repo.save(booking);
  }
}

export function todayIso() {
  const d = new Date();
  const pad = (n: number) => String(n).padStart(2, '0');
  return `${d.getFullYear()}-${pad(d.getMonth() + 1)}-${pad(d.getDate())}`;
}
