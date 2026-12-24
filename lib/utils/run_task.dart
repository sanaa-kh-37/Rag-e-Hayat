import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart' show FirebaseException;
import 'package:flutter/material.dart';
import 'package:ragehayat/data/app_exception.dart';
import 'package:ragehayat/data/app_state.dart';
import 'package:ragehayat/data/auth_service.dart';

/// A message the user can read for any error.
String errorMessage(Object error) {
  if (error is AppException) return error.message;
  if (error is FirebaseAuthException) return AuthService.messageFor(error);
  debugPrint('Error: $error');
  if (error is TimeoutException) {
    return 'This is taking too long. Check your internet and try again.';
  }
  if (error is FirebaseException) {
    switch (error.code) {
      case 'unavailable':
      case 'deadline-exceeded':
        return 'No internet connection. Check it and try again.';
      case 'permission-denied':
        return 'The database didn’t allow this (permission-denied).';
      default:
        return 'Something went wrong (${error.code}). Please try again.';
    }
  }
  return 'Something went wrong. Please try again.';
}

/// Runs a task with a loading overlay. If it fails, shows the error and
/// returns false.
Future<bool> runTask(
    BuildContext context,
    Future<void> Function() task,
    ) async {
  final app = AppScope.read(context);
  final messenger = ScaffoldMessenger.of(context);
  if (app.busy) return false;

  app.setBusy(true);
  try {
    await task();
    return true;
  } catch (error) {
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(errorMessage(error))));
    return false;
  } finally {
    app.setBusy(false);
  }
}

/// The first screen after logging in.
String startRoute(AppState app) =>
    app.profileComplete ? '/home' : '/profilesetup';

Future<void> logOut(BuildContext context) async {
  final app = AppScope.read(context);
  final done = await runTask(context, () async {
    await app.stopListening();
    await AuthService.logout();
  });
  if (!done || !context.mounted) return;
  Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
  app.clear();
}
