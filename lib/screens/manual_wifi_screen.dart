import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:esp_provisioning_ble/esp_provisioning_ble.dart';
import '../utils/app_colors.dart';
import '../utils/transport_ble.dart';
import 'scan_qr_screen.dart' show BleProvPayload;
import 'device_connecting_screen.dart';

class ManualWifiScreen extends StatefulWidget {
  final BleProvPayload payload;
  const ManualWifiScreen({super.key, required this.payload});

  @override
  State<ManualWifiScreen> createState() => _ManualWifiScreenState();
}

class _ManualWifiScreenState extends State<ManualWifiScreen> {
  final TextEditingController _ssidController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _isLoading = false;
  String _statusMessage = "";

  Future<void> _submitWifi() async {
    final ssid = _ssidController.text.trim();
    final password = _passwordController.text.trim();

    if (ssid.isEmpty) {
      _showSnackBar('Vui lòng nhập tên WiFi');
      return;
    }

    setState(() {
       _isLoading = true;
       _statusMessage = "Đang quét tìm thiết bị ${widget.payload.name}...";
    });

    try {
      // 1. Quét tìm thiết bị
      BluetoothDevice? targetDevice;
      await FlutterBluePlus.startScan(timeout: const Duration(seconds: 10));
      
      await for (var results in FlutterBluePlus.scanResults) {
        for (var r in results) {
          if (r.device.advName == widget.payload.name || r.device.platformName == widget.payload.name) {
            targetDevice = r.device;
            break;
          }
        }
        if (targetDevice != null) break;
      }
      await FlutterBluePlus.stopScan();

      if (targetDevice == null) {
        throw Exception("Không tìm thấy thiết bị Bluetooth ${widget.payload.name}.");
      }

      // 2. Kết nối và thiết lập phiên
      setState(() => _statusMessage = "Đang kết nối tới thiết bị...");
      final transport = TransportBLE(targetDevice);
      final prov = EspProv(transport: transport, security: Security1(pop: widget.payload.pop));
      
      bool connected = await transport.connect();
      if (!connected) throw Exception("Không thể kết nối GATT.");

      setState(() => _statusMessage = "Đang thiết lập phiên bảo mật...");
      final status = await prov.establishSession();
      
        if (status == EstablishSessionStatus.connected) {
        setState(() => _statusMessage = "Đang gửi cấu hình Wi-Fi...");
        await prov.sendWifiConfig(ssid: ssid, password: password);
        await prov.applyWifiConfig();
        
        if (mounted) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const DeviceConnectingScreen(),
            ),
          );
        }
      } else {
        throw Exception("Lỗi Session: $status");
      }
    } catch (e) {
      if (mounted) _showSnackBar('Lỗi: $e');
    } finally {
      if (mounted) setState(() {
        _isLoading = false;
        _statusMessage = "";
      });
    }
  }

  void _showSnackBar(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text('Setup WiFi thủ công', style: GoogleFonts.poppins(color: Colors.black, fontSize: 18, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
        leading: const BackButton(color: Colors.black),
      ),
      body: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Nhập thông tin Wi-Fi', style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Text('Sử dụng cách này nếu việc quét Wi-Fi tự động gặp lỗi.', style: GoogleFonts.poppins(fontSize: 14, color: AppColors.textSecondary)),
                const SizedBox(height: 32),
                
                _label('Tên Wi-Fi (SSID)'),
                const SizedBox(height: 8),
                _buildField(_ssidController, 'Nhập tên WiFi', Icons.wifi),
                
                const SizedBox(height: 20),
                
                _label('Mật khẩu Wi-Fi'),
                const SizedBox(height: 8),
                _buildField(_passwordController, 'Nhập mật khẩu', Icons.lock_outline, obscure: true),
                
                const Spacer(),
                
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _submitWifi,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                    child: Text('Kết nối ngay', style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
          if (_isLoading)
            Container(
              color: Colors.black.withOpacity(0.5),
              child: Center(
                child: Card(
                  margin: const EdgeInsets.symmetric(horizontal: 40),
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const CircularProgressIndicator(),
                        const SizedBox(height: 20),
                        Text(_statusMessage, textAlign: TextAlign.center, style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w500)),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _label(String text) => Text(text, style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600));

  Widget _buildField(TextEditingController controller, String hint, IconData icon, {bool obscure = false}) {
    return TextField(
      controller: controller,
      obscureText: obscure,
      style: GoogleFonts.poppins(fontSize: 14),
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: Icon(icon),
        filled: true,
        fillColor: Colors.grey[100],
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
      ),
    );
  }
}
