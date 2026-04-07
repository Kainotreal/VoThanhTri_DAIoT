import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../utils/app_colors.dart';
import 'device_connected_screen.dart';

class DeviceConnectingScreen extends StatefulWidget {
  const DeviceConnectingScreen({super.key});

  @override
  State<DeviceConnectingScreen> createState() => _DeviceConnectingScreenState();
}

class _DeviceConnectingScreenState extends State<DeviceConnectingScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(seconds: 2))
      ..repeat();
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) {
        Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (_) => const DeviceConnectedScreen()));
      }
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: const BackButton(color: Colors.black),
        title: Text('Connect to device',
            style: GoogleFonts.poppins(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.bold,
                fontSize: 18)),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          children: [
            const SizedBox(height: 24),
            Text('Turn on your Wi-Fi & Bluetooth to connect',
                style: GoogleFonts.poppins(
                    fontSize: 14, color: Colors.grey.shade500)),
            const SizedBox(height: 32),
            
            // "Smart Lamp" label in its own row to avoid overlap
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 24,
                  height: 24,
                  decoration: const BoxDecoration(
                    color: Color(0xFF3B5BFE),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.check, color: Colors.white, size: 16),
                ),
                const SizedBox(width: 8),
                Text('Smart Lamp',
                    style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary)),
              ],
            ),
            
            const SizedBox(height: 48),
            
            // Progress Area
            SizedBox(
              width: 260,
              height: 260,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  RotationTransition(
                    turns: _ctrl,
                    child: SizedBox(
                      width: 240,
                      height: 240,
                      child: CircularProgressIndicator(
                        value: 0.35,
                        strokeWidth: 4,
                        backgroundColor: Colors.grey.shade100,
                        valueColor: const AlwaysStoppedAnimation<Color>(
                            Color(0xFF3B5BFE)),
                      ),
                    ),
                  ),
                  Image.asset(
                    'assets/ic_smart_lamp.png',
                    width: 140,
                    height: 160,
                    fit: BoxFit.contain,
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 48),
            
            Text('Connecting...',
                style: GoogleFonts.poppins(
                    fontSize: 16, color: Colors.grey.shade600, fontWeight: FontWeight.w500)),
            const SizedBox(height: 12),
            Text('40%',
                style: GoogleFonts.poppins(
                    fontSize: 48,
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFF3B5BFE))),
            
            const Spacer(),
            
            Text("Can't connect with your devices?",
                style: GoogleFonts.poppins(
                    fontSize: 13, color: Colors.grey.shade500)),
            TextButton(
              onPressed: () {},
              child: Text('Learn more',
                  style: GoogleFonts.poppins(
                      fontSize: 13, color: const Color(0xFF3B5BFE), fontWeight: FontWeight.bold)),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
