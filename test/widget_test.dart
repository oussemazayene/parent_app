import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:parent_app/core/utils/date_format.dart';
import 'package:parent_app/features/booking/data/models/booking_model.dart';
import 'package:parent_app/features/home/data/models/driver_model.dart';
import 'package:parent_app/features/auth/presentation/screens/login_screen.dart';

void main() {
  test('DriverModel reads the API JSON', () {
    final driver = DriverModel.fromJson({
      'id': 'd1',
      'name': 'Ahmed Ben Ali',
      'car': 'Toyota Corolla',
      'city': 'Tunis',
      'phone': '+216 99 999 999',
      'pricePerTrip': 20,
      'rating': 4.9,
      'reviewsCount': 3,
      'availableFrom': '07:30',
      'availableTo': '16:00',
      'isOnline': true,
      'latitude': 36.8,
      'longitude': 10.18,
    });

    expect(driver.price, '20 DT / Trip');
    expect(driver.rating, '4.9');
    expect(driver.availableTime, '07:30 - 16:00');
  });

  test('BookingModel reads nested driver and child', () {
    final booking = BookingModel.fromJson({
      'id': 'b1',
      'driverId': 'd1',
      'driver': {'name': 'Sami Gharbi', 'car': 'Hyundai i10', 'phone': '1', 'pricePerTrip': 22},
      'child': {'name': 'Sara'},
      'pickupAddress': 'Home',
      'destination': 'School',
      'date': toApiDate(DateTime.now().add(const Duration(days: 1))),
      'time': '07:00',
      'status': 'Confirmed',
      'notes': '',
    });

    expect(booking.driverName, 'Sami Gharbi');
    expect(booking.childName, 'Sara');
    expect(booking.date, 'Tomorrow');
    expect(booking.canBeTracked, isTrue);
  });

  testWidgets('Login screen shows the form', (tester) async {
    // Phone-sized screen so the layout does not overflow.
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const MaterialApp(home: LoginScreen()));
    expect(find.text('Welcome Back 👋'), findsOneWidget);
    expect(find.text('Login'), findsOneWidget);
  });
}
