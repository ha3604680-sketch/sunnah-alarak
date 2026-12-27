import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'app.dart';
import 'core/constants/app_colors.dart';
import 'services/firebase_service.dart';
import 'services/notification_service.dart';

void main() {
  runZonedGuarded(() async {
    WidgetsFlutterBinding.ensureInitialized();

    ErrorWidget.builder = (FlutterErrorDetails details) {
      return MaterialApp(
        home: Scaffold(
          body: Center(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: SingleChildScrollView(
                child: Text(
                  'خطأ في الواجهة:\n${details.exception}',
                  style: const TextStyle(color: Colors.red, fontSize: 15),
                ),
              ),
            ),
          ),
        ),
      );
    };

    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        systemNavigationBarColor: AppColors.surface,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
    );

    await FirebaseService.initialize();
    await NotificationService.initialize();

    runApp(const ProviderScope(child: SunnahAlArakApp()));
  }, (error, stack) {
    runApp(MaterialApp(
      home: Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: SingleChildScrollView(
              child: Text(
                'خطأ عند التشغيل:\n$error',
                style: const TextStyle(color: Colors.red, fontSize: 15),
              ),
            ),
          ),
        ),
      ),
    ));
  });
}
