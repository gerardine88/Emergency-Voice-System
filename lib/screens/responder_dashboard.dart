import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../widgets/audio_player_widget.dart';
import '../config.dart';

class ResponderDashboard extends StatefulWidget {
  final String userId;

  const ResponderDashboard({super.key, required this.userId});

  @override
  State<ResponderDashboard> createState() => _ResponderDashboardState();
}

class _ResponderDashboardState extends State<ResponderDashboard> {
  // 🔗 Base URL from config.dart
  static final String baseUrl = Config.baseUrl;

  List<Map<String, dynamic>> reports = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadReports();
  }

  Future<void> loadReports() async {
    final data = await ApiService.getResponderReports(userId: widget.userId);

    setState(() {
      reports = data;
      isLoading = false;
    });
  }

  Future<void> startResponding(String reportId) async {
    final success = await ApiService.startResponding(reportId: reportId);

    if (success) {
      loadReports();
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Status → in_progress")));
    }
  }

  Future<void> markResolved(String reportId) async {
    final success = await ApiService.markResolved(reportId: reportId);

    if (success) {
      loadReports();
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Status → resolved")));
    }
  }

  Color getStatusColor(String status) {
    switch (status) {
      case "assigned":
        return Colors.orange;
      case "in_progress":
        return Colors.blue;
      case "resolved":
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  String formatDate(String? date) {
    if (date == null) return "Unknown time";
    try {
      final d = DateTime.parse(date);
      return "${d.day}/${d.month}/${d.year} ${d.hour}:${d.minute}";
    } catch (e) {
      return date;
    }
  }

  @override
  Widget build(BuildContext context) {
    final assignedReports = reports.where((report) {
      final status = report["status"];
      return status == "assigned" ||
          status == "in_progress" ||
          status == "resolved";
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text("Responder Dashboard"),
        centerTitle: true,
        backgroundColor: Colors.red,
      ),

      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : assignedReports.isEmpty
          ? const Center(child: Text("No assigned reports"))
          : RefreshIndicator(
              onRefresh: loadReports,
              child: ListView.builder(
                padding: const EdgeInsets.all(12),
                itemCount: assignedReports.length,
                itemBuilder: (context, index) {
                  final report = assignedReports[index];

                  final reportId = report["_id"]?.toString() ?? "";
                  final status = report["status"] ?? "pending";
                  final deviceModel = report["deviceModel"] ?? "Unknown";
                  final latitude = report["latitude"]?.toString() ?? "N/A";
                  final longitude = report["longitude"]?.toString() ?? "N/A";
                  final audioPath = (report["audioPath"] ?? "").toString();

                  // ✅ NEW DATA
                  final simInfo = report["simInfo"] ?? "Unknown";
                  final createdAt = report["createdAt"]?.toString();

                  return Card(
                    elevation: 5,
                    margin: const EdgeInsets.only(bottom: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // HEADER
                          Row(
                            children: [
                              CircleAvatar(
                                backgroundColor: getStatusColor(
                                  status,
                                ).withOpacity(0.2),
                                child: Icon(
                                  Icons.emergency,
                                  color: getStatusColor(status),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  deviceModel,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              Text(
                                status.toUpperCase(),
                                style: TextStyle(
                                  color: getStatusColor(status),
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 10),

                          // 📍 LOCATION
                          Row(
                            children: [
                              const Icon(Icons.location_on, size: 18),
                              const SizedBox(width: 6),
                              Text("$latitude, $longitude"),
                            ],
                          ),

                          // 📱 DEVICE
                          Row(
                            children: [
                              const Icon(Icons.phone_android, size: 18),
                              const SizedBox(width: 6),
                              Text(deviceModel),
                            ],
                          ),

                          // 💳 SIM INFO
                          Row(
                            children: [
                              const Icon(Icons.sim_card, size: 18),
                              const SizedBox(width: 6),
                              Expanded(child: Text(simInfo)),
                            ],
                          ),

                          // ⏰ CREATED AT
                          Row(
                            children: [
                              const Icon(Icons.access_time, size: 18),
                              const SizedBox(width: 6),
                              Text(formatDate(createdAt)),
                            ],
                          ),

                          const SizedBox(height: 10),

                          // 🎧 AUDIO
                          if (audioPath.isNotEmpty)
                            AudioPlayerWidget(
                              url: "$baseUrl/uploads/$audioPath",
                            ),

                          const SizedBox(height: 10),

                          // ACTION BUTTONS
                          if (status == "assigned")
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.orange,
                              ),
                              onPressed: () => startResponding(reportId),
                              child: const Text("Start Responding"),
                            ),

                          if (status == "in_progress")
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.blue,
                              ),
                              onPressed: () => markResolved(reportId),
                              child: const Text("Mark as Resolved"),
                            ),

                          if (status == "resolved")
                            const Text(
                              "✔ Resolved",
                              style: TextStyle(
                                color: Colors.green,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
    );
  }
}
