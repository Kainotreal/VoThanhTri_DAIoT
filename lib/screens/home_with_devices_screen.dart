import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mqtt_client/mqtt_client.dart';
import 'package:mqtt_client/mqtt_server_client.dart';
import '../utils/app_colors.dart';
import 'add_device_screen.dart';
import 'device_list_screen.dart';
import 'control_device_screen.dart';

class HomeWithDevicesScreen extends StatefulWidget {
  const HomeWithDevicesScreen({super.key});

  @override
  State<HomeWithDevicesScreen> createState() => _HomeWithDevicesScreenState();
}

class _HomeWithDevicesScreenState extends State<HomeWithDevicesScreen> {
  int _navIdx = 0;
  int _roomIdx = 1;
  final _rooms = ['All Rooms (37)', 'Living Room (8)', 'Bedroom'];

  late MqttServerClient _mqttClient;
  final String _broker = "broker.emqx.io";
  final String _topicState = "smartify/relay/state";
  final String _topicControl = "smartify/relay/control";

  final _devices = [
    {'name': 'Smart Lamp', 'sub': 'Wi-Fi', 'img': 'assets/ic_lamp_round.png', 'on': false},
    {'name': 'Smart V1 CCTV', 'sub': 'Wi-Fi', 'img': 'assets/ic_lamp_tube.png', 'on': false},
    {'name': 'Stereo Speaker', 'sub': 'Bluetooth', 'img': 'assets/ic_lamp_tube.png', 'on': false},
    {'name': 'Router', 'sub': 'Wi-Fi', 'img': 'assets/ic_lamp_tube.png', 'on': false},
    {'name': 'Air Conditioner', 'sub': 'Bluetooth', 'img': 'assets/ic_lamp_round.png', 'on': false},
    {'name': 'Smart Webcam', 'sub': 'Wi-Fi', 'img': 'assets/ic_lamp_tube.png', 'on': false},
    {'name': 'Smart V2 CCTV', 'sub': 'Wi-Fi', 'img': 'assets/ic_lamp_tube.png', 'on': false},
    {'name': 'Smart V3 CCTV', 'sub': 'Wi-Fi', 'img': 'assets/ic_lamp_tube.png', 'on': false},
  ];

  @override
  void initState() {
    super.initState();
    _connectMqtt();
  }

  @override
  void dispose() {
    _mqttClient.disconnect();
    super.dispose();
  }

  Future<void> _connectMqtt() async {
    _mqttClient = MqttServerClient(_broker, 'flutter_home_${DateTime.now().millisecondsSinceEpoch}');
    _mqttClient.port = 1883;
    _mqttClient.keepAlivePeriod = 60;
    _mqttClient.logging(on: false);

    final connMess = MqttConnectMessage()
        .withClientIdentifier(_mqttClient.clientIdentifier)
        .startClean();
    _mqttClient.connectionMessage = connMess;

    try {
      await _mqttClient.connect();
    } catch (e) {
      debugPrint('MQTT Home connection failed: $e');
      return;
    }

    if (_mqttClient.connectionStatus!.state == MqttConnectionState.connected) {
      _mqttClient.subscribe(_topicState, MqttQos.atLeastOnce);
      _mqttClient.updates!.listen((List<MqttReceivedMessage<MqttMessage>> c) {
        final recMess = c[0].payload as MqttPublishMessage;
        final pt = MqttPublishPayload.bytesToStringAsString(recMess.payload.message);

        if (c[0].topic == _topicState) {
          bool? newState;
          try {
            final Map<String, dynamic> data = jsonDecode(pt);
            if (data.containsKey('state')) newState = (data['state'] == 1);
          } catch (e) {
            if (pt == '1' || pt.contains('"state":1')) newState = true;
            else if (pt == '0' || pt.contains('"state":0')) newState = false;
          }

          if (newState != null && mounted) {
            setState(() {
              int idx = _devices.indexWhere((d) => d['name'] == 'Smart Lamp');
              if (idx != -1) {
                _devices[idx]['on'] = newState!;
              }
            });
          }
        }
      });
    }
  }

  void _toggleMqtt(String name, bool val) {
    if (name != 'Smart Lamp') return;
    if (_mqttClient.connectionStatus?.state != MqttConnectionState.connected) return;

    final builder = MqttClientPayloadBuilder();
    builder.addString(val ? "1" : "0");
    _mqttClient.publishMessage(_topicControl, MqttQos.atLeastOnce, builder.payload!);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F0F5),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header (CLEAN)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(children: [
                          Text('My Home',
                              style: GoogleFonts.poppins(
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.textPrimary)),
                          const SizedBox(width: 4),
                          const Icon(Icons.keyboard_arrow_down, size: 20),
                        ]),
                        Row(children: [
                          _headerBtn(child: Image.asset('assets/ic_ai_robot.png', width: 22, height: 22)),
                          const SizedBox(width: 8),
                          _headerBtn(
                            child: Stack(children: [
                              Image.asset('assets/ic_bell.png', width: 22, height: 22),
                              Positioned(right: 0, top: 0,
                                  child: Container(width: 7, height: 7,
                                      decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle))),
                            ]),
                          ),
                        ]),
                      ],
                    ),
                    const SizedBox(height: 16),

                    _weatherCard(),
                    const SizedBox(height: 18),

                    _categoryRow(),
                    const SizedBox(height: 18),

                    Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                      Text('All Devices', style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
                      const Icon(Icons.more_vert, color: Colors.black54),
                    ]),
                    const SizedBox(height: 14),

                    // Room Chips (CLEAN)
                    SizedBox(
                      height: 38,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: _rooms.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 10),
                        itemBuilder: (ctx, i) {
                          final sel = i == _roomIdx;
                          return GestureDetector(
                            onTap: () => setState(() => _roomIdx = i),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 18),
                              decoration: BoxDecoration(
                                color: sel ? AppColors.primary : Colors.white,
                                borderRadius: BorderRadius.circular(19),
                                border: sel ? null : Border.all(color: Colors.grey.shade300),
                              ),
                              alignment: Alignment.center,
                              child: Text(_rooms[i],
                                  style: GoogleFonts.poppins(
                                      fontSize: 12,
                                      color: sel ? Colors.white : AppColors.textPrimary,
                                      fontWeight: sel ? FontWeight.w600 : FontWeight.normal)),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Grid (CLEAN & NO GHOST ELEMENTS)
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 14,
                        mainAxisSpacing: 14,
                        childAspectRatio: 1.05,
                      ),
                      itemCount: _devices.length,
                      itemBuilder: (ctx, i) => _deviceCard(i),
                    ),
                    const SizedBox(height: 88),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      floatingActionButton: FloatingActionButton(
          backgroundColor: AppColors.primary,
          onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AddDeviceScreen())),
          child: const Icon(Icons.add, color: Colors.white, size: 28)),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _navIdx,
        onTap: (i) => setState(() => _navIdx = i),
        type: BottomNavigationBarType.fixed,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: Colors.grey.shade400,
        backgroundColor: Colors.white,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home_filled), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.check_box_outlined), label: 'Smart'),
          BottomNavigationBarItem(icon: Icon(Icons.insert_chart_outlined_rounded), label: 'Reports'),
          BottomNavigationBarItem(icon: Icon(Icons.person_outline_rounded), label: 'Account'),
        ],
      ),
    );
  }

  Widget _headerBtn({required Widget child}) {
    return Container(
      decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
      padding: const EdgeInsets.all(9),
      child: child,
    );
  }

  Widget _weatherCard() {
    return Container(
      width: double.infinity,
      height: 140,
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [Color(0xFF3655E8), Color(0xFF5A78FF)]),
        borderRadius: BorderRadius.circular(20),
      ),
      padding: const EdgeInsets.all(18),
      child: Row(children: [
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
          Text('20°C', style: GoogleFonts.poppins(fontSize: 34, fontWeight: FontWeight.bold, color: Colors.white, height: 1)),
          Text('New York City, USA', style: GoogleFonts.poppins(fontSize: 11, color: Colors.white70)),
          Text('Today Cloudy', style: GoogleFonts.poppins(fontSize: 12, color: Colors.white)),
          const Spacer(),
          Row(children: [
            const Icon(Icons.eco_outlined, size: 10, color: Colors.white70),
            const SizedBox(width: 2),
            Text('AQI 92', style: GoogleFonts.poppins(fontSize: 10, color: Colors.white70)),
            const SizedBox(width: 8),
            const Icon(Icons.water_drop_outlined, size: 10, color: Colors.white70),
            const SizedBox(width: 2),
            Text('78.2%', style: GoogleFonts.poppins(fontSize: 10, color: Colors.white70)),
          ]),
        ])),
        Image.asset('assets/weather_cloud_sun.png', width: 100, fit: BoxFit.contain),
      ]),
    );
  }

  Widget _categoryRow() {
    final cats = [
      {'label': 'Lightning', 'num': '12', 'icon': Icons.lightbulb_outline, 'color': const Color(0xFFFFF8E7)},
      {'label': 'Cameras', 'num': '8', 'icon': Icons.videocam_outlined, 'color': const Color(0xFFF0EEFF)},
      {'label': 'Electrical', 'num': '6', 'icon': Icons.electrical_services, 'color': const Color(0xFFFFEEE8)},
    ];
    return Row(children: cats.map((c) => Expanded(
      child: Container(
        margin: EdgeInsets.only(right: c == cats.last ? 0 : 12),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: c['color'] as Color, borderRadius: BorderRadius.circular(16)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(c['icon'] as IconData, size: 24,
              color: c['label'] == 'Lightning' ? Colors.orange : (c['label'] == 'Cameras' ? Colors.deepPurple : Colors.deepOrange)),
          const SizedBox(height: 8),
          Text(c['label'] as String, style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.textPrimary)),
          Text('${c['num']} devices', style: GoogleFonts.poppins(fontSize: 11, color: AppColors.textSecondary)),
        ]),
      ),
    )).toList());
  }

  Widget _deviceCard(int i) {
    final d = _devices[i];
    bool isOn = d['on'] as bool;
    return Container(
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)),
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            SizedBox(
              width: 40, height: 50,
              child: Image.asset(d['img'] as String, fit: BoxFit.contain),
            ),
            Switch(
              value: isOn,
              activeColor: AppColors.primary,
              onChanged: (v) {
                setState(() => _devices[i]['on'] = v);
                _toggleMqtt(d['name'] as String, v);
              },
            ),
          ]),
          const Spacer(),
          Text(d['name'] as String,
              style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.textPrimary),
              maxLines: 1, overflow: TextOverflow.ellipsis),
          const SizedBox(height: 4),
          Row(children: [
            Icon(d['sub'] == 'Bluetooth' ? Icons.bluetooth : Icons.wifi, size: 11, color: Colors.grey),
            const SizedBox(width: 4),
            Text(d['sub'] as String, style: GoogleFonts.poppins(fontSize: 11, color: Colors.grey.shade500)),
          ]),
        ],
      ),
    );
  }
}
