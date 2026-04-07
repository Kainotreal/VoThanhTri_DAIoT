import 'dart:typed_data';
import 'package:esp_provisioning_ble/esp_provisioning_ble.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';

class TransportBLE implements ProvTransport {
  final BluetoothDevice device;
  final String serviceUUID;
  late final Map<String, String> nuLookup;
  final Map<String, String> lockupTable;

  static const PROV_BLE_SERVICE = '021a9004-0382-4aea-bff4-6b3f1c5adfb4';
  static const PROV_BLE_EP = {
    'prov-scan': 'ff50',
    'prov-session': 'ff51',
    'prov-config': 'ff52',
    'proto-ver': 'ff53',
    'custom-data': 'ff54',
  };

  Map<String, BluetoothCharacteristic> characteristicsMatches = {};

  TransportBLE(this.device,
      {this.serviceUUID = PROV_BLE_SERVICE, this.lockupTable = PROV_BLE_EP}) {
    nuLookup = {
      for (var name in lockupTable.keys)
        name: serviceUUID.substring(0, 4) +
            int.parse(lockupTable[name]!, radix: 16)
                .toRadixString(16)
                .padLeft(4, '0') +
            serviceUUID.substring(8)
    };
  }

  @override
  Future<bool> connect() async {
    try {
      await device.connect(autoConnect: false, mtu: null);
      if (device.mtuNow >= 256) {
         // good enough
      } else {
         await device.requestMtu(256);
      }
      
      List<BluetoothService> services = await device.discoverServices();
      for (var service in services) {
        // Log service để debug
        print("Discovered service: ${service.uuid}");
        // Thay vì so sánh chính xác 100%, ta chỉ cần lấy đúng Service có chứa các đặc tính (char) ff50, ff51...
        // ESP-IDF thay đổi Base UUID tùy phiên bản nên so sánh cứng sẽ lỗi!
        for (var char in service.characteristics) {
           String charUuid = char.uuid.toString().toLowerCase();
           for(var ep in lockupTable.keys) {
              String epHex = lockupTable[ep]!.toLowerCase();
              // Nếu UUID của characteristic chứa ví dụ 'ff51' -> chính là nó!
              if (charUuid.contains(epHex)) {
                  print("Matched Endpoint $ep -> ${char.uuid}");
                  characteristicsMatches[ep] = char;
                  // Nếu đây là Service chính xác chứa prov-session, ta ngầm hiểu nó là PROV Service
              }
           }
        }
      }
      return device.isConnected;
    } catch (e) {
      print("Error connecting: $e");
      return false;
    }
  }

  @override
  Future<Uint8List> sendReceive(String? epName, Uint8List? data) async {
    if (epName == null || !characteristicsMatches.containsKey(epName)) {
        throw Exception("Endpoint $epName not found");
    }
    BluetoothCharacteristic char = characteristicsMatches[epName]!;
    
    List<int> response = [];
    
    // Đăng ký nhận Notify thay vì Read thủ công nếu đặc tính hỗ trợ
    if (char.properties.notify || char.properties.indicate) {
      if (!char.isNotifying) {
        await char.setNotifyValue(true);
      }
      
      // Tạo một stream đợi phản hồi không rỗng (chờ sẵn trước khi ghi)
      var futureResponse = char.onValueReceived
          .firstWhere((val) => val.isNotEmpty)
          .timeout(const Duration(seconds: 5), onTimeout: () => <int>[]);
          
      if (data != null && data.isNotEmpty) {
        await char.write(data.toList(), withoutResponse: false);
      }
      
      response = await futureResponse;
    } else {
      // Fallback cho chế độ read truyền thống, phải đợi một lúc cho ESP32 xử lý xong
      if (data != null && data.isNotEmpty) {
        await char.write(data.toList(), withoutResponse: false);
      }
      await Future.delayed(const Duration(milliseconds: 500));
      response = await char.read();
    }
    
    return Uint8List.fromList(response);
  }

  @override
  Future<bool> disconnect() async {
    try {
      await device.disconnect();
      return true;
    } catch (e) {
      return false;
    }
  }

  @override
  Future<bool> checkConnect() async {
    return device.isConnected;
  }
}
