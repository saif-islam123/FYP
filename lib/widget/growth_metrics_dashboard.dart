import 'package:flutter/material.dart';
import '../models/crop_growth_model.dart';

class GrowthMetricsDashboard extends StatelessWidget {
  final CropGrowthStage currentStage;
  final Map<String, dynamic>? metrics;

  const GrowthMetricsDashboard({
    super.key,
    required this.currentStage,
    this.metrics,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [Colors.blue[50]!, Colors.blue[100]!]),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.analytics, color: Colors.blue),
              const SizedBox(width: 8),
              const Text(
                "Growth Metrics",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  currentStage.title,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (metrics != null) ...[
            _buildMetricRow(
              "Optimal Temperature",
              metrics!["optimal_temp"] ?? "20-25°C",
              Icons.thermostat,
            ),
            _buildMetricRow(
              "Soil pH",
              metrics!["soil_ph"] ?? "6.0-7.5",
              Icons.science,
            ),
            _buildMetricRow(
              "Water Requirement",
              metrics!["rainfall"] ?? "400-500mm",
              Icons.water_drop,
            ),
            _buildMetricRow(
              "Growing Degree Days",
              metrics!["gdd"] ?? "1200-1500",
              Icons.analytics,
            ),
          ] else ...[
            _buildMetricRow(
              "Days in Stage",
              currentStage.duration,
              Icons.calendar_today,
            ),
            _buildMetricRow("Completion", "0%", Icons.timeline),
          ],
        ],
      ),
    );
  }

  Widget _buildMetricRow(String label, String value, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(icon, size: 20, color: Colors.blue[700]),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: TextStyle(color: Colors.grey[700], fontSize: 13),
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 14,
              color: Colors.blue,
            ),
          ),
        ],
      ),
    );
  }
}
