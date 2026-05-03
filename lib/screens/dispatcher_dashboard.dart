import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../widgets/audio_player_widget.dart';
import '../config.dart';

class DispatcherDashboard extends StatefulWidget {
  const DispatcherDashboard({super.key});

  @override
  State<DispatcherDashboard> createState() => _DispatcherDashboardState();
}

class _DispatcherDashboardState extends State<DispatcherDashboard> {
  // 🔗 Base URL from config.dart
  static final String baseUrl = Config.baseUrl;
  List<Map<String, dynamic>> reports = [];
  bool loading = false;

  @override
  void initState() {
    super.initState();
    fetchReports();
  }

  Future<void> fetchReports() async {
    setState(() => loading = true);
    final data = await ApiService.getReports();

    setState(() {
      reports = data;
      loading = false;
    });
  }

  Future<void> assignResponderDialog(Map<String, dynamic> report) async {
    final responders = await ApiService.getResponders();
    String? selectedResponderId;

    if (!mounted) return;

    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Assign Responder"),
        content: responders.isEmpty
            ? const Text("No responders available")
            : DropdownButtonFormField<String>(
                decoration: const InputDecoration(
                  labelText: "Select Responder",
                  border: OutlineInputBorder(),
                ),
                items: responders.map((r) {
                  return DropdownMenuItem<String>(
                    value: r["_id"]?.toString(),
                    child: Text(
                      "${r["name"] ?? "No Name"} (${r["role"] ?? "responder"})",
                    ),
                  );
                }).toList(),
                onChanged: (val) {
                  selectedResponderId = val;
                },
              ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: responders.isEmpty
                ? null
                : () async {
                    if (selectedResponderId == null ||
                        selectedResponderId!.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text("Please select a responder"),
                        ),
                      );
                      return;
                    }

                    final success = await ApiService.assignResponder(
                      reportId: report["_id"].toString(),
                      responderId: selectedResponderId!,
                    );

                    if (!mounted) return;

                    if (success) {
                      Navigator.pop(context);
                      fetchReports();
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text("Responder assigned successfully"),
                        ),
                      );
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text("Failed to assign responder"),
                        ),
                      );
                    }
                  },
            child: const Text("Assign"),
          ),
        ],
      ),
    );
  }

  Color getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case "pending":
        return Colors.orange;
      case "assigned":
        return Colors.blue;
      case "in_progress":
        return Colors.deepPurple;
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
        return Colors.deepPurple.shade50;
      case "resolved":
        return Colors.green.shade50;
      default:
        return Colors.grey.shade100;
    }
  }

  IconData getStatusIcon(String status) {
    switch (status.toLowerCase()) {
      case "pending":
        return Icons.pending_actions;
      case "assigned":
        return Icons.person_pin_circle;
      case "in_progress":
        return Icons.emergency;
      case "resolved":
        return Icons.check_circle;
      default:
        return Icons.info;
    }
  }

  String getAudioUrl(String audioPath) {
    return "$baseUrl/uploads/$audioPath";
  }

  Widget buildInfoRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Row(
        children: [
          Icon(icon, size: 18, color: Colors.black54),
          const SizedBox(width: 8),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 14))),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Dispatcher Dashboard"),
        centerTitle: true,
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : reports.isEmpty
          ? const Center(child: Text("No reports available"))
          : RefreshIndicator(
              onRefresh: fetchReports,
              child: ListView.builder(
                padding: const EdgeInsets.all(12),
                itemCount: reports.length,
                itemBuilder: (context, index) {
                  final r = reports[index];

                  final status = (r["status"] ?? "pending").toString();
                  final deviceModel = (r["deviceModel"] ?? "Unknown Device")
                      .toString();
                  final latitude = r["latitude"]?.toString() ?? "N/A";
                  final longitude = r["longitude"]?.toString() ?? "N/A";
                  final audioPath = (r["audioPath"] ?? "").toString();

                  final simInfo = r["simInfo"] ?? "Unknown";

                  final createdAtRaw = r["createdAt"] ?? "";
                  String createdAt = createdAtRaw;
                  try {
                    final dt = DateTime.parse(createdAtRaw);
                    createdAt =
                        "${dt.day}/${dt.month}/${dt.year} ${dt.hour}:${dt.minute}";
                  } catch (_) {}

                  final responder = r["responder"];
                  String responderName = "Not assigned";

                  if (responder != null && responder is Map<String, dynamic>) {
                    responderName = responder["name"]?.toString() ?? "Assigned";
                  }

                  return Card(
                    color: getCardColor(status),
                    elevation: 4,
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
                                ).withOpacity(0.15),
                                child: Icon(
                                  getStatusIcon(status),
                                  color: getStatusColor(status),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  deviceModel,
                                  style: const TextStyle(
                                    fontSize: 17,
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

                          const SizedBox(height: 12),

                          buildInfoRow(
                            Icons.location_on,
                            "Location: $latitude, $longitude",
                          ),

                          buildInfoRow(
                            Icons.phone_android,
                            "Device: $deviceModel",
                          ),

                          buildInfoRow(Icons.sim_card, "SIM Info: $simInfo"),

                          buildInfoRow(
                            Icons.access_time,
                            "Created at: $createdAt",
                          ),

                          buildInfoRow(
                            Icons.person,
                            "Responder: $responderName",
                          ),

                          const SizedBox(height: 10),

                          if (audioPath.isNotEmpty)
                            AudioPlayerWidget(url: getAudioUrl(audioPath)),

                          const SizedBox(height: 14),

                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              onPressed: () => assignResponderDialog(r),
                              icon: const Icon(Icons.assignment_ind),
                              label: Text(
                                responderName == "Not assigned"
                                    ? "Assign Responder"
                                    : "Reassign Responder",
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: fetchReports,
        child: const Icon(Icons.refresh),
      ),
    );
  }
}
