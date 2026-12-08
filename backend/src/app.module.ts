import { Module } from '@nestjs/common';
import { ConfigModule } from '@nestjs/config';
import { ScheduleModule } from '@nestjs/schedule';
import { TypeOrmModule } from '@nestjs/typeorm';
import { AppController } from './app.controller';
import { AuthModule } from './auth/auth.module';
import { BookingsModule } from './bookings/bookings.module';
import { ChildrenModule } from './children/children.module';
import { databaseOptions } from './config/database.config';
import { DriversModule } from './drivers/drivers.module';
import { MapsModule } from './maps/maps.module';
import { NotificationsModule } from './notifications/notifications.module';
import { UsersModule } from './users/users.module';

@Module({
  imports: [
    ConfigModule.forRoot({ isGlobal: true }),
    TypeOrmModule.forRootAsync({ useFactory: () => databaseOptions() }),
    ScheduleModule.forRoot(),
    MapsModule,
    UsersModule,
    AuthModule,
    ChildrenModule,
    DriversModule,
    NotificationsModule,
    BookingsModule,
  ],
  controllers: [AppController],
})
export class AppModule {}
