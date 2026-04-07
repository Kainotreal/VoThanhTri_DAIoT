import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_esp_ble_prov/flutter_esp_ble_prov.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:permission_handler/permission_handler.dart';
import '../utils/app_colors.dart';
import 'scan_qr_screen.dart' show BleProvPayload;
import 'device_connected_screen.dart';

// ═══════════════════════════════════════════════════════════════════════════
// ESP32 WiFi Provisioning Service UUIDs
// Matches esp-idf wifi_provisioning/scheme_ble custom UUID
// ═══════════════════════════════════════════════════════════════════════════
const String _kProvServiceUuid       = '021a9004-0382-4aea-bff4-6b3f1c5adfb4';
const String _kSessionCharUuid       = '021aff51-0382-4aea-bff4-6b3f1c5adfb4'; // session / handshake
const String _kConfigCharUuid        = '021aff52-0382-4aea-bff4-6b3f1c5adfb4'; // send wifi config
const String _kStatusCharUuid        = '021aff53-0382-4aea-bff4-6b3f1c5adfb4'; // read prov status

// Provisioning status codes returned by ESP32
const int _kProvStatusSuccess = 0;
const int _kProvStatusFailed  = 1;

// ═══════════════════════════════════════════════════════════════════════════

enum _ProvState {
  inputWifi,   // user nhập SSID/Pass
  scanning,    // đang scan BLE
  connecting,  // đang connect BLE
  sending,     // đang gửi WiFi creds
  waiting,     // chờ ESP32 xác nhận
  success,     // thành công
  error,       // lỗi
}

class BleProvisionScreen extends StatefulWidget {
  final BleProvPayload payload;
  const BleProvisionScreen({super.key, required this.payload});

  @override
  State<BleProvisionScreen> createState() => _BleProvisionScreenState();
}

class _BleProvisionScreenState extends State<BleProvisionScreen>
    with SingleTickerProviderStateMixin {
  _ProvState _state = _ProvState.inputWifi;
  String _statusMsg = '';
  String _errorMsg = '';

  final _ssidCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _obscurePass = true;

  late AnimationController _spinCtrl;

  @override
  void initState() {
    super.initState();
    _spinCtrl = AnimationController(
        vsync: this, duration: const Duration(seconds: 2))
      ..repeat();
  }

  @override
  void dispose() {
    _spinCtrl.dispose();
    super.dispose();
  }

  // ─── Bắt đầu provisioning ─────────────────────────────────────────────
  Future<void> _startProvisioning() async {
    final ssid = _ssidCtrl.text.trim();
    final pass = _passCtrl.text;

    if (ssid.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Vui lòng nhập tên WiFi (SSID)',
              style: GoogleFonts.poppins(fontSize: 13)),
          backgroundColor: Colors.red.shade700,
        ),
      );
      return;
    }

    // Xin quyền BLE
    final btStatus = await Permission.bluetoothScan.request();
    final btConnect = await Permission.bluetoothConnect.request();
    if (!btStatus.isGranted || !btConnect.isGranted) {
      _setError('Cần quyền Bluetooth để kết nối với ESP32');
      return;
    }

    _setState(_ProvState.scanning, 'Đang tìm và cấu hình thiết bị "${widget.payload.name}"...');
    
    try {
      // Sử dụng thư viện official của Espressif (Curve25519)
      final provPlugin = FlutterEspBleProv();
      
      // Hàm này thực hiện TẤT CẢ các bước: Scan -> Connect -> Security 2 Handshake -> Send -> Apply
      await provPlugin.provisionWifi(
        widget.payload.name,
        widget.payload.pop,
        ssid,
        pass,
      );
      
      _onProvisioningSuccess();
    } catch (e) {
      _setError('Lỗi Provisioning BLE: $e\nĐảm bảo ESP đang ở chế độ chờ.');
    }
  }

  void _onProvisioningSuccess() {
    if (!mounted) return;
    _setState(_ProvState.success, 'Provisioning thành công!');
    Future.delayed(const Duration(milliseconds: 800), () {
      if (mounted) {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const DeviceConnectedScreen()),
          (r) => false,
        );
      }
    });
  }

  void _setState(_ProvState state, String msg) {
    if (!mounted) return;
    setState(() {
      _state = state;
      _statusMsg = msg;
    });
  }

  void _setError(String msg) {
    if (!mounted) return;
    setState(() {
      _state = _ProvState.error;
      _errorMsg = msg;
    });
  }

  // ═══════════════════════════════════════════════════════════════════════
  // BUILD
  // ═══════════════════════════════════════════════════════════════════════

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          'BLE Provisioning',
          style: GoogleFonts.poppins(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.bold,
              fontSize: 17),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: _state == _ProvState.inputWifi
            ? _buildInputForm()
            : _buildProgressView(),
      ),
    );
  }

  // ─── Form nhập WiFi ───────────────────────────────────────────────────
  Widget _buildInputForm() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Device info card
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppColors.cardGradientStart, AppColors.cardGradientEnd],
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.bluetooth, color: Colors.white, size: 20),
                    const SizedBox(width: 8),
                    Text('Thiết bị tìm thấy',
                        style: GoogleFonts.poppins(
                            color: Colors.white70, fontSize: 12)),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  widget.payload.name,
                  style: GoogleFonts.poppins(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(
                  'Transport: BLE  •  PoP: ${widget.payload.pop}',
                  style: GoogleFonts.poppins(
                      color: Colors.white70, fontSize: 11),
                ),
              ],
            ),
          ),

          const SizedBox(height: 28),

          Text(
            'Nhập thông tin WiFi',
            style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary),
          ),
          const SizedBox(height: 8),
          Text(
            'ESP32 sẽ dùng thông tin này để kết nối vào mạng WiFi của bạn.',
            style: GoogleFonts.poppins(
                fontSize: 13, color: AppColors.textSecondary, height: 1.5),
          ),

          const SizedBox(height: 24),

          // SSID field
          _buildField(
            controller: _ssidCtrl,
            label: 'Tên WiFi (SSID)',
            hint: 'Nhập tên mạng WiFi',
            icon: Icons.wifi,
            obscure: false,
          ),
          const SizedBox(height: 16),

          // Password field
          _buildField(
            controller: _passCtrl,
            label: 'Mật khẩu WiFi',
            hint: 'Nhập mật khẩu',
            icon: Icons.lock_outline,
            obscure: _obscurePass,
            suffix: IconButton(
              icon: Icon(
                _obscurePass ? Icons.visibility_off : Icons.visibility,
                color: Colors.grey,
                size: 20,
              ),
              onPressed: () =>
                  setState(() => _obscurePass = !_obscurePass),
            ),
          ),

          const SizedBox(height: 32),

          SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton.icon(
              icon: const Icon(Icons.bluetooth_searching, color: Colors.white),
              label: Text('Bắt đầu Provisioning',
                  style: GoogleFonts.poppins(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: Colors.white)),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(28)),
                elevation: 0,
              ),
              onPressed: _startProvisioning,
            ),
          ),

          const SizedBox(height: 16),

          Center(
            child: Text(
              'ESP32 phải đang bật và hiển thị QR code',
              style: GoogleFonts.poppins(
                  fontSize: 12, color: AppColors.textSecondary),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    required bool obscure,
    Widget? suffix,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary)),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          obscureText: obscure,
          style: GoogleFonts.poppins(fontSize: 15),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: GoogleFonts.poppins(
                fontSize: 14, color: Colors.grey.shade400),
            prefixIcon: Icon(icon, color: AppColors.primary, size: 20),
            suffixIcon: suffix,
            filled: true,
            fillColor: const Color(0xFFF5F5F5),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide:
                  const BorderSide(color: AppColors.primary, width: 1.5),
            ),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          ),
        ),
      ],
    );
  }

  // ─── Progress / Status view ────────────────────────────────────────────
  Widget _buildProgressView() {
    if (_state == _ProvState.error) return _buildErrorView();
    if (_state == _ProvState.success) return _buildSuccessView();

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Spinner
            RotationTransition(
              turns: _spinCtrl,
              child: Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.primary, width: 4),
                ),
                child: const Icon(Icons.bluetooth_searching,
                    color: AppColors.primary, size: 40),
              ),
            ),

            const SizedBox(height: 32),

            // State icon + label row
            _buildStateStep('1. Scan BLE', _state.index >= 1),
            const SizedBox(height: 12),
            _buildStateStep('2. Kết nối thiết bị', _state.index >= 2),
            const SizedBox(height: 12),
            _buildStateStep('3. Gửi WiFi credentials', _state.index >= 3),
            const SizedBox(height: 12),
            _buildStateStep('4. Chờ ESP32 kết nối mạng', _state.index >= 4),

            const SizedBox(height: 32),

            Text(
              _statusMsg,
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                  fontSize: 14,
                  color: AppColors.textSecondary,
                  height: 1.5),
            ),

            const SizedBox(height: 24),

            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text('Huỷ',
                  style: GoogleFonts.poppins(
                      color: Colors.red.shade400, fontSize: 13)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStateStep(String label, bool done) {
    return Row(
      children: [
        Container(
          width: 24,
          height: 24,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: done ? AppColors.primary : Colors.grey.shade200,
          ),
          child: Icon(
            done ? Icons.check : Icons.circle,
            color: done ? Colors.white : Colors.grey.shade400,
            size: 14,
          ),
        ),
        const SizedBox(width: 12),
        Text(label,
            style: GoogleFonts.poppins(
                fontSize: 14,
                color: done ? AppColors.textPrimary : Colors.grey,
                fontWeight:
                    done ? FontWeight.w600 : FontWeight.normal)),
      ],
    );
  }

  Widget _buildErrorView() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: Colors.red.shade50,
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.error_outline,
                  color: Colors.red.shade700, size: 40),
            ),
            const SizedBox(height: 20),
            Text('Provisioning Thất Bại',
                style: GoogleFonts.poppins(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary)),
            const SizedBox(height: 12),
            Text(
              _errorMsg,
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                  fontSize: 13,
                  color: AppColors.textSecondary,
                  height: 1.6),
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.qr_code_scanner, color: Colors.white),
                label: Text('Quét lại QR',
                    style: GoogleFonts.poppins(
                        color: Colors.white, fontWeight: FontWeight.bold)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(25)),
                ),
                onPressed: () => Navigator.of(context)
                  ..pop()
                  ..pop(),
              ),
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: () {
                setState(() {
                  _state = _ProvState.inputWifi;
                  _errorMsg = '';
                });
              },
              child: Text('Thử lại',
                  style: GoogleFonts.poppins(color: AppColors.primary)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSuccessView() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 90,
              height: 90,
              decoration: BoxDecoration(
                color: Colors.green.shade50,
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.check_circle,
                  color: Colors.green.shade600, size: 50),
            ),
            const SizedBox(height: 20),
            Text('Provisioning Thành Công!',
                style: GoogleFonts.poppins(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary)),
            const SizedBox(height: 8),
            Text('ESP32 đã kết nối WiFi.',
                style: GoogleFonts.poppins(
                    fontSize: 14,
                    color: AppColors.textSecondary)),
          ],
        ),
      ),
    );
  }
}
