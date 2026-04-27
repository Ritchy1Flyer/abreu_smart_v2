import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'core/app_colors.dart';
import 'providers/sensor_provider.dart';
import 'views/splash_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor:            Colors.transparent,
    statusBarIconBrightness:   Brightness.light,
  ));
  runApp(const AbreuSmartApp());
}

class AbreuSmartApp extends StatelessWidget {
  const AbreuSmartApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => SensorProvider(),
      child: MaterialApp(
        title:                    'AbreuSmart',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          primaryColor:  AppColors.primaryBlue,
          colorScheme:   ColorScheme.fromSeed(seedColor: AppColors.primaryBlue),
          useMaterial3:  true,
          textTheme:     GoogleFonts.poppinsTextTheme(),
          scaffoldBackgroundColor: AppColors.backgroundGrey,
        ),
        home: const SplashScreen(),
      ),
    );
  }
}
