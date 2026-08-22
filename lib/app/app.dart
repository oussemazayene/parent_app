import 'package:flutter/material.dart';
import 'package:parent_app/app/routes.dart';
import 'package:parent_app/app/theme.dart';


class ParentApp extends StatelessWidget {

  const ParentApp({super.key});


  @override
  Widget build(BuildContext context) {

    return MaterialApp(

      debugShowCheckedModeBanner: false,

      title: 'Parent App',

      theme: AppTheme.lightTheme,

      initialRoute: AppRoutes.login,

      routes: AppRoutes.routes,

    );

  }

}