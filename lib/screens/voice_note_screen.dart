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

  
  Future<void> _loadSimInfo() async {
    final info = await PhoneService.getSimInfo();
    setState(() {
      simInfo = info;
    });
  }

  Future<void> startRecording() async {
    if (await recorder.hasPermission()) {
      final dir = await getTemporaryDirectory();
      audioPath =
          "${dir.path}/report_${DateTime.now().millisecondsSinceEpoch}.m4a";

      await recorder.start(path: audioPath);
      setState(() => isRecording = true);

      
      Future.delayed(const Duration(seconds: 15), () async {
        if (isRecording) await stopRecording();
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Microphone permission required")),
      );
    }
  }

  
  Future<void> stopRecording() async {
    await recorder.stop();
    setState(() => isRecording = false);
  }

 
  Future<void> sendReport() async {
    if (audioPath == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please record audio first")),
      );
      return;
    }

    setState(() => isSending = true);

    final position = await LocationService.getCurrentLocation();

    if (position == null) {
      setState(() => isSending = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please enable location & permissions")),
      );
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
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Report sent successfully")));
      setState(() {
        audioPath = null;
      });
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Failed to send report")));
    }
  }

 
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Submit Emergency Report"),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              
              ElevatedButton.icon(
                onPressed: isRecording ? null : startRecording,
                icon: const Icon(Icons.mic),
                label: const Text("Start Recording"),
              ),

              const SizedBox(height: 10),

             
              ElevatedButton.icon(
                onPressed: isRecording ? stopRecording : null,
                icon: const Icon(Icons.stop),
                label: const Text("Stop Recording"),
              ),

              const SizedBox(height: 20),

              
              if (audioPath != null)
                const Text(
                  "Audio recorded ✔",
                  style: TextStyle(color: Colors.green),
                ),

              const SizedBox(height: 10),

              
              if (audioPath != null) AudioPlayerWidget(url: audioPath!),

              const SizedBox(height: 20),

              isSending
                  ? const CircularProgressIndicator()
                  : ElevatedButton.icon(
                      onPressed: sendReport,
                      icon: const Icon(Icons.send),
                      label: const Text("Send Report"),
                    ),
            ],
          ),
        ),
      ),
    );
  }
}
