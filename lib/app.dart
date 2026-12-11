import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vendor_cartify/core/constants/app_strings.dart';
import 'package:vendor_cartify/core/routes/app_routes.dart';
import 'package:vendor_cartify/core/routes/routes.dart';
import 'package:vendor_cartify/core/theme/app_theme.dart';

class VendorCartifyApp extends StatelessWidget {
  const VendorCartifyApp({super.key, this.initialRoute = Routes.splash});

  final String initialRoute;

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: AppStrings.appName,
      debugShowCheckedModeBanner: false,
      themeMode: ThemeMode.light,
      theme: AppTheme.lightTheme,
      initialRoute: initialRoute,
      getPages: AppRoutes.pages,
    );
  }
}
