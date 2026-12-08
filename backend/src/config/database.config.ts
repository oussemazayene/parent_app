import { DataSourceOptions } from 'typeorm';
import { Booking } from '../bookings/booking.entity';
import { Child } from '../children/child.entity';
import { Driver } from '../drivers/driver.entity';
import { Review } from '../drivers/review.entity';
import { Notification } from '../notifications/notification.entity';
import { User } from '../users/user.entity';

export const entities = [User, Child, Driver, Review, Booking, Notification];

/** Shared by the Nest app and the seed script. Reads plain environment variables. */
export function databaseOptions(env: NodeJS.ProcessEnv = process.env): DataSourceOptions {
  return {
    type: 'postgres',
    host: env.DB_HOST ?? 'localhost',
    port: parseInt(env.DB_PORT ?? '5432', 10),
    username: env.DB_USER ?? 'eduride',
    password: env.DB_PASSWORD ?? 'eduride',
    database: env.DB_NAME ?? 'eduride',
    entities,
    synchronize: (env.DB_SYNC ?? 'true') === 'true',
  };
}
