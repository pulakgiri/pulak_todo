import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'app/core/services/database_service.dart';
import 'app/core/services/notification_service.dart';
import 'app/core/theme/theme_controller.dart';
import 'app/routes/app_routes.dart';
import 'app/bindings/app_binding.dart';

void main() {
  runZonedGuarded(
    () async {
      WidgetsFlutterBinding.ensureInitialized();

      FlutterError.onError = (FlutterErrorDetails details) {
        FlutterError.presentError(details);
      };

      await SystemChrome.setPreferredOrientations([
        DeviceOrientation.portraitUp,
        DeviceOrientation.portraitDown,
        DeviceOrientation.landscapeLeft,
        DeviceOrientation.landscapeRight,
      ]);

      SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarBrightness: Brightness.dark,
        statusBarIconBrightness: Brightness.light,
      ));

      // Initialize Hive database
      final db = DatabaseService();
      await db.init();

      // Initialize notifications (no-op on web)
      final notif = NotificationService();
      await notif.init();

      // Register services as permanent singletons
      Get.put(db, permanent: true);
      Get.put(notif, permanent: true);

      runApp(const PulakToDoApp());
    },
    (error, stack) {
      debugPrint('ZONE ERROR: $error\n$stack');
    },
  );
}

class PulakToDoApp extends StatelessWidget {
  const PulakToDoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(390, 844),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) {
        return GetMaterialApp(
          title: 'Pulak To Do',
          debugShowCheckedModeBanner: false,
          initialBinding: AppBinding(),
          builder: (context, child) {
            final tc = Get.find<ThemeController>();
            return Obx(() {
              final mode = tc.themeMode;
              ThemeData theme;
              if (mode == ThemeMode.dark) {
                theme = tc.darkTheme;
              } else if (mode == ThemeMode.light) {
                theme = tc.lightTheme;
              } else {
                theme = MediaQuery.of(context).platformBrightness == Brightness.dark
                    ? tc.darkTheme
                    : tc.lightTheme;
              }
              return Theme(data: theme, child: child!);
            });
          },
          theme: ThemeData(useMaterial3: true),
          darkTheme: ThemeData(useMaterial3: true, brightness: Brightness.dark),
          themeMode: ThemeMode.dark,
          initialRoute: AppRoutes.splash,
          getPages: AppRoutes.pages,
          locale: const Locale('en', 'US'),
          fallbackLocale: const Locale('en', 'US'),
          defaultTransition: Transition.fadeIn,
          transitionDuration: const Duration(milliseconds: 250),
        );
      },
    );
  }
}
