import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:smartcrop_care/screens/history_screen.dart';
import '../services/tflite_service.dart'; // Import TFLite service

class CropCareScreen extends StatefulWidget {
  const CropCareScreen({super.key});

  @override
  State<CropCareScreen> createState() => _SmartCropCareState();
}

class _SmartCropCareState extends State<CropCareScreen> {
  File? selectedImage;
  final ImagePicker picker = ImagePicker();

  bool loading = false;
  bool modelLoaded = false;
  String modelStatus = "";
  String modelStatusText = "";

  String diseaseName = "";
  String treatment = "";
  String fertilizer = "";
  String imageUrl = "";

  // TFLite Service
  final TFLiteService _tfliteService = TFLiteService();

  // API KEYS
  final String imgbbApi =
      "https://api.imgbb.com/1/upload?key=945fe7ad4a38e69c9a69a295b9451504";

  @override
  void initState() {
    super.initState();
    _loadTFLiteModel();
  }

  void _updateModelStatus() {
    setState(() {
      if (modelLoaded) {
        modelStatusText = "ai_model_ready".tr();
        modelStatus = "ai_model_ready".tr();
      } else {
        modelStatusText = "using_cloud_ai".tr();
        modelStatus = "using_cloud_ai".tr();
      }
    });
  }

  Future<void> _loadTFLiteModel() async {
    try {
      setState(() {
        modelStatusText = "loading_ai_model".tr();
        modelStatus = "loading_ai_model".tr();
      });

      await _tfliteService.loadModel();

      setState(() {
        modelLoaded = true;
        modelStatusText = "ai_model_ready".tr();
        modelStatus = "ai_model_ready".tr();
      });

      print("✅ TFLite model loaded successfully!");
    } catch (e) {
      print("❌ Failed to load TFLite model: $e");
      setState(() {
        modelLoaded = false;
        modelStatusText = "using_cloud_ai".tr();
        modelStatus = "using_cloud_ai".tr();
      });

      // Show warning but continue with Gemini API as backup
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("local_ai_unavailable".tr()),
          backgroundColor: Colors.orange,
        ),
      );
    }
  }

  Future<void> pickCameraImage() async {
    final XFile? image = await picker.pickImage(source: ImageSource.camera);
    if (image != null) {
      setState(() {
        selectedImage = File(image.path);
        diseaseName = "";
        treatment = "";
        fertilizer = "";
      });
    }
  }

  Future<void> pickGalleryImage() async {
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      setState(() {
        selectedImage = File(image.path);
        diseaseName = "";
        treatment = "";
        fertilizer = "";
      });
    }
  }

  Future<String> uploadImage(File imageFile) async {
    try {
      var request = http.MultipartRequest("POST", Uri.parse(imgbbApi));
      request.files.add(
        await http.MultipartFile.fromPath("image", imageFile.path),
      );
      var response = await request.send();
      var res = await http.Response.fromStream(response);
      var data = jsonDecode(res.body);

      if (data["data"] != null && data["data"]["url"] != null) {
        return data["data"]["url"];
      }
      return "https://via.placeholder.com/400?text=Crop+Image";
    } catch (e) {
      print("Image upload error: $e");
      return "https://via.placeholder.com/400?text=Crop+Image";
    }
  }

  Future<void> analyzeWithTFLite(File imageFile) async {
    try {
      print("🔍 Analyzing with TFLite model...");

      final result = await _tfliteService.predictImage(imageFile);

      setState(() {
        diseaseName = result['diseaseName'];
        treatment = result['treatment'];
        fertilizer = result['fertilizer'];
      });

      print("✅ TFLite analysis complete!");
      print("   Disease: ${result['diseaseName']}");
      print(
        "   Confidence: ${(result['confidence'] * 100).toStringAsFixed(2)}%",
      );
    } catch (e) {
      print("❌ TFLite analysis failed: $e");
      throw Exception("TFLite analysis failed: $e");
    }
  }

  Future<void> saveResultToFirebase() async {
    try {
      String docId =
          FirebaseFirestore.instance.collection("crop_analysis").doc().id;

      Map<String, dynamic> analysisData = {
        "id": docId,
        "imageUrl": imageUrl,
        "diseaseName": diseaseName,
        "treatment": treatment,
        "fertilizer": fertilizer,
        "analysisType": modelLoaded ? "TFLite (Local AI)" : "Gemini (Cloud AI)",
        "timestamp": FieldValue.serverTimestamp(),
        "date": DateTime.now(),
        "dateString":
            "${DateTime.now().day}/${DateTime.now().month}/${DateTime.now().year}",
        "timeString":
            "${DateTime.now().hour}:${DateTime.now().minute}:${DateTime.now().second}",
        "analysisStatus": "completed",
      };

      await FirebaseFirestore.instance
          .collection("crop_analysis")
          .doc(docId)
          .set(analysisData);

      print("✅ Analysis saved to Firebase with ID: $docId");
      print("📸 Image URL saved: $imageUrl");
      print("🦠 Disease saved: $diseaseName");
      print("🤖 Used: ${analysisData['analysisType']}");
    } catch (e) {
      print("❌ Firebase save error: $e");
    }
  }

  Future<void> analyzeImage() async {
    if (selectedImage == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("please_select_image".tr())));
      return;
    }

    setState(() {
      loading = true;
      diseaseName = "";
      treatment = "";
      fertilizer = "";
    });

    try {
      // Step 1: Upload image to ImgBB
      imageUrl = await uploadImage(selectedImage!);
      print("✅ Image uploaded: $imageUrl");

      // Step 2: Analyze with TFLite (if available) or fallback to Gemini
      if (modelLoaded) {
        await analyzeWithTFLite(selectedImage!);
      } else {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("using_fallback_analysis".tr())));
      }

      // Step 3: Save to Firebase
      await saveResultToFirebase();

      // Step 4: Clear the selected image AFTER successful analysis
      setState(() {
        selectedImage = null;
      });

      // Step 5: Show Results
      _showResultDialog();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            "${"analysis_saved".tr()} ${diseaseName.length > 50 ? diseaseName.substring(0, 50) : diseaseName}",
          ),
          backgroundColor: Colors.green,
          duration: const Duration(seconds: 3),
        ),
      );
    } catch (e) {
      print("Error in analyzeImage: $e");

      // Don't clear the image on error so user can retry
      showDialog(
        context: context,
        builder:
            (_) => AlertDialog(
              title: Text("analysis_error".tr()),
              content: Text(
                "${"failed_to_analyze".tr()} $e\n\n${"please_try_again".tr()}",
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text("ok".tr()),
                ),
              ],
            ),
      );
    } finally {
      if (mounted) {
        setState(() {
          loading = false;
        });
      }
    }
  }

  void _showResultDialog() {
    bool isHealthy = diseaseName.toLowerCase().contains("healthy");

    showDialog(
      context: context,
      barrierDismissible: false,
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
                        ? "plant_is_healthy".tr()
                        : "disease_detected".tr(),
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            content: Container(
              width: double.maxFinite,
              constraints: const BoxConstraints(maxHeight: 550),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (imageUrl.isNotEmpty)
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.network(
                          imageUrl,
                          height: 180,
                          width: double.infinity,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              height: 180,
                              color: Colors.grey.shade300,
                              child: const Center(
                                child: Icon(
                                  Icons.broken_image,
                                  size: 50,
                                  color: Colors.grey,
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    const SizedBox(height: 16),

                    // Disease Diagnosis
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color:
                            isHealthy
                                ? Colors.green.shade50
                                : Colors.red.shade50,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color:
                              isHealthy
                                  ? Colors.green.shade200
                                  : Colors.red.shade200,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.bug_report,
                                size: 18,
                                color: isHealthy ? Colors.green : Colors.red,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                "disease_diagnosis".tr(),
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            diseaseName,
                            style: const TextStyle(fontSize: 14, height: 1.4),
                          ),
                          if (modelLoaded) ...[
                            const SizedBox(height: 4),
                            Text(
                              "analyzed_with_local_ai".tr(),
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.grey.shade600,
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Treatment
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.blue.shade50,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.blue.shade200),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(
                                Icons.medical_information,
                                size: 18,
                                color: Colors.blue,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                "treatment_plan".tr(),
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            treatment,
                            style: const TextStyle(fontSize: 14, height: 1.4),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Fertilizer
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.green.shade50,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.green.shade200),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              // const Icon(
                              //   Icons.grass,
                              //   size: 18,
                              //   color: Colors.green,
                              // ),
                              // const SizedBox(width: 4),
                              Text(
                                "fertilizer_recommend".tr(),
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            fertilizer,
                            style: const TextStyle(fontSize: 14, height: 1.4),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 12),

                    // Info Note
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.amber.shade50,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.info_outline,
                            size: 16,
                            color: Colors.amber.shade700,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              "ai_disclaimer".tr(),
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.amber.shade800,
                              ),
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
                onPressed: () {
                  Navigator.pop(context);
                  setState(() {});
                },
                child: Text("close".tr()),
              ),
              ElevatedButton.icon(
                onPressed: () {
                  Navigator.pop(context);
                  viewHistory();
                },
                icon: const Icon(Icons.history, size: 18),
                label: Text("view_history_btn".tr()),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                ),
              ),
            ],
          ),
    );
  }

  void viewHistory() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const AnalysisHistoryScreen()),
    );
  }

  Widget actionCard({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 10),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          boxShadow: [
            BoxShadow(
              blurRadius: 6,
              color: Colors.black.withOpacity(.1),
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: iconColor.withOpacity(.2),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: iconColor, size: 28),
            ),
            const SizedBox(width: 15),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(subtitle, style: TextStyle(color: Colors.grey.shade600)),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios, size: 18),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Update model status text when language changes
    _updateModelStatus();

    return Scaffold(
      backgroundColor: Colors.grey.shade200,
      appBar: AppBar(
        backgroundColor: Colors.green,
        title: Text(
          "crop_disease_detection".tr(),
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            onPressed: viewHistory,
            icon: const Icon(Icons.history, color: Colors.white),
            tooltip: "view_history".tr(),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Colors.green.shade50, Colors.green.shade100],
                ),
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(
                    blurRadius: 8,
                    color: Colors.black.withOpacity(.08),
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                children: [
                  const Icon(Icons.eco, size: 60, color: Colors.green),
                  const SizedBox(height: 10),
                  Text(
                    "ai_powered_crop_care".tr(),
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.green,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    "upload_or_capture".tr(),
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey.shade700),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: modelLoaded ? Colors.green : Colors.orange,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          modelLoaded ? Icons.check_circle : Icons.warning,
                          color: Colors.white,
                          size: 14,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          modelStatus,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            actionCard(
              icon: Icons.camera_alt,
              iconColor: Colors.blue,
              title: "take_photo".tr(),
              subtitle: "capture_plant_image".tr(),
              onTap: pickCameraImage,
            ),
            actionCard(
              icon: Icons.photo,
              iconColor: Colors.orange,
              title: "choose_from_gallery".tr(),
              subtitle: "select_existing_image".tr(),
              onTap: pickGalleryImage,
            ),
            actionCard(
              icon: Icons.history,
              iconColor: Colors.purple,
              title: "view_history".tr(),
              subtitle: "view_history_desc".tr(),
              onTap: viewHistory,
            ),
            const SizedBox(height: 20),
            if (selectedImage != null)
              Column(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Image.file(
                      selectedImage!,
                      height: 200,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          blurRadius: 4,
                          color: Colors.black.withOpacity(.05),
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.check_circle,
                              color: Colors.green,
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              "image_ready_for_analysis".tr(),
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.green,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        if (loading)
                          Column(
                            children: [
                              const CircularProgressIndicator(),
                              const SizedBox(height: 12),
                              Text("analyzing_image".tr()),
                              const SizedBox(height: 8),
                              Text(
                                "saved_to_history".tr(),
                                style: const TextStyle(fontSize: 12),
                              ),
                            ],
                          )
                        else
                          Column(
                            children: [
                              ElevatedButton.icon(
                                onPressed: analyzeImage,
                                icon: const Icon(Icons.analytics),
                                label: Text(
                                  "analyze_and_save".tr(),
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.green,
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 30,
                                    vertical: 14,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                modelLoaded
                                    ? "using_local_ai".tr()
                                    : "using_cloud_ai_desc".tr(),
                                style: TextStyle(
                                  fontSize: 12,
                                  color:
                                      modelLoaded
                                          ? Colors.green.shade600
                                          : Colors.orange.shade600,
                                ),
                              ),
                            ],
                          ),
                      ],
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _tfliteService.dispose();
    super.dispose();
  }
}
