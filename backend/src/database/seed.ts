/**
 * Fills the database with demo data (the same data the Flutter app used to hard-code).
 * WARNING: wipes all existing rows first.   Run with: npm run seed
 */
import 'dotenv/config';
import * as bcrypt from 'bcryptjs';
import { DataSource } from 'typeorm';
import { Booking, BookingStatus } from '../bookings/booking.entity';
import { Child } from '../children/child.entity';
import { databaseOptions } from '../config/database.config';
import { Driver } from '../drivers/driver.entity';
import { Review } from '../drivers/review.entity';
import { Notification, NotificationType } from '../notifications/notification.entity';
import { User } from '../users/user.entity';

const dayOffset = (days: number) => {
  const d = new Date();
  d.setDate(d.getDate() + days);
  return d.toISOString().slice(0, 10);
};

async function seed() {
  const ds = new DataSource({ ...databaseOptions(), synchronize: true });
  await ds.initialize();
  await ds.query('TRUNCATE notifications, bookings, reviews, children, drivers, users CASCADE');

  const parent = await ds.getRepository(User).save({
    fullName: 'Parent Name',
    email: 'parent@email.com',
    phone: '+216 99 999 999',
    address: 'Avenue Habib Bourguiba, Tunis',
    city: 'Tunis',
    passwordHash: await bcrypt.hash('password123', 10),
  });

  const [ahmed, sara] = await ds.getRepository(Child).save([
    { parentId: parent.id, name: 'Ahmed', age: 10, school: 'International School Tunis', grade: '5th Grade' },
    { parentId: parent.id, name: 'Sara', age: 8, school: 'Al Manar School', grade: '3rd Grade' },
  ]);

  const drivers = await ds.getRepository(Driver).save([
    { name: 'Ahmed Ben Ali', car: 'Toyota Corolla', city: 'Tunis', phone: '+216 99 999 999', pricePerTrip: 20, availableFrom: '07:30', availableTo: '16:00', latitude: 36.8189, longitude: 10.1658 },
    { name: 'Mohamed Trabelsi', car: 'Kia Picanto', city: 'Ariana', phone: '+216 22 333 444', pricePerTrip: 18, availableFrom: '08:00', availableTo: '15:30', latitude: 36.8665, longitude: 10.1647 },
    { name: 'Sami Gharbi', car: 'Hyundai i10', city: 'Manouba', phone: '+216 55 777 888', pricePerTrip: 22, availableFrom: '07:00', availableTo: '17:00', latitude: 36.8078, longitude: 10.0863 },
    { name: 'Leila Mansour', car: 'Peugeot 208', city: 'Tunis', phone: '+216 98 123 456', pricePerTrip: 19, availableFrom: '06:45', availableTo: '18:00', latitude: 36.7992, longitude: 10.1802, isOnline: false },
  ]);

  const reviewTexts: [string, number, string][] = [
    ['Sarah', 5, 'Excellent driver. Always on time and very kind with children.'],
    ['Mohamed', 4, 'Very professional and careful during the trip.'],
    ['Amira', 5, 'Highly recommended. My daughter feels very safe with him.'],
    ['Youssef', 5, 'Friendly driver and clean vehicle.'],
  ];
  const reviewRepo = ds.getRepository(Review);
  for (const [i, driver] of drivers.entries()) {
    const picked = reviewTexts.slice(0, 2 + (i % 3));
    await reviewRepo.save(picked.map(([authorName, rating, comment]) => ({ driverId: driver.id, authorName, rating, comment })));
    driver.rating = Math.round((picked.reduce((s, r) => s + r[1], 0) / picked.length) * 10) / 10;
    driver.reviewsCount = picked.length;
  }
  await ds.getRepository(Driver).save(drivers);

  const home = { lat: 36.8008, lng: 10.1800 };
  await ds.getRepository(Booking).save([
    { parentId: parent.id, driverId: drivers[0].id, childId: ahmed.id, pickupAddress: parent.address, destination: ahmed.school, pickupLat: home.lat, pickupLng: home.lng, destinationLat: 36.8425, destinationLng: 10.2003, date: dayOffset(1), time: '07:30', status: BookingStatus.Confirmed },
    { parentId: parent.id, driverId: drivers[1].id, childId: sara.id, pickupAddress: parent.address, destination: sara.school, pickupLat: home.lat, pickupLng: home.lng, destinationLat: 36.8380, destinationLng: 10.1590, date: dayOffset(3), time: '08:00', status: BookingStatus.Pending },
    { parentId: parent.id, driverId: drivers[2].id, childId: ahmed.id, pickupAddress: parent.address, destination: ahmed.school, pickupLat: home.lat, pickupLng: home.lng, destinationLat: 36.8425, destinationLng: 10.2003, date: dayOffset(-4), time: '07:00', status: BookingStatus.Completed },
  ]);

  await ds.getRepository(Notification).save([
    { userId: parent.id, type: NotificationType.BookingConfirmed, title: 'Booking Confirmed', message: 'Ahmed Ben Ali accepted your booking.' },
    { userId: parent.id, type: NotificationType.Reminder, title: 'Reminder', message: "Don't forget tomorrow's school trip." },
  ]);

  console.log('Seed done. Demo login: parent@email.com / password123');
  await ds.destroy();
}

seed().catch((err) => {
  console.error(err);
  process.exit(1);
});
