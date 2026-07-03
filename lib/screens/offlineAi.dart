class OfflineAI {
  static String getAdvice(String crop, String problem, String location) {
    final p = problem.toLowerCase();

    // 🍅 TOMATO
    if (crop == "Tomato") {
      if (p.contains("yellow")) {
        return """
🌱 Problem: Nitrogen deficiency

🌿 Solution:
- Use urea fertilizer
- Improve soil drainage

💧 Irrigation: Every 3-4 days

🧪 Fertilizer: NPK 20-20-20

🛡 Prevention: Avoid overwatering
""";
      }

      if (p.contains("curl")) {
        return """
🌱 Problem: Leaf Curl Virus

🌿 Solution:
- Remove infected leaves
- Spray neem oil

🧪 Fertilizer: Potassium rich fertilizer

🛡 Prevention: Control whiteflies
""";
      }
    }

    // 🌾 WHEAT
    if (crop == "Wheat") {
      return """
🌱 Wheat Advisory:

- Use balanced NPK fertilizer
- Proper irrigation every 7 days
- Watch for rust disease
""";
    }

    return """
🌱 General Advice:
- Keep soil healthy
- Use balanced fertilizer
- Monitor crop daily
""";
  }
}
