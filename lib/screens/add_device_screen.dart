import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../utils/app_colors.dart';
import 'scan_qr_screen.dart';

class AddDeviceScreen extends StatefulWidget {
  const AddDeviceScreen({super.key});

  @override
  State<AddDeviceScreen> createState() => _AddDeviceScreenState();
}

class _AddDeviceScreenState extends State<AddDeviceScreen> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black, size: 22),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          'Add Device',
          style: GoogleFonts.poppins(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.bold,
              fontSize: 17),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // ── Segment Tab ─────────────────────────────
            Container(
              height: 48,
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  Expanded(child: _buildTab(0, 'Provision')),
                  Expanded(child: _buildTab(1, 'Add Manual')),
                ],
              ),
            ),
            const SizedBox(height: 28),

            Text(
              'Looking for devices with QR codes',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary),
            ),
            const SizedBox(height: 12),

            // Wifi + Bluetooth icons + text
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset('assets/ic_wifi_circle.png', width: 28, height: 28),
                const SizedBox(width: 8),
                Image.asset('assets/ic_bt_circle.png', width: 28, height: 28),
                const SizedBox(width: 10),
                Flexible(
                  child: Text(
                    'Turn on your Wifi & Bluetooth to connect',
                    style: GoogleFonts.poppins(
                        fontSize: 12, color: AppColors.textSecondary),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 32),

            // QR Code (exact crop from mockup)
            Image.asset(
              'assets/qr_code.png',
              width: 260,
              height: 260,
              fit: BoxFit.contain,
            ),
            const SizedBox(height: 48),

            // Provision New Device Button
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.push(context,
                      MaterialPageRoute(builder: (_) => const ScanQrScreen()));
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(28)),
                  elevation: 0,
                ),
                child: Text(
                  'Provision New Device',
                  style: GoogleFonts.poppins(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: Colors.white),
                ),
              ),
            ),
            const SizedBox(height: 20),

            Text("Can't find your devices?",
                style: GoogleFonts.poppins(
                    color: AppColors.textSecondary, fontSize: 13)),
            TextButton(
              onPressed: () {},
              child: Text('Learn more',
                  style: GoogleFonts.poppins(
                      color: AppColors.primary, fontSize: 13)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTab(int idx, String label) {
    final sel = _tab == idx;
    return GestureDetector(
      onTap: () => setState(() => _tab = idx),
      child: Container(
        margin: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: sel ? AppColors.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(7),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: GoogleFonts.poppins(
              color: sel ? Colors.white : AppColors.textSecondary,
              fontWeight: sel ? FontWeight.bold : FontWeight.normal,
              fontSize: 14),
        ),
      ),
    );
  }
}
