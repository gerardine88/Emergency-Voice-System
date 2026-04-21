import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';

import '../services/api_service.dart';
import '../services/location_service.dart';
import '../services/phone_service.dart';
import '../widgets/audio_player_widget.dart';

class CitizenSubmitScreen extends StatefulWidget {
  const CitizenSubmitScreen({super.key});

  @override
  State<CitizenSubmitScreen> createState() => _CitizenSubmitScreenState();
}

class _CitizenSubmitScreenState extends State<CitizenSubmitScreen> {
  final recorder = Record();

  bool isRecording = false;
  bool isSending = false;

  String? audioPath;

  String deviceId = "SP1A.210812.016";
  String deviceModel = "TECNO BF7";
  String simInfo = "Unknown";

  @override
  void initState() {
    super.initState();
    _loadSimInfo();
  }

  // ===============================
  // LOAD SIM INFO
  // ===============================
  Future<void> _loadSimInfo() async {
    final info = await PhoneService.getSimInfo();
    setState(() {
      simInfo = info;
    });
  }

  // ===============================
  // START RECORDING
  // ===============================
  Future<void> startRecording() async {
    if (await recorder.hasPermission()) {
      final dir = await getTemporaryDirectory();
      audioPath =
          "${dir.path}/report_${DateTime.now().millisecondsSinceEpoch}.m4a";

      await recorder.start(path: audioPath);
      setState(() => isRecording = true);

      // auto stop after 15 sec
      Future.delayed(const Duration(seconds: 15), () async {
        if (isRecording) await stopRecording();
      });
    } else {
      _showMessage("Microphone permission required");
    }
  }

  // ===============================
  // STOP RECORDING
  // ===============================
  Future<void> stopRecording() async {
    await recorder.stop();
    setState(() => isRecording = false);
  }

  // ===============================
  // SEND REPORT
  // ===============================
  Future<void> sendReport() async {
    if (audioPath == null) {
      _showMessage("Please record audio first");
      return;
    }

    setState(() => isSending = true);

    final position = await LocationService.getCurrentLocation();

    if (position == null) {
      setState(() => isSending = false);
      _showMessage("Enable location & permissions");
      return;
    }

    final success = await ApiService.sendReport(
      audioPath: audioPath!,
      latitude: position.latitude,
      longitude: position.longitude,
      deviceId: deviceId,
      deviceModel: deviceModel,
      simInfo: simInfo,
      createdAt: DateTime.now().toIso8601String(),
    );

    setState(() => isSending = false);

    if (success) {
      _showMessage("Report sent successfully ✅");
      setState(() {
        audioPath = null;
      });
    } else {
      _showMessage("Failed to send report ❌");
    }
  }

  // ===============================
  // SNACKBAR
  // ===============================
  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.black),
    );
  }

  // ===============================
  // UI DESIGN
  // ===============================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,

      appBar: AppBar(
        backgroundColor: Colors.red,
        title: const Text(
          "Emergency Report",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),

      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // TITLE
            const Text(
              "Record Emergency",
              style: TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 30),

            // MIC BUTTON
            GestureDetector(
              onTap: isRecording ? null : startRecording,
              child: Container(
                width: 130,
                height: 130,
                decoration: BoxDecoration(
                  color: isRecording ? Colors.grey : Colors.red,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.red.withOpacity(0.6),
                      blurRadius: 25,
                      spreadRadius: 3,
                    ),
                  ],
                ),
                child: const Icon(Icons.mic, size: 60, color: Colors.white),
              ),
            ),

            const SizedBox(height: 15),

            Text(
              isRecording ? "Recording..." : "Tap to record",
              style: const TextStyle(color: Colors.white70),
            ),

            const SizedBox(height: 20),

            // STOP BUTTON
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.grey[800],
                minimumSize: const Size(double.infinity, 50),
              ),
              onPressed: isRecording ? stopRecording : null,
              child: const Text("Stop Recording"),
            ),

            const SizedBox(height: 20),

            // AUDIO STATUS
            if (audioPath != null)
              const Text(
                "Audio Recorded ✔",
                style: TextStyle(color: Colors.green),
              ),

            const SizedBox(height: 10),

            // AUDIO PLAYER
            if (audioPath != null)
              Card(
                color: Colors.grey[900],
                child: Padding(
                  padding: const EdgeInsets.all(10),
                  child: AudioPlayerWidget(url: audioPath!),
                ),
              ),

            const SizedBox(height: 30),

            // SEND BUTTON
            isSending
                ? const CircularProgressIndicator(color: Colors.red)
                : ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      minimumSize: const Size(double.infinity, 55),
                    ),
                    onPressed: sendReport,
                    icon: const Icon(Icons.send),
                    label: const Text(
                      "SEND EMERGENCY",
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
          ],
        ),
      ),
    );
  }
}
