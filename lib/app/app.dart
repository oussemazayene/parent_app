import 'package:flutter/material.dart';
import 'package:parent_app/app/routes.dart';
import 'package:parent_app/app/theme.dart';

/// Lets non-widget code (e.g. the API client) navigate.
final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

class ParentApp extends StatelessWidget {

  const ParentApp({super.key});


  @override
  Widget build(BuildContext context) {

    return MaterialApp(

      navigatorKey: navigatorKey,

      debugShowCheckedModeBanner: false,

      title: 'EduRide',

      theme: AppTheme.lightTheme,

      initialRoute: AppRoutes.splash,

      routes: AppRoutes.routes,

    );

  }

}
