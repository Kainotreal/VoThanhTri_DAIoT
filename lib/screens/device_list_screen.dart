import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../utils/app_colors.dart';
import 'control_device_screen.dart';

class DeviceListScreen extends StatelessWidget {
  const DeviceListScreen({super.key});

  final _items = const [
    {'name': 'Smart Lamp', 'room': 'Living Room', 'on': true, 'icon': 'round'},
    {'name': 'Lamp', 'room': 'Bedroom', 'on': true, 'icon': 'tube'},
    {'name': 'Smart Lamp', 'room': 'Bedroom', 'on': false, 'icon': 'round'},
    {'name': 'Smart Lamp', 'room': 'Kitchen', 'on': true, 'icon': 'round'},
    {'name': 'Lamp', 'room': 'Bathroom', 'on': true, 'icon': 'tube'},
    {'name': 'Smart Lamp', 'room': 'Dining Room', 'on': false, 'icon': 'round'},
    {'name': 'Smart Lamp', 'room': 'Toilet', 'on': true, 'icon': 'round'},
    {'name': 'Lamp', 'room': 'Backyard', 'on': true, 'icon': 'tube'},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F0F5),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: const BackButton(color: Colors.black),
        title: Text('Lightning (12)',
            style: GoogleFonts.poppins(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.bold,
                fontSize: 17)),
        centerTitle: true,
        actions: [
          IconButton(
              icon: const Icon(Icons.more_vert, color: Colors.black),
              onPressed: () {}),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: GridView.builder(
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 14,
            mainAxisSpacing: 14,
            childAspectRatio: 0.85,
          ),
          itemCount: _items.length,
          itemBuilder: (context, i) {
            final d = _items[i];
            final isOn = d['on'] as bool;
            return GestureDetector(
              onTap: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const ControlDeviceScreen())),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                ),
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                      Image.asset(
                        d['icon'] == 'tube'
                            ? 'assets/ic_lamp_tube.png'
                            : 'assets/ic_lamp_round.png',
                        width: 46,
                        height: 60,
                        fit: BoxFit.contain,
                      ),
                      Transform.scale(
                        scale: 0.8,
                        child: Switch(
                          value: isOn,
                          activeColor: AppColors.primary,
                          onChanged: (_) {},
                        ),
                      ),
                    ]),
                    const Spacer(),
                    Text(d['name'] as String,
                        style: GoogleFonts.poppins(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                            color: AppColors.textPrimary)),
                    const SizedBox(height: 4),
                    Text(d['room'] as String,
                        style: GoogleFonts.poppins(
                            fontSize: 12,
                            color: AppColors.textSecondary)),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF0F0F5),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(mainAxisSize: MainAxisSize.min, children: [
                        const Icon(Icons.wifi, size: 12, color: Colors.grey),
                        const SizedBox(width: 4),
                        Text('Wi-Fi',
                            style: GoogleFonts.poppins(
                                fontSize: 11,
                                color: AppColors.textSecondary)),
                      ]),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
