import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'app/core/services/auth_service.dart';
import 'app/core/theme/app_theme.dart';
import 'app/data/local/storage_service.dart';
import 'app/routes/app_pages.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // StorageService membuka Hive dan memuat preferensi tema sebelum runApp.
  final storageService = await Get.putAsync<StorageService>(
    () => StorageService().init(),
    permanent: true,
  );

  // AuthService dibaca setelah SharedPreferences siap.
  final authService = await Get.putAsync<AuthService>(
    () => AuthService().init(),
    permanent: true,
  );

  runApp(
    GetMaterialApp(
      title: 'StrideStore',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: storageService.themeMode,
      initialRoute: authService.isLoggedIn.value
          ? Routes.HOME
          : AppPages.INITIAL,
      getPages: AppPages.routes,
    ),
  );
}
