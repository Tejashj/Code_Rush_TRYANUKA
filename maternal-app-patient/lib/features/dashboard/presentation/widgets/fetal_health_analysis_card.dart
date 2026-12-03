import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:chiguru_app_interface/core/services/local_auth_service.dart';


class FetalHealthAnalysisCard extends StatefulWidget {
  const FetalHealthAnalysisCard({super.key});

  @override
  State<FetalHealthAnalysisCard> createState() =>
      _FetalHealthAnalysisCardState();
}

class _FetalHealthAnalysisCardState extends State<FetalHealthAnalysisCard> {
  Map<String, dynamic>? data;
  bool isLoading = true;
  String? errorMessage;

  late final String baseUrl;

  @override
  void initState() {
    super.initState();
    baseUrl = dotenv.env['ANALYSIS_API_URL'] ?? '';
    fetchData();
  }

  Future<void> fetchData() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final userId = LocalAuthService.effectivePatientId;
      if (baseUrl.isEmpty || userId == null) {
        setState(() {
          data = {
            'history': const <num>[],
            'status': 'Offline',
            'trend': 'Local mode',
            'reason': 'Analysis API is not configured or no active mother selected.',
          };
          isLoading = false;
        });
        return;
      }

      final response = await http.get(
        Uri.parse("$baseUrl/analyze/$userId"),
      );

      print("API RESPONSE: ${response.body}");

      if (response.statusCode == 200) {
        setState(() {
          data = jsonDecode(response.body);
          isLoading = false;
        });
      } else {
        throw Exception("Failed: ${response.statusCode}");
      }
    } catch (e) {
      setState(() {
        errorMessage = e.toString();
        isLoading = false;
      });
    }
  }

  // 🔥 Convert history to graph points
  List<FlSpot> getSpots(List history) {
    return List.generate(
      history.length,
      (i) => FlSpot(i.toDouble(), (history[i] ?? 0).toDouble()),
    );
  }

  // 🔥 Graph widget (safe)
  Widget buildGraph(List history) {
    if (history.isEmpty) {
      return const Center(child: Text("No graph data"));
    }

    return SizedBox(
      height: 220,
      child: LineChart(
        LineChartData(
          gridData: FlGridData(show: true),
          borderData: FlBorderData(show: true),
          titlesData: FlTitlesData(show: true),
          lineBarsData: [
            LineChartBarData(
              spots: getSpots(history),
              isCurved: true,
              dotData: FlDotData(show: true),
              barWidth: 3,
            ),
          ],
        ),
      ),
    );
  }

  Color getStatusColor(String status) {
    if (status.toLowerCase() == "risk") return Colors.red;
    if (status.toLowerCase() == "monitor") return Colors.orange;
    return Colors.green;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // 🔥 SAFE DATA EXTRACTION
    final history = (data?["history"] ?? []) as List;
    final status = (data?["status"] ?? "Unknown").toString();
    final trend = (data?["trend"] ?? "N/A").toString();
    final reason = (data?["reason"] ?? "No analysis available").toString();

    final baseline = data?["baseline"];
    final range = data?["range"];

    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: isLoading
            ? const Center(child: CircularProgressIndicator())
            : errorMessage != null
            ? Text(errorMessage!, style: const TextStyle(color: Colors.red))
            : data == null
            ? const Text("No Data Found")
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 🔷 HEADER
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "Fetal Health Monitoring",
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      IconButton(
                        onPressed: fetchData,
                        icon: const Icon(Icons.refresh),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  // 📊 GRAPH
                  Text(
                    "Heart Rate History",
                    style: theme.textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),
                  buildGraph(history),

                  const SizedBox(height: 25),

                  // 🧠 ANALYSIS BOX
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: getStatusColor(status).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: getStatusColor(status).withOpacity(0.4),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Status: $status",
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: getStatusColor(status),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          "Trend: $trend",
                          style: const TextStyle(fontSize: 16),
                        ),
                        const SizedBox(height: 10),
                        Text(reason, style: const TextStyle(fontSize: 14)),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // 📊 EXTRA INFO (SAFE)
                  if (baseline != null)
                    Text(
                      "Baseline: ${baseline.toStringAsFixed(2)}",
                      style: const TextStyle(fontSize: 14),
                    ),

                  if (range != null && range is List && range.length == 2)
                    Text(
                      "Range: ${range[0].toStringAsFixed(1)} - ${range[1].toStringAsFixed(1)}",
                      style: const TextStyle(fontSize: 14),
                    ),
                ],
              ),
      ),
    );
  }
}
