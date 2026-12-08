import 'package:flutter/material.dart';
import 'package:parent_app/app/routes.dart';
import 'package:parent_app/features/auth/data/auth_repository.dart';

/// Forgets the saved token and goes back to the login screen.
Future<void> logout(BuildContext context) async {
  await AuthRepository().logout();
  if (!context.mounted) return;
  Navigator.pushNamedAndRemoveUntil(
    context,
    AppRoutes.login,
    (route) => false,
  );
}
