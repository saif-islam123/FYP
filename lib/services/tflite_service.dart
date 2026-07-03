import 'package:tflite_flutter/tflite_flutter.dart';
import 'package:image/image.dart' as img;
import 'dart:io';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';

class TFLiteService {
  Interpreter? _interpreter;
  bool isLoaded = false;
  double lastConfidence = 0.0;
  String lastClassName = "";
  String? _modelPath;

  // Class names matching your model (15 classes)
  final List<String> classNames = [
    "Pepper__bell___Bacterial_spot",
    "Pepper__bell___healthy",
    "Potato___Early_blight",
    "Potato___Late_blight",
    "Potato___healthy",
    "Tomato_Bacterial_spot",
    "Tomato_Early_blight",
    "Tomato_Late_blight",
    "Tomato_Leaf_Mold",
    "Tomato_Septoria_leaf_spot",
    "Tomato_Spider_mites_Two_spotted_spider_mite",
    "Tomato__Target_Spot",
    "Tomato__Tomato_YellowLeaf__Curl_Virus",
    "Tomato__Tomato_mosaic_virus",
    "Tomato_healthy",
  ];

  // Model input parameters
  static const int inputSize = 128;
  static const int inputChannels = 3;

  Future<void> loadModel() async {
    try {
      print("🔄 Loading TFLite model...");

      // Load from assets directly
      _interpreter = await Interpreter.fromAsset(
        'assets/smart_crop_care_model.tflite',
      );
      isLoaded = true;
      print("✅ TFLite Model loaded successfully from assets!");

      if (_interpreter != null) {
        _logModelInfo();
      }
    } catch (e) {
      print("❌ Error loading TFLite model: $e");
      isLoaded = false;
      throw Exception("Failed to load TFLite model: $e");
    }
  }

  void _logModelInfo() {
    if (_interpreter != null) {
      try {
        final inputShape = _interpreter!.getInputTensor(0).shape;
        final outputShape = _interpreter!.getOutputTensor(0).shape;
        print("📊 Input shape: $inputShape");
        print("📊 Output shape: $outputShape");
      } catch (e) {
        print("⚠️ Could not get tensor info: $e");
      }
    }
  }

  Future<img.Image> _preprocessImage(File imageFile) async {
    final bytes = await imageFile.readAsBytes();
    img.Image? original = img.decodeImage(bytes);

    if (original == null) {
      throw Exception("Failed to decode image. Unsupported format.");
    }

    // Resize to model input size
    img.Image resized = img.copyResize(
      original,
      width: inputSize,
      height: inputSize,
      interpolation: img.Interpolation.average,
    );

    return resized;
  }

  // FIXED: Proper tensor preparation without Tensor.fromList
  List<List<List<List<double>>>> _prepareInputTensor(img.Image image) {
    // Create the input tensor: [1, height, width, channels]
    var input = List.generate(
      1,
      (_) => List.generate(
        inputSize,
        (_) => List.generate(inputSize, (_) => List.filled(inputChannels, 0.0)),
      ),
    );

    // Fill the tensor with normalized pixel values
    for (int y = 0; y < inputSize; y++) {
      for (int x = 0; x < inputSize; x++) {
        final pixel = image.getPixel(x, y);

        // Normalize to [0, 1]
        input[0][y][x][0] = pixel.r / 255.0; // R
        input[0][y][x][1] = pixel.g / 255.0; // G
        input[0][y][x][2] = pixel.b / 255.0; // B
      }
    }

    return input;
  }

  Future<Map<String, dynamic>> predictImage(File imageFile) async {
    if (!isLoaded || _interpreter == null) {
      throw Exception(
        "TFLite model not loaded. Please call loadModel() first.",
      );
    }

    print("🔄 Running TFLite prediction on: ${imageFile.path}");
    final stopwatch = Stopwatch()..start();

    try {
      // Validate file exists
      if (!await imageFile.exists()) {
        throw Exception("Image file does not exist");
      }

      // Preprocess image
      final preprocessedImage = await _preprocessImage(imageFile);

      // Prepare input tensor
      final input = _prepareInputTensor(preprocessedImage);

      // Prepare output tensor - FIXED: Simple List creation
      var output = List.generate(1, (_) => List.filled(classNames.length, 0.0));

      // Run inference
      _interpreter!.run(input, output);

      stopwatch.stop();
      print("⏱️ Inference completed in ${stopwatch.elapsedMilliseconds}ms");

      // Process predictions
      return _processPredictions(output[0]);
    } catch (e) {
      print("❌ Prediction error: $e");
      throw Exception("Failed to process image: $e");
    }
  }

  // Alternative: Using runForMultipleInputs for batch processing
  Future<List<Map<String, dynamic>>> predictMultipleImages(
    List<File> imageFiles,
  ) async {
    if (!isLoaded || _interpreter == null) {
      throw Exception("TFLite model not loaded");
    }

    List<Map<String, dynamic>> results = [];

    for (var imageFile in imageFiles) {
      try {
        final result = await predictImage(imageFile);
        results.add(result);
      } catch (e) {
        print("Error predicting image ${imageFile.path}: $e");
        results.add({'error': true, 'message': e.toString()});
      }
    }

    return results;
  }

  Map<String, dynamic> _processPredictions(List<double> predictions) {
    // Get top 5 predictions
    List<Map<String, dynamic>> allPredictions = [];

    for (int i = 0; i < predictions.length; i++) {
      allPredictions.add({
        'index': i,
        'className': classNames[i],
        'confidence': predictions[i],
        'displayName': _getDisplayName(classNames[i]),
      });
    }

    // Sort by confidence (descending)
    allPredictions.sort((a, b) => b['confidence'].compareTo(a['confidence']));

    double bestConfidence = allPredictions[0]['confidence'];
    int bestIndex = allPredictions[0]['index'];
    String className = classNames[bestIndex];

    lastConfidence = bestConfidence;
    lastClassName = className;

    print("📊 Top Predictions:");
    for (int i = 0; i < 3 && i < allPredictions.length; i++) {
      print(
        "   ${i + 1}. ${allPredictions[i]['displayName']}: ${(allPredictions[i]['confidence'] * 100).toStringAsFixed(2)}%",
      );
    }

    String diseaseName = _getDiseaseName(className);
    bool isHealthy = className.contains('healthy');
    Map<String, String> recommendations = _getRecommendations(className);

    // Calculate confidence level
    String confidenceLevel = _getConfidenceLevel(bestConfidence);
    String confidenceNote = _getConfidenceNote(bestConfidence);

    return {
      'diseaseName': diseaseName,
      'className': className,
      'confidence': bestConfidence,
      'confidenceLevel': confidenceLevel,
      'confidenceNote': confidenceNote,
      'isHealthy': isHealthy,
      'treatment': confidenceNote + recommendations['treatment']!,
      'fertilizer': recommendations['fertilizer']!,
      'advice': recommendations['advice']!,
      'precautions': _getPrecautions(className, recommendations),
      'topPredictions': allPredictions.take(5).toList(),
      'processingTimeMs': DateTime.now().millisecondsSinceEpoch,
    };
  }

  String _getDisplayName(String className) {
    if (className.contains('Pepper')) return 'Bell Pepper';
    if (className.contains('Potato')) return 'Potato';
    if (className.contains('Tomato')) return 'Tomato';
    return className.split('___')[0];
  }

  String _getConfidenceLevel(double confidence) {
    if (confidence >= 0.9) return 'Very High';
    if (confidence >= 0.75) return 'High';
    if (confidence >= 0.6) return 'Medium';
    if (confidence >= 0.45) return 'Low';
    return 'Very Low';
  }

  String _getConfidenceNote(double confidence) {
    if (confidence >= 0.9) {
      return "✅ High confidence detection.\n\n";
    } else if (confidence >= 0.75) {
      return "📊 Good confidence level.\n\n";
    } else if (confidence >= 0.6) {
      return "⚠️ Medium confidence. Consider expert verification.\n\n";
    } else if (confidence >= 0.45) {
      return "⚠️⚠️ Low confidence detection. Please verify with expert.\n\n";
    } else {
      return "❌❌ Very low confidence. Image may not be clear. Please try again with a better quality image.\n\n";
    }
  }

  String _getPrecautions(
    String className,
    Map<String, String> recommendations,
  ) {
    if (className.contains('healthy')) {
      return "• Continue regular monitoring\n• Maintain proper care routine\n• Document plant progress";
    }

    return "• Isolate affected plants if possible\n• Clean tools after handling infected plants\n• Wash hands after plant contact\n• Monitor surrounding plants for spread";
  }

  String _getDiseaseName(String className) {
    if (className.contains('healthy')) {
      final crop = _getDisplayName(className);
      return '✅ Healthy $crop Plant';
    }
    if (className.contains('Early_blight')) return '⚠️ Early Blight';
    if (className.contains('Late_blight')) return '⚠️ Late Blight';
    if (className.contains('Bacterial_spot')) return '🦠 Bacterial Spot';
    if (className.contains('Leaf_Mold')) return '🍂 Leaf Mold';
    if (className.contains('Septoria')) return '🍂 Septoria Leaf Spot';
    if (className.contains('Spider_mites')) return '🕷️ Spider Mites';
    if (className.contains('Target_Spot')) return '🎯 Target Spot';
    if (className.contains('YellowLeaf')) return '🍂 Yellow Leaf Curl Virus';
    if (className.contains('mosaic_virus')) return '🦠 Mosaic Virus';
    return className.split('___').last.replaceAll('_', ' ');
  }

  Map<String, String> _getRecommendations(String className) {
    Map<String, Map<String, String>> recommendations = {
      "Potato___Early_blight": {
        "treatment":
            "🌿 Apply Chlorothalonil fungicide every 7-10 days\n🌿 Remove infected leaves immediately\n🌿 Practice crop rotation for 3 years",
        "fertilizer":
            "💪 Use nitrogen-rich fertilizer (30-0-0) at 50kg per acre\n💪 Apply compost to improve soil health",
        "advice":
            "💧 Water at base of plant, avoid wetting leaves\n✂️ Ensure proper air circulation\n📏 Maintain proper plant spacing",
      },
      "Potato___Late_blight": {
        "treatment":
            "🧪 Apply copper-based fungicide immediately\n🧪 Repeat every 5-7 days until controlled\n🔥 Destroy infected plants to prevent spread",
        "fertilizer":
            "💪 Use potassium-rich fertilizer (0-0-60)\n💪 Apply phosphorus for root development",
        "advice":
            "💧 Avoid overhead irrigation\n🌬️ Improve air circulation\n🔄 Don't plant potatoes in same area next year",
      },
      "Potato___healthy": {
        "treatment":
            "✅ No treatment needed - Preventive care only\n✅ Monitor weekly for early signs",
        "fertilizer":
            "🌱 Apply balanced NPK (10-10-10) every 4 weeks\n🌱 Add organic compost for soil health",
        "advice":
            "💧 Maintain consistent soil moisture\n👁️ Regular monitoring for pests\n🔄 Practice crop rotation",
      },
      "Tomato_Bacterial_spot": {
        "treatment":
            "🧪 Apply copper spray with mancozeb every 7 days\n✂️ Remove and destroy infected leaves",
        "fertilizer":
            "🌱 Use balanced NPK (10-10-10) with calcium\n💪 Apply calcium nitrate for strong cell walls",
        "advice":
            "💧 Avoid overhead watering\n🧤 Disinfect tools after use\n🔄 Rotate crops annually",
      },
      "Tomato_Early_blight": {
        "treatment":
            "🌿 Apply Chlorothalonil fungicide weekly\n✂️ Prune lower leaves and infected branches",
        "fertilizer":
            "💪 Use nitrogen fertilizer (20-0-0) at 40kg per acre\n🌱 Apply mulch to retain moisture",
        "advice":
            "🍂 Remove plant debris at season end\n💧 Water early morning\n📏 Stake plants for air flow",
      },
      "Tomato_Late_blight": {
        "treatment":
            "🧪 Apply copper fungicide immediately\n🔥 Remove and destroy infected plants\n🌿 Use resistant varieties next season",
        "fertilizer":
            "💪 Use potassium fertilizer (0-0-50)\n🌱 Apply balanced NPK for plant health",
        "advice":
            "💧 Avoid evening watering\n🌬️ Improve air circulation\n📏 Increase plant spacing",
      },
      "Tomato_Leaf_Mold": {
        "treatment":
            "🌿 Apply Mancozeb fungicide\n💨 Improve ventilation immediately",
        "fertilizer":
            "🥚 Use calcium-rich fertilizer\n🌱 Apply compost tea for organic nutrients",
        "advice":
            "🌡️ Reduce humidity levels\n💧 Water early morning only\n🌬️ Install fans if in greenhouse",
      },
      "Tomato_Septoria_leaf_spot": {
        "treatment":
            "🌿 Apply Chlorothalonil fungicide every 7-10 days\n✂️ Remove infected leaves immediately",
        "fertilizer":
            "🌱 Use balanced NPK (10-10-10)\n💪 Apply potassium for disease resistance",
        "advice":
            "💧 Water at base only\n🍂 Clean up fallen leaves\n🔄 Rotate with non-host crops",
      },
      "Tomato_Spider_mites_Two_spotted_spider_mite": {
        "treatment":
            "🌿 Apply neem oil every 3 days\n💧 Spray leaves with strong water stream",
        "fertilizer":
            "💪 Use potassium fertilizer to strengthen plants\n🌱 Apply seaweed extract",
        "advice":
            "🐞 Introduce predatory mites\n💧 Increase humidity around plants\n👁️ Check underside of leaves regularly",
      },
      "Tomato__Target_Spot": {
        "treatment":
            "🧪 Apply copper-based fungicide every 7 days\n✂️ Remove and destroy infected leaves",
        "fertilizer":
            "🌱 Use balanced NPK with micronutrients\n💪 Apply zinc and manganese supplements",
        "advice":
            "📏 Avoid overcrowding\n🔄 Rotate crops every 2-3 years\n💧 Water at soil level",
      },
      "Tomato__Tomato_YellowLeaf__Curl_Virus": {
        "treatment":
            "🦟 Control whitefly population with neem oil\n🟡 Use yellow sticky traps\n🔥 Remove infected plants immediately",
        "fertilizer":
            "🌱 Use balanced NPK to support plant health\n💪 Apply silicon for stronger plants",
        "advice":
            "🛡️ Use insect netting\n👁️ Monitor for whiteflies daily\n🌱 Plant resistant varieties",
      },
      "Tomato__Tomato_mosaic_virus": {
        "treatment":
            "⚠️ No cure available - focus on prevention\n🔥 Remove and destroy infected plants",
        "fertilizer":
            "🌱 Use balanced NPK to maintain vigor\n💪 Apply compost for overall health",
        "advice":
            "🧤 Disinfect tools with bleach\n🚭 Wash hands before handling plants\n🌱 Use virus-free seeds",
      },
      "Tomato_healthy": {
        "treatment":
            "✅ No treatment needed\n✅ Maintain preventive care schedule",
        "fertilizer":
            "🌱 Apply balanced NPK (10-10-10) monthly\n🌱 Add compost every 2 months",
        "advice":
            "💧 Water consistently\n👁️ Monitor weekly for issues\n🔄 Rotate crops annually",
      },
      "Pepper__bell___Bacterial_spot": {
        "treatment":
            "🧪 Apply copper-based bactericide weekly\n✂️ Remove infected leaves and fruit",
        "fertilizer":
            "🌱 Use balanced NPK with calcium nitrate\n💪 Apply magnesium sulfate",
        "advice":
            "💧 Avoid overhead irrigation\n🧤 Disinfect pruning tools\n🔄 3-year crop rotation",
      },
      "Pepper__bell___healthy": {
        "treatment": "✅ No treatment needed\n✅ Continue preventive measures",
        "fertilizer":
            "🌱 Apply balanced NPK (10-10-10) every 4 weeks\n💪 Add bone meal for phosphorus",
        "advice":
            "💧 Maintain even soil moisture\n👁️ Regular pest scouting\n🌱 Mulch to retain moisture",
      },
    };

    return recommendations[className] ??
        {
          "treatment":
              "👨‍🌾 Consult local agricultural expert for specific treatment",
          "fertilizer":
              "🧪 Get soil test done for accurate fertilizer recommendation",
          "advice":
              "📞 Contact your local agricultural extension office for assistance",
        };
  }

  Future<bool> validateModel() async {
    if (!isLoaded || _interpreter == null) return false;

    try {
      // Create dummy input (all zeros)
      var testInput = List.generate(
        1,
        (_) => List.generate(
          inputSize,
          (_) =>
              List.generate(inputSize, (_) => List.filled(inputChannels, 0.0)),
        ),
      );

      var testOutput = List.generate(
        1,
        (_) => List.filled(classNames.length, 0.0),
      );

      _interpreter!.run(testInput, testOutput);
      return true;
    } catch (e) {
      print("❌ Model validation failed: $e");
      return false;
    }
  }

  void dispose() {
    print("🔄 Disposing TFLite service...");
    _interpreter?.close();
    _interpreter = null;
    isLoaded = false;
    print("✅ TFLite service disposed");
  }
}
