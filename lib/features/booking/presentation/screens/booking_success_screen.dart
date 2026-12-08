import 'package:flutter/material.dart';
import 'package:parent_app/app/routes.dart';
import 'package:parent_app/features/booking/data/models/booking_model.dart';

class BookingSuccessScreen extends StatelessWidget {
  const BookingSuccessScreen({super.key});

  @override
  Widget build(BuildContext context) {

    final booking =
        ModalRoute.of(context)?.settings.arguments as BookingModel?;

    return Scaffold(
      backgroundColor: const Color(0xffF8F3ED),

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(25),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [

              const SizedBox(height: 20),

              const CircleAvatar(
                radius: 60,
                backgroundColor: Color(0xffDFF5E3),
                child: Icon(
                  Icons.check,
                  size: 70,
                  color: Colors.green,
                ),
              ),

              const SizedBox(height: 35),

              const Text(
                "Booking Sent!",
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Color(0xff6F5848),
                ),
              ),

              const SizedBox(height: 15),

              const Text(
                "Your booking has been successfully created.\nThe driver will receive your request shortly.",
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.grey,
                  fontSize: 16,
                ),
              ),

              const SizedBox(height: 40),

              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.person),
                      title: const Text("Driver"),
                      subtitle: Text(booking?.driverName ?? "-"),
                    ),
                    const Divider(),
                    ListTile(
                      leading: const Icon(Icons.child_care),
                      title: const Text("Child"),
                      subtitle: Text(booking?.childName ?? "-"),
                    ),
                    const Divider(),
                    ListTile(
                      leading: const Icon(Icons.calendar_today),
                      title: const Text("Date"),
                      subtitle: Text(booking?.date ?? "-"),
                    ),
                    const Divider(),
                    ListTile(
                      leading: const Icon(Icons.access_time),
                      title: const Text("Time"),
                      subtitle: Text(booking?.time ?? "-"),
                    ),
                    const Divider(),
                    ListTile(
                      leading: const Icon(Icons.attach_money),
                      title: const Text("Price"),
                      subtitle: Text(
                        booking == null
                            ? "-"
                            : "${booking.pricePerTrip.toStringAsFixed(0)} DT / Trip",
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 35),

              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xffBFA58A),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                  onPressed: () {
                    // Keep the home screen underneath so "back" still works.
                    Navigator.pushNamedAndRemoveUntil(
                      context,
                      AppRoutes.booking,
                      ModalRoute.withName(AppRoutes.home),
                    );
                  },
                  child: const Text(
                    "Go to My Bookings",
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 15),

              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xff8B7565),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                  onPressed: () {
                    Navigator.pushNamed(
                      context,
                      AppRoutes.tracking,
                      arguments: booking,
                    );
                  },
                  icon: const Icon(
                    Icons.location_on,
                    color: Colors.white,
                  ),
                  label: const Text(
                    "Track Driver",
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}