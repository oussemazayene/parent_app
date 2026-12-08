import { Module } from '@nestjs/common';
import { TypeOrmModule } from '@nestjs/typeorm';
import { ChildrenModule } from '../children/children.module';
import { DriversModule } from '../drivers/drivers.module';
import { NotificationsModule } from '../notifications/notifications.module';
import { Booking } from './booking.entity';
import { BookingsController } from './bookings.controller';
import { BookingsService } from './bookings.service';
import { DriverSimulatorService } from './driver-simulator.service';

@Module({
  imports: [TypeOrmModule.forFeature([Booking]), DriversModule, ChildrenModule, NotificationsModule],
  controllers: [BookingsController],
  providers: [BookingsService, DriverSimulatorService],
})
export class BookingsModule {}
