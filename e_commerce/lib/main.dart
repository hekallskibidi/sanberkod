import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app/core/services/auth_service.dart';
import 'app/core/theme/app_theme.dart';
import 'app/data/local/storage_service.dart';
import 'app/routes/app_pages.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Sesi 10: siapkan simbol tanggal Indonesia sebelum DateFormat id_ID dipakai.
  await initializeDateFormatting('id_ID', null);

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  final prefs = await SharedPreferences.getInstance();
  final shouldRemember =
      prefs.getBool(AuthService.rememberMePreferenceKey) ?? false;

  // firebase_auth 7.x mengatur persistensi Web melalui setPersistence().
  final firebaseAuth = FirebaseAuth.instance;
  if (kIsWeb) {
    await firebaseAuth.setPersistence(
      shouldRemember ? Persistence.LOCAL : Persistence.NONE,
    );
  }

  final storageService = await Get.putAsync<StorageService>(
    () => StorageService().init(),
    permanent: true,
  );

  final authService = await Get.putAsync<AuthService>(
    () => AuthService(firebaseAuth: firebaseAuth).init(prefs: prefs),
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
