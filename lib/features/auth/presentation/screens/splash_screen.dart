import 'dart:async';

import 'package:flutter/material.dart';
import 'package:parent_app/app/routes.dart';
import 'package:parent_app/core/storage/session_storage.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {

  @override
  void initState() {
    super.initState();

    Timer(
      const Duration(seconds: 2),
      () {
        if (!mounted) return;
        // Skip the login screen when a token is already saved.
        Navigator.pushReplacementNamed(
          context,
          SessionStorage.instance.isLoggedIn
              ? AppRoutes.home
              : AppRoutes.login,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [

            Icon(
              Icons.directions_car,
              size: 90,
              color: Color(0xFFC8A27A),
            ),

            SizedBox(height: 20),

            Text(
              "EduRide",
              style: TextStyle(
                fontSize: 34,
                fontWeight: FontWeight.bold,
                color: Color(0xFF6D4C41),
              ),
            ),

            SizedBox(height: 10),

            Text(
              "Safe School Transportation",
              style: TextStyle(
                fontSize: 16,
              ),
            ),

            SizedBox(height: 50),

            CircularProgressIndicator(
              color: Color(0xFFC8A27A),
            ),
          ],
        ),
      ),
    );
  }
}