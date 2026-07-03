class Crop {
  final String name;
  final String image;
  final List<Fertilizer> fertilizers;

  Crop({required this.name, required this.image, required this.fertilizers});
}

class Fertilizer {
  final String name;
  final String type;
  final String dose;
  final String stage;
  final String timing;
  final String description;
  final String image; // ✅ NEW FIELD

  Fertilizer({
    required this.name,
    required this.type,
    required this.dose,
    required this.stage,
    required this.timing,
    required this.description,
    required this.image, // ✅ ADD
  });
}
