import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:esp_provisioning_ble/esp_provisioning_ble.dart';
import 'package:google_fonts/google_fonts.dart';

import '../utils/app_colors.dart';
import '../utils/transport_ble.dart';
import 'scan_qr_screen.dart' show BleProvPayload;
import 'device_connected_screen.dart';

class WifiListScreen extends StatefulWidget {
  final BleProvPayload payload;
  const WifiListScreen({super.key, required this.payload});

  @override
  State<WifiListScreen> createState() => _WifiListScreenState();
}

class _WifiListScreenState extends State<WifiListScreen> {
  bool _isConnecting = true;
  String _statusMessage = "Đang tìm kiếm thiết bị BLE...";
  
  EspProv? _prov;
  List<WifiAP> _wifiNetworks = [];
  bool _isScanningWifi = false;

  StreamSubscription<List<ScanResult>>? _scanSub;

  @override
  void initState() {
    super.initState();
    _startSetupFlow();
  }

  @override
  void dispose() {
    _scanSub?.cancel();
    _prov?.dispose();
    super.dispose();
  }

  void _setStatus(String msg) {
    if (mounted) {
      setState(() => _statusMessage = msg);
    }
  }

  Future<void> _startSetupFlow() async {
    try {
      // 1. Quét tìm thiết bị BLE theo tên
      _setStatus("Đang tìm thiết bị ${widget.payload.name}...");
      
      await FlutterBluePlus.startScan(timeout: const Duration(seconds: 10));
      
      BluetoothDevice? targetDevice;
      
      // Chờ tìm thấy thiết bị
      await for (var results in FlutterBluePlus.scanResults) {
        for (var r in results) {
          if (r.device.advName == widget.payload.name) {
            targetDevice = r.device;
            FlutterBluePlus.stopScan();
            break;
          }
        }
        if (targetDevice != null) break;
      }

      if (targetDevice == null) {
         throw Exception("Không tìm thấy thiết bị Bluetooth với tên ${widget.payload.name}. Hãy chắc chắn thiết bị đã bật.");
      }

      // 2. Khởi tạo Prov và Session
      _setStatus("Đang kết nối để trao đổi khoá bảo mật...");
      _prov = EspProv(
        transport: TransportBLE(targetDevice),
        security: Security1(pop: widget.payload.pop),
      );

      bool connected = await _prov!.transport.connect();
      if (!connected) {
         throw Exception("Không thể kết nối GATT tới thiết bị. Vui lòng tắt/bật lại Bluetooth trên điện thoại.");
      }

      var sessionStatus = await _prov!.establishSession();
      if (sessionStatus != EstablishSessionStatus.connected) {
         throw Exception("Lỗi bảo mật (Session): $sessionStatus. Kiểm tra lại mã PoP.");
      }

      // 3. Quét danh sách WiFi xung quanh ESP32
      _setStatus("Đăng đọc danh sách mạng Wi-Fi từ thiết bị...");
      _scanWifi();

    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isConnecting = false;
        _statusMessage = "Lỗi: $e";
      });
    }
  }

  Future<void> _scanWifi() async {
     setState(() {
       _isScanningWifi = true;
       _isConnecting = false;
     });
     
     try {
       // Gọi lệnh quét
       var list = await _prov!.startScanWiFi();
       // Lọc trùng lặp dựa vào SSID
       var uniqueNetworks = <String, WifiAP>{};
       for (var net in list) {
         if (net.ssid.isNotEmpty) {
            uniqueNetworks[net.ssid] = net;
         }
       }

       setState(() {
         _wifiNetworks = uniqueNetworks.values.toList();
         // Sắp xếp theo RSSI mạnh đến yếu
         _wifiNetworks.sort((a, b) => b.rssi.compareTo(a.rssi));
       });
     } catch(e) {
       _showErrorSnackBar("Không thể quét Wi-Fi: $e");
     } finally {
       setState(() {
         _isScanningWifi = false;
       });
     }
  }

  void _showErrorSnackBar(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: Colors.red.shade700),
    );
  }

  void _promptPassword(WifiAP network) {
    final TextEditingController passCtrl = TextEditingController();
    bool isObscure = true;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              title: Text('Nhập mật khẩu Wi-Fi',
                  style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 18)),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Mạng: ${network.ssid}', style: GoogleFonts.poppins(fontSize: 14)),
                  const SizedBox(height: 16),
                  TextField(
                    controller: passCtrl,
                    obscureText: isObscure,
                    decoration: InputDecoration(
                      hintText: 'Mật khẩu',
                      hintStyle: GoogleFonts.poppins(fontSize: 14, color: Colors.grey.shade400),
                      filled: true,
                      fillColor: Colors.grey.shade100,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                      suffixIcon: IconButton(
                        icon: Icon(isObscure ? Icons.visibility_off : Icons.visibility, color: Colors.grey),
                        onPressed: () {
                          setDialogState(() => isObscure = !isObscure);
                        },
                      ),
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: Text('Huỷ', style: GoogleFonts.poppins(color: Colors.grey)),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))
                  ),
                  onPressed: () {
                    Navigator.pop(ctx);
                    _sendProvisioningConfig(network.ssid, passCtrl.text);
                  },
                  child: Text('Kết nối', style: GoogleFonts.poppins(color: Colors.white)),
                ),
              ],
            );
          }
        );
      }
    );
  }

  Future<void> _sendProvisioningConfig(String ssid, String password) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        content: Row(
          children: [
            const CircularProgressIndicator(color: AppColors.primary),
            const SizedBox(width: 20),
            Expanded(child: Text("Đang cấu hình thiết bị...", style: GoogleFonts.poppins())),
          ],
        ),
      )
    );

    try {
      await _prov!.sendWifiConfig(ssid: ssid, password: password);
      await _prov!.applyWifiConfig();

      // Cấu hình thành công, disconnect ble và chuyển trang
      await _prov!.transport.disconnect();
      if (!mounted) return;
      Navigator.pop(context); // close dialog
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const DeviceConnectedScreen()),
        (route) => false,
      );
    } catch (e) {
      if (!mounted) return;
      Navigator.pop(context); // close dialog
      _showErrorSnackBar("Cấu hình thất bại: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text('Select Wi-Fi Network',
            style: GoogleFonts.poppins(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.bold,
                fontSize: 17)),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
        leading: BackButton(
          color: Colors.black,
          onPressed: () {
             _prov?.transport.disconnect();
             Navigator.pop(context);
          }
        ),
      ),
      body: _isConnecting || (_statusMessage.isNotEmpty && _statusMessage.startsWith("Lỗi"))
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                   if (_isConnecting) const CircularProgressIndicator(color: AppColors.primary),
                   if (_isConnecting) const SizedBox(height: 24),
                   if (!_isConnecting) const Icon(Icons.error_outline, color: Colors.red, size: 60),
                   if (!_isConnecting) const SizedBox(height: 16),
                   Padding(
                     padding: const EdgeInsets.symmetric(horizontal: 32),
                     child: Text(
                       _statusMessage,
                       textAlign: TextAlign.center,
                       style: GoogleFonts.poppins(
                           color: _isConnecting ? Colors.grey.shade700 : Colors.red.shade700, 
                           fontSize: 14,
                           fontWeight: _isConnecting ? FontWeight.normal : FontWeight.w500
                       ),
                     ),
                   ),
                   if (!_isConnecting) const SizedBox(height: 24),
                   if (!_isConnecting) ElevatedButton(
                       style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
                       onPressed: () {
                           setState(() {
                             _isConnecting = true;
                             _statusMessage = "Đang khởi động lại BLE...";
                           });
                           _startSetupFlow();
                       },
                       child: const Text("Thử Lại")
                   )
                ],
              ),
            )
          : Column(
             crossAxisAlignment: CrossAxisAlignment.start,
             children: [
               Padding(
                 padding: const EdgeInsets.all(20.0),
                 child: Text(
                   "Để tiếp tục cài đặt ${widget.payload.name}, vui lòng chọn mạng Wi-Fi và nhập mật khẩu.",
                   style: GoogleFonts.poppins(color: AppColors.textSecondary, fontSize: 14, height: 1.5),
                 ),
               ),
               Padding(
                 padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                 child: Row(
                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
                   children: [
                     Text(
                       "Danh sách mạng",
                       style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 16),
                     ),
                     IconButton(
                       icon: _isScanningWifi 
                         ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primary))
                         : const Icon(Icons.refresh, color: Colors.black87),
                       onPressed: _isScanningWifi ? null : _scanWifi,
                     )
                   ],
                 ),
               ),
               const Divider(height: 1),
               Expanded(
                 child: _wifiNetworks.isEmpty && !_isScanningWifi
                   ? Center(child: Text("Không tìm thấy mạng Wi-Fi nào", style: GoogleFonts.poppins(color: Colors.grey)))
                   : ListView.separated(
                       itemCount: _wifiNetworks.length,
                       separatorBuilder: (ctx, idx) => const Divider(height: 1, indent: 20),
                       itemBuilder: (ctx, idx) {
                          final net = _wifiNetworks[idx];
                          return ListTile(
                            contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 4),
                            leading: const Icon(Icons.wifi, color: Colors.black87),
                            title: Text(net.ssid, style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w500)),
                            trailing: net.private // true nếu mạng có pass
                              ? const Icon(Icons.lock, size: 16, color: Colors.grey)
                              : null,
                            onTap: () => _promptPassword(net),
                          );
                       },
                   ),
               )
             ],
          ),
    );
  }
}
