import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:delivery_tracking_flutter/constants/app_colors.dart';
import 'package:delivery_tracking_flutter/screens/tracking_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      systemNavigationBarColor: AppColors.panel,
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );
  runApp(const DeliveryTrackingApp());
}

class DeliveryTrackingApp extends StatelessWidget {
  const DeliveryTrackingApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Delivery Tracking',
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: 'Arial',
        scaffoldBackgroundColor: AppColors.panel,
      ),
      home: const TrackingScreen(),
    );
  }
}
