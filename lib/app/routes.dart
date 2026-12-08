import 'package:flutter/material.dart';

import '../features/auth/presentation/screens/splash_screen.dart';

import '../features/auth/presentation/screens/login_screen.dart';

import '../features/auth/presentation/screens/register_screen.dart';

import '../features/home/presentation/screens/home_screen.dart';

import '../features/search/presentation/screens/search_screen.dart';

import '../features/search/presentation/screens/driver_details_screen.dart';

import '../features/booking/presentation/screens/booking_screen.dart';

import '../features/booking/presentation/screens/booking_details_screen.dart';

import '../features/booking/presentation/screens/booking_success_screen.dart';

import '../features/children/presentation/screens/children_screen.dart';

import '../features/children/presentation/screens/add_child_screen.dart';

import '../features/children/presentation/screens/edit_child_screen.dart';

import '../features/children/data/models/child_model.dart';

import '../features/profile/presentation/screens/profile_screen.dart';

import '../features/profile/presentation/screens/edit_profile_screen.dart';

import '../features/notifications/presentation/screens/notifications_screen.dart';

import '../features/settings/presentation/screens/settings_screen.dart';


import '../features/search/presentation/screens/driver_reviews_screen.dart';

import '../features/tracking/presentation/screens/tracking_screen.dart';


class AppRoutes {

  static const String splash = "/";


  static const String login = "/login";


  static const String register = "/register";


  static const String home = "/home";


  static const String search = "/search";


  static const String driverDetails = "/driver-details";


  static const String booking = "/booking";


  static const String bookingDetails = "/booking-details";


  static const String bookingSuccess = "/booking-success";


  static const String children = "/children";

  static const String addChild = "/add-child";

  static const String editChild = "/edit-child";

  static const String profile = "/profile";


  static const String editProfile = "/edit-profile";

  static const String notifications = "/notifications";

  static const String settings = "/settings";

  static const String driverReviews = "/driver-reviews";

  static const String tracking = "/tracking";


  static Map<String, WidgetBuilder> routes = {

    splash:(context)=>const SplashScreen(),


    login:(context)=>const LoginScreen(),


    register:(context)=>const RegisterScreen(),


    home:(context)=>const HomeScreen(),


    search:(context)=>const SearchScreen(),


    driverDetails:(context)=>const DriverDetailsScreen(),


    booking:(context)=>const BookingScreen(),


    bookingDetails: (context) => const BookingDetailsScreen(),


    bookingSuccess: (context) => const BookingSuccessScreen(),


    children: (context) => const ChildrenScreen(),

    addChild: (context) => const AddChildScreen(),


    editChild: (context) {

          final child =
              ModalRoute.of(context)!.settings.arguments as ChildModel;

          return EditChildScreen(
            child: child,
          );

        },
      

    profile: (context) => const ProfileScreen(),

    editProfile: (context) => const EditProfileScreen(),

    notifications: (context) => const NotificationsScreen(),

    settings: (context) => const SettingsScreen(),


    driverReviews: (context) => const DriverReviewsScreen(),


    tracking: (context) => const TrackingScreen(),

    
  };


}