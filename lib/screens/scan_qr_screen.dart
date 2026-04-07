import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:permission_handler/permission_handler.dart';
import '../utils/app_colors.dart';
import 'manual_wifi_screen.dart';
import 'wifi_list_screen.dart';

/// Dữ liệu parse từ QR code ESP BLE Provisioning
class BleProvPayload {
  final String ver;
  final String name;       // tên BLE device: PROV_XXXXXX
  final String username;   // wifiprov
  final String pop;        // proof-of-possession
  final String transport;  // "ble"

  BleProvPayload({
    required this.ver,
    required this.name,
    required this.username,
    required this.pop,
    required this.transport,
  });

  factory BleProvPayload.fromJson(Map<String, dynamic> json) {
    return BleProvPayload(
      ver: json['ver'] ?? '',
      name: json['name'] ?? '',
      username: json['username'] ?? '',
      pop: json['pop'] ?? '',
      transport: json['transport'] ?? '',
    );
  }

  bool get isValid =>
      ver.isNotEmpty && name.isNotEmpty && transport == 'ble';
}

class ScanQrScreen extends StatefulWidget {
  const ScanQrScreen({super.key});

  @override
  State<ScanQrScreen> createState() => _ScanQrScreenState();
}

class _ScanQrScreenState extends State<ScanQrScreen>
    with WidgetsBindingObserver {
  final MobileScannerController _controller = MobileScannerController(
    detectionSpeed: DetectionSpeed.noDuplicates,
    facing: CameraFacing.back,
    torchEnabled: false,
  );

  bool _hasPermission = false;
  bool _isProcessing = false;
  bool _torchOn = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _requestPermission();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (!_controller.value.isInitialized) return;
    if (state == AppLifecycleState.resumed) {
      _controller.start();
    } else if (state == AppLifecycleState.paused) {
      _controller.stop();
    }
  }

  Future<void> _requestPermission() async {
    final status = await Permission.camera.request();
    if (mounted) {
      setState(() => _hasPermission = status.isGranted);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller.dispose();
    super.dispose();
  }

  // ─── Xử lý khi phát hiện QR ──────────────────────────────────────────────
  void _onDetect(BarcodeCapture capture) {
    if (_isProcessing) return;
    final barcode = capture.barcodes.firstOrNull;
    if (barcode == null || barcode.rawValue == null) return;

    final raw = barcode.rawValue!;
    _tryParsePayload(raw);
  }

  void _tryParsePayload(String raw) {
    // ESP BLE Prov QR payload là JSON thuần hoặc URL ?data=<json>
    String jsonStr = raw;

    // Nếu là URL dạng https://...?data=<json>
    if (raw.contains('?data=')) {
      try {
        final uri = Uri.parse(raw);
        jsonStr = uri.queryParameters['data'] ?? raw;
      } catch (_) {}
    }

    try {
      final decoded = jsonDecode(jsonStr) as Map<String, dynamic>;
      final payload = BleProvPayload.fromJson(decoded);

      if (!payload.isValid) {
        _showError(
            'QR không hợp lệ. Đây không phải QR code ESP BLE Provisioning.');
        return;
      }

      setState(() => _isProcessing = true);
      _controller.stop();

      // Navigate sang ManualWifiScreen
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => ManualWifiScreen(payload: payload),
        ),
      );
    } catch (e) {
      _showError('Không thể đọc QR code. Hãy quét QR từ ESP32.');
    }
  }

  void _showError(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg, style: GoogleFonts.poppins(fontSize: 13)),
        backgroundColor: Colors.red.shade700,
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) setState(() => _isProcessing = false);
    });
  }

  // ─── Manual entry ─────────────────────────────────────────────────────────
  void _showManualEntry() {
    final nameCtrl = TextEditingController();
    final popCtrl = TextEditingController(text: 'abcd1234');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          left: 24,
          right: 24,
          top: 24,
          bottom: MediaQuery.of(ctx).viewInsets.bottom + 32,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Nhập thủ công',
                style: GoogleFonts.poppins(
                    fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            TextField(
              controller: nameCtrl,
              decoration: InputDecoration(
                labelText: 'Tên BLE device (vd: PROV_AB12CD)',
                labelStyle:
                    GoogleFonts.poppins(fontSize: 13, color: Colors.grey),
                filled: true,
                fillColor: const Color(0xFFF5F5F5),
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: popCtrl,
              decoration: InputDecoration(
                labelText: 'Proof of Possession (PoP)',
                labelStyle:
                    GoogleFonts.poppins(fontSize: 13, color: Colors.grey),
                filled: true,
                fillColor: const Color(0xFFF5F5F5),
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none),
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(25)),
                ),
                onPressed: () {
                  final name = nameCtrl.text.trim();
                  if (name.isEmpty) return;
                  Navigator.pop(ctx);
                  final payload = BleProvPayload(
                    ver: 'v1',
                    name: name,
                    username: 'wifiprov',
                    pop: popCtrl.text.trim(),
                    transport: 'ble',
                  );
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                        builder: (_) => WifiListScreen(payload: payload)),
                  );
                },
                child: Text('Tiếp tục',
                    style: GoogleFonts.poppins(
                        color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.white, size: 26),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          'Scan Device QR',
          style: GoogleFonts.poppins(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 17),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(
              _torchOn ? Icons.flash_on : Icons.flash_off,
              color: _torchOn ? Colors.yellow : Colors.white,
              size: 24,
            ),
            onPressed: () {
              _controller.toggleTorch();
              setState(() => _torchOn = !_torchOn);
            },
          ),
        ],
      ),
      body: !_hasPermission
          ? _buildNoPermission()
          : Stack(
              fit: StackFit.expand,
              children: [
                // ── Camera thật ────────────────────────────────────────────
                MobileScanner(
                  controller: _controller,
                  onDetect: _onDetect,
                  errorBuilder: (ctx, err, child) => Center(
                    child: Text(
                      'Camera error: ${err.errorDetails?.message}',
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                ),

                // ── Overlay tối 4 góc ──────────────────────────────────────
                _buildScanOverlay(context),

                // ── UI phía dưới ───────────────────────────────────────────
                SafeArea(
                  child: Column(
                    children: [
                      const Spacer(),

                      // Hướng dẫn
                      Container(
                        margin: const EdgeInsets.symmetric(horizontal: 32),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 20, vertical: 12),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.55),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          'Quét QR code hiển thị trên Serial Monitor của ESP32\nhoặc từ màn hình OLED thiết bị',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.poppins(
                              color: Colors.white,
                              fontSize: 13,
                              height: 1.5),
                        ),
                      ),

                      const SizedBox(height: 20),

                      // Can't scan button
                      Text(
                        "Can't scan the QR code?",
                        style: GoogleFonts.poppins(
                            color: Colors.white70, fontSize: 13),
                      ),
                      const SizedBox(height: 10),

                      // Manual entry button
                      GestureDetector(
                        onTap: _showManualEntry,
                        child: Container(
                          margin: const EdgeInsets.symmetric(horizontal: 48),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 30, vertical: 14),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(30),
                            border: Border.all(
                                color: Colors.white30, width: 1),
                          ),
                          child: Text(
                            'Enter setup code manually',
                            style: GoogleFonts.poppins(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                                fontSize: 14),
                          ),
                        ),
                      ),

                      const SizedBox(height: 36),
                    ],
                  ),
                ),

                // Processing overlay
                if (_isProcessing)
                  Container(
                    color: Colors.black.withValues(alpha: 0.6),
                    child: const Center(
                      child: CircularProgressIndicator(color: Colors.white),
                    ),
                  ),
              ],
            ),
    );
  }

  Widget _buildNoPermission() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.camera_alt_outlined,
                color: Colors.white54, size: 64),
            const SizedBox(height: 20),
            Text(
              'Camera Permission Required',
              style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Text(
              'Cần quyền truy cập camera để quét QR code.',
              style: GoogleFonts.poppins(
                  color: Colors.white70, fontSize: 13),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 28),
            ElevatedButton(
              onPressed: () => openAppSettings(),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(25)),
                padding: const EdgeInsets.symmetric(
                    horizontal: 32, vertical: 14),
              ),
              child: Text('Open Settings',
                  style: GoogleFonts.poppins(
                      color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }

  // ── Viewfinder overlay (4 góc bracket) ──────────────────────────────────
  Widget _buildScanOverlay(BuildContext context) {
    final screenW = MediaQuery.of(context).size.width;
    final boxSize = screenW * 0.7;
    final top = MediaQuery.of(context).size.height * 0.2;

    return Stack(
      children: [
        // 4 vùng tối
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          height: top,
          child: Container(color: Colors.black.withValues(alpha: 0.55)),
        ),
        Positioned(
          top: top,
          left: 0,
          width: (screenW - boxSize) / 2,
          height: boxSize,
          child: Container(color: Colors.black.withValues(alpha: 0.55)),
        ),
        Positioned(
          top: top,
          right: 0,
          width: (screenW - boxSize) / 2,
          height: boxSize,
          child: Container(color: Colors.black.withValues(alpha: 0.55)),
        ),
        Positioned(
          top: top + boxSize,
          left: 0,
          right: 0,
          bottom: 0,
          child: Container(color: Colors.black.withValues(alpha: 0.55)),
        ),

        // 4 góc bracket (trắng)
        Positioned(
          top: top,
          left: (screenW - boxSize) / 2,
          child: SizedBox(
            width: boxSize,
            height: boxSize,
            child: CustomPaint(painter: _CornerPainter()),
          ),
        ),
      ],
    );
  }
}

/// Vẽ 4 góc bracket cho viewfinder
class _CornerPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white
      ..strokeWidth = 3.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    const len = 32.0;
    const r = 6.0;

    // Top-left
    canvas.drawLine(Offset(r, 0), Offset(len, 0), paint);
    canvas.drawLine(Offset(0, r), Offset(0, len), paint);
    canvas.drawArc(const Rect.fromLTWH(0, 0, r * 2, r * 2),
        3.14159, -3.14159 / 2, false, paint);

    // Top-right
    canvas.drawLine(Offset(size.width - len, 0), Offset(size.width - r, 0), paint);
    canvas.drawLine(Offset(size.width, r), Offset(size.width, len), paint);
    canvas.drawArc(Rect.fromLTWH(size.width - r * 2, 0, r * 2, r * 2),
        3.14159 * 1.5, 3.14159 / 2, false, paint);

    // Bottom-left
    canvas.drawLine(Offset(r, size.height), Offset(len, size.height), paint);
    canvas.drawLine(Offset(0, size.height - len), Offset(0, size.height - r), paint);
    canvas.drawArc(Rect.fromLTWH(0, size.height - r * 2, r * 2, r * 2),
        3.14159 / 2, 3.14159 / 2, false, paint);

    // Bottom-right
    canvas.drawLine(Offset(size.width - len, size.height),
        Offset(size.width - r, size.height), paint);
    canvas.drawLine(Offset(size.width, size.height - len),
        Offset(size.width, size.height - r), paint);
    canvas.drawArc(
        Rect.fromLTWH(size.width - r * 2, size.height - r * 2, r * 2, r * 2),
        0, 3.14159 / 2, false, paint);
  }

  @override
  bool shouldRepaint(_) => false;
}
