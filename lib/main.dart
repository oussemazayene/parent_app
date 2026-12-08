import 'package:flutter/material.dart';

import 'app/app.dart';
import 'app/routes.dart';

import 'core/network/api_client.dart';
import 'core/storage/session_storage.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SessionStorage.instance.init();

  // If the saved token expires, go back to the login screen.
  ApiClient.onUnauthorized = () {
    SessionStorage.instance.clear();
    navigatorKey.currentState?.pushNamedAndRemoveUntil(
      AppRoutes.login,
      (route) => false,
    );
  };

  runApp(const ParentApp());
}
