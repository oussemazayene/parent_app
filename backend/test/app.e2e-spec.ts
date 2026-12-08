/**
 * End-to-end tests against a real PostgreSQL database.
 * Uses DB_NAME_TEST (default "eduride_test"), which is wiped before the run.
 */
import { INestApplication } from '@nestjs/common';
import { Test } from '@nestjs/testing';
import request from 'supertest';
import { DataSource } from 'typeorm';

process.env.DB_NAME = process.env.DB_NAME_TEST ?? 'eduride_test';
process.env.DB_SYNC = 'true';
process.env.JWT_SECRET = 'test-secret';
process.env.SIMULATE_DRIVERS = 'false';
process.env.GOOGLE_MAPS_API_KEY = '';
process.env.DRIVER_API_KEY = 'test-driver-key';

import { AppModule } from '../src/app.module';
import { Driver } from '../src/drivers/driver.entity';
import { setupApp } from '../src/setup-app';

const tomorrow = () => {
  const d = new Date();
  d.setDate(d.getDate() + 1);
  return d.toISOString().slice(0, 10);
};

describe('EduRide API (e2e)', () => {
  let app: INestApplication;
  let http: ReturnType<typeof request>;
  let token: string;
  let otherToken: string;
  let driver: Driver;
  let childId: string;
  let bookingId: string;

  const auth = () => ({ Authorization: `Bearer ${token}` });

  beforeAll(async () => {
    const moduleRef = await Test.createTestingModule({ imports: [AppModule] }).compile();
    app = moduleRef.createNestApplication();
    setupApp(app);
    await app.init();
    http = request(app.getHttpServer());

    const ds = app.get(DataSource);
    await ds.query('TRUNCATE notifications, bookings, reviews, children, drivers, users CASCADE');
    driver = await ds.getRepository(Driver).save({
      name: 'Test Driver', car: 'Kia Picanto', city: 'Tunis', phone: '+216 1', pricePerTrip: 18,
      availableFrom: '07:00', availableTo: '16:00', latitude: 36.82, longitude: 10.17,
    });
  });

  afterAll(() => app.close());

  describe('auth', () => {
    it('registers a parent', async () => {
      const res = await http.post('/api/auth/register')
        .send({ fullName: 'Test Parent', email: 'Test@Mail.com', password: 'secret12', city: 'Tunis' })
        .expect(201);
      expect(res.body.accessToken).toBeDefined();
      expect(res.body.user.email).toBe('test@mail.com');
      expect(res.body.user.passwordHash).toBeUndefined();
      token = res.body.accessToken;
    });

    it('rejects a duplicate email', () =>
      http.post('/api/auth/register').send({ fullName: 'X', email: 'test@mail.com', password: 'secret12' }).expect(409));

    it('rejects a short password', () =>
      http.post('/api/auth/register').send({ fullName: 'X', email: 'y@mail.com', password: '123' }).expect(400));

    it('logs in and rejects a wrong password', async () => {
      await http.post('/api/auth/login').send({ email: 'test@mail.com', password: 'secret12' }).expect(200);
      await http.post('/api/auth/login').send({ email: 'test@mail.com', password: 'wrong' }).expect(401);
    });

    it('protects private routes', () => http.get('/api/children').expect(401));
  });

  describe('profile', () => {
    it('updates the profile and returns every field', async () => {
      const res = await http.patch('/api/users/me').set(auth()).send({ phone: '+216 55' }).expect(200);
      expect(res.body).toMatchObject({ fullName: 'Test Parent', email: 'test@mail.com', phone: '+216 55', city: 'Tunis' });
    });
  });

  describe('children', () => {
    it('creates, lists and updates a child', async () => {
      const created = await http.post('/api/children').set(auth())
        .send({ name: 'Sara', age: 8, school: 'Al Manar School', grade: '3rd Grade' }).expect(201);
      childId = created.body.id;

      const list = await http.get('/api/children').set(auth()).expect(200);
      expect(list.body).toHaveLength(1);

      const updated = await http.patch(`/api/children/${childId}`).set(auth()).send({ age: 9 }).expect(200);
      expect(updated.body).toMatchObject({ name: 'Sara', age: 9 });
    });

    it('validates the child payload', () =>
      http.post('/api/children').set(auth()).send({ name: '', age: 'ten' }).expect(400));
  });

  describe('drivers', () => {
    it('searches by city, text and time', async () => {
      expect((await http.get('/api/drivers?city=tunis').set(auth())).body).toHaveLength(1);
      expect((await http.get('/api/drivers?q=picanto').set(auth())).body).toHaveLength(1);
      expect((await http.get('/api/drivers?time=18:00').set(auth())).body).toHaveLength(0);
    });

    it('adds a review and updates the rating', async () => {
      await http.post(`/api/drivers/${driver.id}/reviews`).set(auth()).send({ rating: 4, comment: 'Good' }).expect(201);
      const res = await http.get(`/api/drivers/${driver.id}`).set(auth()).expect(200);
      expect(res.body.rating).toBe(4);
      expect(res.body.reviewsCount).toBe(1);
    });

    it('requires the driver key to update a GPS position', async () => {
      const body = { latitude: 36.81, longitude: 10.16 };
      await http.patch(`/api/drivers/${driver.id}/location`).send(body).expect(403);
      await http.patch(`/api/drivers/${driver.id}/location`).set('x-driver-key', 'test-driver-key').send(body).expect(200);
    });
  });

  describe('bookings', () => {
    const base = () => ({
      driverId: driver.id, childId, pickupAddress: 'Avenue Habib Bourguiba, Tunis',
      destination: 'Al Manar School', date: tomorrow(), time: '08:00',
    });

    it('rejects a time outside the driver hours', () =>
      http.post('/api/bookings').set(auth()).send({ ...base(), time: '06:00' }).expect(400));

    it('rejects a past date', () =>
      http.post('/api/bookings').set(auth()).send({ ...base(), date: '2020-01-01' }).expect(400));

    it('creates a booking and a notification', async () => {
      const res = await http.post('/api/bookings').set(auth()).send(base()).expect(201);
      bookingId = res.body.id;
      expect(res.body).toMatchObject({ status: 'Pending', driver: { name: 'Test Driver' }, child: { name: 'Sara' } });
      expect(typeof res.body.pickupLat).toBe('number');

      const notes = await http.get('/api/notifications').set(auth()).expect(200);
      expect(notes.body[0].title).toBe('Booking Sent');
    });

    it('returns live tracking with distance and ETA', async () => {
      const res = await http.get(`/api/bookings/${bookingId}/tracking`).set(auth()).expect(200);
      expect(res.body.driverLocation).toEqual({ lat: 36.81, lng: 10.16 });
      expect(res.body.distanceKm).toBeGreaterThan(0);
      expect(res.body.etaMinutes).toBeGreaterThan(0);
      expect(res.body.source).toBe('estimate');
    });

    it("hides a parent's bookings and children from other parents", async () => {
      const other = await http.post('/api/auth/register')
        .send({ fullName: 'Other', email: 'other@mail.com', password: 'secret12' }).expect(201);
      otherToken = other.body.accessToken;
      const o = { Authorization: `Bearer ${otherToken}` };
      await http.get(`/api/bookings/${bookingId}`).set(o).expect(404);
      await http.patch(`/api/children/${childId}`).set(o).send({ age: 9 }).expect(404);
      await http.post('/api/bookings').set(o).send(base()).expect(404); // child is not theirs
    });

    it('cancels a booking only once', async () => {
      const res = await http.patch(`/api/bookings/${bookingId}/cancel`).set(auth()).expect(200);
      expect(res.body.status).toBe('Cancelled');
      await http.patch(`/api/bookings/${bookingId}/cancel`).set(auth()).expect(400);
    });
  });
});
