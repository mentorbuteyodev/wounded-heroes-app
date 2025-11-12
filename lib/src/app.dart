// lib/src/app.dart
import 'package:flutter/material.dart';
import 'package:wounded_heroes_app/src/routing/app_router.dart';
import 'package:wounded_heroes_app/src/constants/app_theme.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      routerConfig: router,
      title: 'Wounded Heroes',
      theme: AppTheme.lightTheme,
    );
  }
}
