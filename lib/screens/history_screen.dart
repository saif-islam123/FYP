// lib/screens/analysis_history_screen.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:smartcrop_care/screens/detectdisease_screen.dart';

class AnalysisHistoryScreen extends StatelessWidget {
  const AnalysisHistoryScreen({super.key});

  Future<void> _deleteAnalysis(BuildContext context, String docId) async {
    showDialog(
      context: context,
      builder:
          (_) => AlertDialog(
            title: Text("delete_analysis".tr()),
            content: Text("delete_analysis_confirm".tr()),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text("cancel".tr()),
              ),
              TextButton(
                onPressed: () async {
                  Navigator.pop(context);

                  await FirebaseFirestore.instance
                      .collection("crop_analysis")
                      .doc(docId)
                      .delete();

                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text("analysis_deleted".tr()),
                      backgroundColor: Colors.green,
                    ),
                  );
                },
                style: TextButton.styleFrom(foregroundColor: Colors.red),
                child: Text("delete".tr()),
              ),
            ],
          ),
    );
  }

  Future<void> _deleteAllAnalyses(BuildContext context) async {
    showDialog(
      context: context,
      builder:
          (_) => AlertDialog(
            title: Text("delete_all_history".tr()),
            content: Text("delete_all_confirm".tr()),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text("cancel".tr()),
              ),
              TextButton(
                onPressed: () async {
                  Navigator.pop(context);

                  final batch = FirebaseFirestore.instance.batch();

                  final snapshot =
                      await FirebaseFirestore.instance
                          .collection("crop_analysis")
                          .get();

                  for (var doc in snapshot.docs) {
                    batch.delete(doc.reference);
                  }

                  await batch.commit();

                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text("all_deleted".tr()),
                      backgroundColor: Colors.green,
                    ),
                  );
                },
                style: TextButton.styleFrom(foregroundColor: Colors.red),
                child: Text("delete_all".tr()),
              ),
            ],
          ),
    );
  }

  void _showDetailDialog(BuildContext context, Map<String, dynamic> data) {
    final bool isHealthy =
        data["diseaseName"]?.toLowerCase().contains("healthy") ?? false;

    showDialog(
      context: context,
      builder:
          (_) => AlertDialog(
            title: Row(
              children: [
                Icon(
                  isHealthy
                      ? Icons.health_and_safety
                      : Icons.warning_amber_rounded,
                  color: isHealthy ? Colors.green : Colors.orange,
                  size: 28,
                ),

                const SizedBox(width: 10),

                Expanded(
                  child: Text(
                    isHealthy
                        ? "plant_health_report".tr()
                        : "disease_analysis_report".tr(),
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),

            content: SizedBox(
              width: double.maxFinite,

              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (data["imageUrl"] != null &&
                        data["imageUrl"].toString().isNotEmpty)
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.network(
                          data["imageUrl"],
                          height: 200,
                          width: double.infinity,
                          fit: BoxFit.cover,
                        ),
                      ),

                    const SizedBox(height: 16),

                    buildInfoBox(
                      color: Colors.red.shade50,
                      borderColor: Colors.red.shade200,
                      title: "🦠 ${"disease_diagnosis".tr()}",
                      value: data["diseaseName"] ?? "unknown".tr(),
                    ),

                    const SizedBox(height: 12),

                    buildInfoBox(
                      color: Colors.blue.shade50,
                      borderColor: Colors.blue.shade200,
                      title: "💊 ${"treatment_plan".tr()}",
                      value: data["treatment"] ?? "no_treatment".tr(),
                    ),

                    const SizedBox(height: 12),

                    buildInfoBox(
                      color: Colors.green.shade50,
                      borderColor: Colors.green.shade200,
                      title: "🌱 ${"fertilizer_recommendation".tr()}",
                      value: data["fertilizer"] ?? "no_fertilizer".tr(),
                    ),

                    const SizedBox(height: 12),

                    Container(
                      padding: const EdgeInsets.all(10),

                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(10),
                      ),

                      child: Column(
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.calendar_today,
                                size: 14,
                                color: Colors.grey.shade600,
                              ),

                              const SizedBox(width: 8),

                              Expanded(
                                child: Text(
                                  "${"analyzed_on".tr()}: ${data["dateString"] ?? "unknown_date".tr()}",
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey.shade700,
                                  ),
                                ),
                              ),
                            ],
                          ),

                          if (data["timeString"] != null)
                            Padding(
                              padding: const EdgeInsets.only(top: 6),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.access_time,
                                    size: 14,
                                    color: Colors.grey.shade600,
                                  ),

                                  const SizedBox(width: 8),

                                  Text(
                                    "${"time".tr()}: ${data["timeString"]}",
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey.shade700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text("close".tr()),
              ),
            ],
          ),
    );
  }

  Widget buildInfoBox({
    required Color color,
    required Color borderColor,
    required String title,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),

      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor),
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),

          const SizedBox(height: 8),

          Text(value, style: const TextStyle(fontSize: 14, height: 1.4)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,

      appBar: AppBar(
        backgroundColor: Colors.green,

        automaticallyImplyLeading: false,

        centerTitle: true,

        title: Text(
          "analysis_history".tr(),
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),

        actions: [
          IconButton(
            onPressed: () => _deleteAllAnalyses(context),
            icon: const Icon(Icons.delete_outline, color: Colors.white),
          ),
        ],
      ),

      body: StreamBuilder<QuerySnapshot>(
        stream:
            FirebaseFirestore.instance
                .collection("crop_analysis")
                .orderBy("timestamp", descending: true)
                .snapshots(),

        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text("${"error".tr()}: ${snapshot.error}"));
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const CircularProgressIndicator(),

                  const SizedBox(height: 12),

                  Text("loading_history".tr()),
                ],
              ),
            );
          }

          final docs = snapshot.data?.docs ?? [];

          if (docs.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),

                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.history, size: 80, color: Colors.grey.shade400),

                    const SizedBox(height: 20),

                    Text(
                      "no_analysis_history".tr(),
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey.shade800,
                      ),
                    ),

                    const SizedBox(height: 10),

                    Text(
                      "analysis_will_appear".tr(),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 15,
                      ),
                    ),

                    const SizedBox(height: 30),

                    SizedBox(
                      width: double.infinity,

                      child: ElevatedButton.icon(
                        onPressed: () {
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const CropCareScreen(),
                            ),
                          );
                        },

                        icon: const Icon(Icons.camera_alt),

                        label: Text("analyze_new_plant".tr()),

                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),

            itemCount: docs.length,

            itemBuilder: (context, index) {
              final data = docs[index].data() as Map<String, dynamic>;

              final docId = docs[index].id;

              final bool isHealthy =
                  data["diseaseName"]?.toLowerCase().contains("healthy") ??
                  false;

              return Container(
                margin: const EdgeInsets.only(bottom: 16),

                decoration: BoxDecoration(
                  color: Colors.white,

                  borderRadius: BorderRadius.circular(16),

                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.08),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),

                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (data["imageUrl"] != null &&
                        data["imageUrl"].toString().isNotEmpty)
                      Stack(
                        children: [
                          ClipRRect(
                            borderRadius: const BorderRadius.only(
                              topLeft: Radius.circular(16),
                              topRight: Radius.circular(16),
                            ),

                            child: Image.network(
                              data["imageUrl"],
                              height: 200,
                              width: double.infinity,
                              fit: BoxFit.cover,
                            ),
                          ),

                          Positioned(
                            top: 10,
                            left: 10,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),

                              decoration: BoxDecoration(
                                color: isHealthy ? Colors.green : Colors.red,

                                borderRadius: BorderRadius.circular(20),
                              ),

                              child: Text(
                                isHealthy ? "healthy".tr() : "disease".tr(),

                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ),

                          Positioned(
                            bottom: 10,
                            right: 10,
                            child: GestureDetector(
                              onTap: () => _deleteAnalysis(context, docId),

                              child: Container(
                                padding: const EdgeInsets.all(8),

                                decoration: BoxDecoration(
                                  color: Colors.black54,

                                  borderRadius: BorderRadius.circular(20),
                                ),

                                child: const Icon(
                                  Icons.delete,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),

                    Padding(
                      padding: const EdgeInsets.all(16),

                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            data["diseaseName"] ?? "unknown".tr(),

                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          const SizedBox(height: 12),

                          if (data["treatment"] != null)
                            Text(
                              "${"treatment".tr()}: ${data["treatment"]}",
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),

                          const SizedBox(height: 10),

                          if (data["fertilizer"] != null)
                            Text(
                              "${"fertilizer".tr()}: ${data["fertilizer"]}",
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),

                          const SizedBox(height: 18),

                          SizedBox(
                            width: double.infinity,

                            child: OutlinedButton.icon(
                              onPressed: () => _showDetailDialog(context, data),

                              icon: const Icon(Icons.visibility),

                              label: Text("view_full_details".tr()),

                              style: OutlinedButton.styleFrom(
                                foregroundColor: Colors.green,
                                side: const BorderSide(color: Colors.green),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
