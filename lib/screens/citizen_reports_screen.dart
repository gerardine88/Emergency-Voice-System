import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../widgets/audio_player_widget.dart';
import '../config.dart';

class CitizenReportsScreen extends StatefulWidget {
  const CitizenReportsScreen({super.key});

  @override
  State<CitizenReportsScreen> createState() => _CitizenReportsScreenState();
}

class _CitizenReportsScreenState extends State<CitizenReportsScreen> {
  List<Map<String, dynamic>> reports = [];
  bool isLoading = true;
// 🔗 Base URL from config.dart
  static final String baseUrl = Config.baseUrl;

  @override
  void initState() {
    super.initState();
    loadReports();
  }

  Future<void> loadReports() async {
    final data = await ApiService.getReports();
    setState(() {
      reports = data;
      isLoading = false;
    });
  }

  Color getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case "pending":
        return Colors.orange;
      case "assigned":
        return Colors.blue;
      case "in_progress":
        return Colors.purple;
      case "resolved":
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  Color getCardColor(String status) {
    switch (status.toLowerCase()) {
      case "pending":
        return Colors.orange.shade50;
      case "assigned":
        return Colors.blue.shade50;
      case "in_progress":
        return Colors.purple.shade50;
      case "resolved":
        return Colors.green.shade50;
      default:
        return Colors.grey.shade100;
    }
  }

  IconData getStatusIcon(String status) {
    switch (status.toLowerCase()) {
      case "pending":
        return Icons.access_time;
      case "assigned":
        return Icons.assignment_ind;
      case "in_progress":
        return Icons.directions_run;
      case "resolved":
        return Icons.check_circle;
      default:
        return Icons.report;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Citizen Reports"), centerTitle: true),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : reports.isEmpty
          ? const Center(
              child: Text("No reports found", style: TextStyle(fontSize: 16)),
            )
          : RefreshIndicator(
              onRefresh: loadReports,
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(vertical: 8),
                itemCount: reports.length,
                itemBuilder: (context, index) {
                  final report = reports[index];

                  final status = (report["status"] ?? "pending").toString();
                  final deviceModel =
                      report["deviceModel"]?.toString() ?? "Unknown";
                  final latitude = report["latitude"]?.toString() ?? "N/A";
                  final longitude = report["longitude"]?.toString() ?? "N/A";
                  final audioPath = (report["audioPath"] ?? "").toString();
                  final simInfo = (report["simInfo"] ?? "Unknown").toString();
                  final createdAt = report["createdAt"] != null
                      ? DateTime.parse(report["createdAt"]).toLocal()
                      : DateTime.now();

                  return Card(
                    color: getCardColor(status),
                    elevation: 4,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    margin: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              CircleAvatar(
                                backgroundColor: getStatusColor(status),
                                child: Icon(
                                  getStatusIcon(status),
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  "Device: $deviceModel",
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: getStatusColor(
                                    status,
                                  ).withOpacity(0.15),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: getStatusColor(status),
                                    width: 1.2,
                                  ),
                                ),
                                child: Text(
                                  status.toUpperCase(),
                                  style: TextStyle(
                                    color: getStatusColor(status),
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 12),

                          Row(
                            children: [
                              const Icon(
                                Icons.location_on,
                                size: 18,
                                color: Colors.black54,
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text("Location: $latitude, $longitude"),
                              ),
                            ],
                          ),

                          const SizedBox(height: 6),

                          Row(
                            children: [
                              const Icon(
                                Icons.sim_card,
                                size: 18,
                                color: Colors.black54,
                              ),
                              const SizedBox(width: 6),
                              Expanded(child: Text("SIM Info: $simInfo")),
                            ],
                          ),

                          const SizedBox(height: 6),

                          Row(
                            children: [
                              const Icon(
                                Icons.access_time,
                                size: 18,
                                color: Colors.black54,
                              ),
                              const SizedBox(width: 6),
                              Expanded(child: Text("Created: $createdAt")),
                            ],
                          ),

                          const SizedBox(height: 10),

                          if (audioPath.isNotEmpty)
                            AudioPlayerWidget(
                              url: "$baseUrl/uploads/$audioPath",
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
