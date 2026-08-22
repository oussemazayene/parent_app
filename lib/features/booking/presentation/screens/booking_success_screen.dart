import 'package:flutter/material.dart';
import 'package:parent_app/app/routes.dart';

class BookingSuccessScreen extends StatelessWidget {
  const BookingSuccessScreen({super.key});

  @override
  Widget build(BuildContext context) {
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
                "Booking Confirmed!",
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
                child: const Column(
                  children: [

                    ListTile(
                      leading: Icon(Icons.person),
                      title: Text("Driver"),
                      subtitle: Text("Ahmed Ben Ali"),
                    ),

                    Divider(),

                    ListTile(
                      leading: Icon(Icons.calendar_today),
                      title: Text("Date"),
                      subtitle: Text("15 July 2025"),
                    ),

                    Divider(),

                    ListTile(
                      leading: Icon(Icons.access_time),
                      title: Text("Time"),
                      subtitle: Text("07:30"),
                    ),

                    Divider(),

                    ListTile(
                      leading: Icon(Icons.attach_money),
                      title: Text("Price"),
                      subtitle: Text("20 DT / Trip"),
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
                    Navigator.pushNamedAndRemoveUntil(
                      context,
                      AppRoutes.booking, // Change to AppRoutes.bookings if that's your route name
                      (route) => false,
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