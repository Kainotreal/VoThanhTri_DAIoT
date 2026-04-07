
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'screens/splash_screen.dart';
import 'screens/login_screen.dart';
import 'screens/home_screen.dart';
import 'screens/home_with_devices_screen.dart';
import 'screens/add_device_screen.dart';
import 'screens/scan_qr_screen.dart';
import 'screens/ble_provision_screen.dart';
import 'screens/pin_screen.dart';
import 'screens/device_connecting_screen.dart';
import 'screens/device_connected_screen.dart';
import 'screens/device_list_screen.dart';
import 'screens/control_device_screen.dart';
import 'screens/smart_screen.dart';
import 'utils/app_colors.dart';

void main() {
  runApp(const SmartifyApp());
}

class SmartifyApp extends StatelessWidget {
  const SmartifyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Smartify',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: AppColors.primary),
        useMaterial3: false,
        scaffoldBackgroundColor: Colors.white,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          elevation: 0,
          iconTheme: IconThemeData(color: Colors.black),
          titleTextStyle: TextStyle(
            color: Colors.black,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      initialRoute: '/',
      routes: {
        '/': (_) => const SplashScreen(),
        '/login': (_) => const LoginScreen(),
        '/home': (_) => const HomeScreen(),
        '/home-devices': (_) => const HomeWithDevicesScreen(),
        '/add-device': (_) => const AddDeviceScreen(),
        '/scan-qr': (_) => const ScanQrScreen(),
        '/pin': (_) => const PinScreen(),
        '/connecting': (_) => const DeviceConnectingScreen(),
        '/connected': (_) => const DeviceConnectedScreen(),
        '/device-list': (_) => const DeviceListScreen(),
        '/control-device': (_) => const ControlDeviceScreen(),
        '/smart': (_) => const SmartScreen(),
      },
    );
  }
}

