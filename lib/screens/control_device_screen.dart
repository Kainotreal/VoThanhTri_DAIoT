import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mqtt_client/mqtt_client.dart';
import 'package:mqtt_client/mqtt_server_client.dart';
import '../utils/app_colors.dart';

class ControlDeviceScreen extends StatefulWidget {
  const ControlDeviceScreen({super.key});

  @override
  State<ControlDeviceScreen> createState() => _ControlDeviceScreenState();
}

class _ControlDeviceScreenState extends State<ControlDeviceScreen> {
  bool _isOn = false;
  bool _isLoading = true; // Initializing as true until first sync
  int _tab = 0;
  double _brightness = 0.85;
  final _tabs = ['White', 'Color', 'Scene'];

  late MqttServerClient _mqttClient;
  final String _broker = "broker.emqx.io";
  final int _port = 1883;
  final String _topicState = "smartify/relay/state";
  final String _topicControl = "smartify/relay/control";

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
    _mqttClient = MqttServerClient(_broker, 'flutter_ctrl_${DateTime.now().millisecondsSinceEpoch}');
    _mqttClient.port = _port;
    _mqttClient.logging(on: false);
    _mqttClient.keepAlivePeriod = 60;
    
    final connMess = MqttConnectMessage()
        .withClientIdentifier(_mqttClient.clientIdentifier)
        .startClean();
    _mqttClient.connectionMessage = connMess;

    try {
      await _mqttClient.connect();
    } catch (e) {
      debugPrint('MQTT Ctrl connection failed: $e');
      if (mounted) setState(() => _isLoading = false);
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
              _isOn = newState!;
              _isLoading = false;
            });
          }
        }
      });
    }
  }

  void _toggleDevice(bool val) {
    if (_mqttClient.connectionStatus?.state != MqttConnectionState.connected) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Not connected to MQTT broker')));
      return;
    }

    // Pessimistic update: wait for feedback from ESP32
    setState(() => _isLoading = true);

    final builder = MqttClientPayloadBuilder();
    builder.addString(val ? "1" : "0");
    _mqttClient.publishMessage(_topicControl, MqttQos.atLeastOnce, builder.payload!);
  }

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
        title: Text('Control Device',
            style: GoogleFonts.poppins(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.bold,
                fontSize: 18)),
        centerTitle: true,
        actions: [
          IconButton(icon: const Icon(Icons.more_vert, color: Colors.black), onPressed: () {}),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          children: [
            const SizedBox(height: 16),
            // Header Row (ABSOLUTELY CLEAN)
            Row(
              children: [
                Container(
                  width: 50,
                  height: 60,
                  decoration: const BoxDecoration(color: Colors.white),
                  child: Image.asset('assets/ic_lamp_round.png', fit: BoxFit.contain),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Smart Lamp',
                          style: GoogleFonts.poppins(
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                              color: AppColors.textPrimary)),
                      Text('Living Room',
                          style: GoogleFonts.poppins(
                              fontSize: 13,
                              color: Colors.grey.shade500)),
                    ],
                  ),
                ),
                if (_isLoading)
                  const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2))
                else
                  Switch(
                    value: _isOn,
                    activeColor: const Color(0xFF3B5BFE),
                    onChanged: _toggleDevice,
                  ),
              ],
            ),
            const SizedBox(height: 32),

            // Tabs (CLEAN)
            Container(
              height: 48,
              decoration: BoxDecoration(
                color: const Color(0xFFF5F7FA),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: List.generate(_tabs.length, (i) {
                  final sel = _tab == i;
                  return Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _tab = i),
                      child: Container(
                        margin: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: sel ? const Color(0xFF3B5BFE) : Colors.transparent,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        alignment: Alignment.center,
                        child: Text(_tabs[i],
                            style: GoogleFonts.poppins(
                                color: sel ? Colors.white : Colors.grey.shade600,
                                fontWeight: sel ? FontWeight.bold : FontWeight.normal,
                                fontSize: 13)),
                      ),
                    ),
                  );
                }),
              ),
            ),
            const SizedBox(height: 40),

            // Graphic Area (CLEAN)
            Image.asset(
              'assets/ic_control_lamp.png',
              width: 200,
              height: 220,
              fit: BoxFit.contain,
            ),
            const SizedBox(height: 40),

            // Slider (CLEAN)
            Row(
              children: [
                const Icon(Icons.wb_sunny_rounded, color: Color(0xFFFFB800), size: 24),
                Expanded(
                  child: Slider(
                    value: _brightness,
                    activeColor: const Color(0xFF3B5BFE),
                    inactiveColor: const Color(0xFFE5E9F2),
                    onChanged: (v) => setState(() => _brightness = v),
                  ),
                ),
                Text('${(_brightness * 100).round()}%',
                    style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 13)),
              ],
            ),
            const SizedBox(height: 32),

            // Button (CLEAN)
            SizedBox(
              width: double.infinity,
              height: 54,
              child: OutlinedButton(
                onPressed: () {},
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Color(0xFF3B5BFE), width: 1.5),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
                ),
                child: Text('Schedule Automatic ON/OFF',
                    style: GoogleFonts.poppins(fontWeight: FontWeight.bold, color: const Color(0xFF3B5BFE))),
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}
