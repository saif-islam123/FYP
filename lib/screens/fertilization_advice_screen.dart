import 'package:flutter/material.dart';
import 'package:smartcrop_care/data/crop_data.dart';
import 'package:smartcrop_care/models/crop_model.dart';

class FertilizerAdviceScreen extends StatefulWidget {
  const FertilizerAdviceScreen({super.key});

  @override
  State<FertilizerAdviceScreen> createState() => _FertilizerAdviceScreenState();
}

class _FertilizerAdviceScreenState extends State<FertilizerAdviceScreen> {
  int selectedIndex = 0;
  final ScrollController _scrollController = ScrollController();

  // Language toggle state (true = Urdu, false = English)
  bool isUrdu = true;

  // English translations
  final Map<String, String> englishTips = {
    "گندم":
        "Apply nitrogen in splits, fertilize after irrigation, avoid excess fertilizer, and use phosphorus at sowing time.",
    "چاول":
        "Use urea carefully in flooded fields, apply phosphorus and potassium at transplanting.",
    "مکئی":
        "Apply phosphorus in early stage and nitrogen during growth period.",
    "کپاس":
        "Use balanced NPK, avoid excess nitrogen, apply potassium before flowering.",
    "گنا":
        "Apply nitrogen in splits, phosphorus at sowing, and potassium later.",
    "ٹماٹر":
        "Apply more phosphorus at planting time, potassium is essential for fruit.",
    "آلو": "Use balanced fertilizer, excess nitrogen will produce more leaves.",
    "پیاز": "Apply nitrogen in splits, potassium improves storage.",
    "مرچ":
        "Apply phosphorus in early stage, then potassium and nitrogen later.",
    "بینگن": "Use balanced NPK, nitrogen early and potassium later.",
    "کدو": "Apply nitrogen during vine growth and potassium at flowering time.",
    "تمباکو": "Use fertilizer with high potassium and low chlorine.",
    "بھنڈی": "Apply nitrogen, phosphorus, and potassium in splits.",
    "لہسن":
        "Apply adequate amounts of nitrogen and potassium, avoid excessive water.",
    "بند گوبھی": "Nitrogen increases leaves and potassium improves quality.",
    "مٹر": "Apply less nitrogen because peas fix their own nitrogen.",
    "پھول گوبھی":
        "Nitrogen is essential for head development, don't overapply.",
    "گاجر": "Phosphorus is important for roots, avoid excess nitrogen.",
    "گنٹھ گوبھی": "Use balanced fertilizer and increase potassium.",
  };

  String getDefaultEnglishTip() {
    return "Use balanced fertilizer and apply on time.";
  }

  // Urdu tips (original)
  String getUrduTip(String cropNameUr) {
    switch (cropNameUr) {
      case "گندم":
        return "نائٹروجن کو حصوں میں استعمال کریں، آبپاشی کے بعد کھاد دیں، زیادہ کھاد سے بچیں اور بوائی کے وقت فاسفورس استعمال کریں۔";
      case "چاول":
        return "یوریا پانی والے کھیت میں احتیاط سے استعمال کریں، ٹرانسپلانٹ کے وقت فاسفورس اور پوٹاشیم دیں۔";
      case "مکئی":
        return "ابتدائی مرحلے میں فاسفورس اور بڑھوتری کے دوران نائٹروجن دیں۔";
      case "کپاس":
        return "متوازن این پی کے استعمال کریں، زیادہ نائٹروجن سے بچیں، پھول آنے سے پہلے پوٹاش دیں۔";
      case "گنا":
        return "نائٹروجن کو حصوں میں دیں، بوائی کے وقت فاسفورس اور بعد میں پوٹاش دیں۔";
      case "ٹماٹر":
        return "پودے لگاتے وقت فاسفورس زیادہ دیں، پھل کے لیے پوٹاش ضروری ہے۔";
      case "آلو":
        return "متوازن کھاد دیں، زیادہ نائٹروجن سے پتے زیادہ ہوں گے۔";
      case "پیاز":
        return "نائٹروجن کو حصوں میں دیں، پوٹاش ذخیرہ بہتر کرتا ہے۔";
      case "مرچ":
        return "ابتدائی مرحلے میں فاسفورس، بعد میں پوٹاش اور نائٹروجن دیں۔";
      case "بینگن":
        return "متوازن این پی کے استعمال کریں، نائٹروجن ابتدا میں اور پوٹاش بعد میں دیں۔";
      case "کدو":
        return "بیل کی نشوونما کے دوران نائٹروجن اور پھول کے وقت پوٹاش دیں۔";
      case "تمباکو":
        return "زیادہ پوٹاش اور کم کلورین والی کھاد استعمال کریں۔";
      case "بھنڈی":
        return "نائٹروجن، فاسفورس اور پوٹاش کو حصوں میں استعمال کریں۔";
      case "لہسن":
        return "نائٹروجن اور پوٹاش مناسب مقدار میں دیں، زیادہ پانی سے بچیں۔";
      case "بند گوبھی":
        return "نائٹروجن پتے بڑھاتا ہے اور پوٹاش معیار بہتر کرتا ہے۔";
      case "مٹر":
        return "کم نائٹروجن دیں کیونکہ مٹر خود نائٹروجن بناتا ہے۔";
      case "پھول گوبھی":
        return "نائٹروجن سر کی نشوونما کے لیے ضروری ہے، زیادہ نہ دیں۔";
      case "گاجر":
        return "فاسفورس جڑ کے لیے اہم ہے، زیادہ نائٹروجن سے بچیں۔";
      case "گنٹھ گوبھی":
        return "متوازن کھاد استعمال کریں اور پوٹاش بڑھائیں۔";
      default:
        return "متوازن کھاد استعمال کریں اور وقت پر دیں۔";
    }
  }

  String getFertilizerTip(String cropNameUr) {
    if (isUrdu) {
      return getUrduTip(cropNameUr);
    } else {
      return englishTips[cropNameUr] ?? getDefaultEnglishTip();
    }
  }

  String getInstructionText() {
    return isUrdu
        ? "کھاد کی سفارشات دیکھنے کے لیے اپنی فصل منتخب کریں"
        : "Select your crop to see recommended fertilizers";
  }

  String getTitleText() {
    return isUrdu ? "کھاد کی سفارشات" : "Fertilization Advice";
  }

  String getRecommendedFertilizersText() {
    return isUrdu ? "تجویز کردہ کھادیں" : "Recommended Fertilizers";
  }

  String getTypeText() {
    return isUrdu ? "قسم" : "Type";
  }

  String getDoseText() {
    return isUrdu ? "مقدار" : "Dose";
  }

  String getStageText() {
    return isUrdu ? "مرحلہ" : "Stage";
  }

  String getTimingText() {
    return isUrdu ? "وقت" : "Timing";
  }

  @override
  Widget build(BuildContext context) {
    Crop selectedCrop = crops[selectedIndex];

    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        elevation: 0,
        title: Text(
          getTitleText(),
          style: const TextStyle(color: Colors.white),
        ),
        backgroundColor: const Color(0xFF4CAF50),
        centerTitle: true,
        automaticallyImplyLeading: false,
        actions: [
          // Language Toggle Button
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: GestureDetector(
              onTap: () {
                setState(() {
                  isUrdu = !isUrdu;
                });
              },
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    Text(
                      isUrdu ? "EN" : "UR",
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Icon(Icons.translate, color: Colors.white, size: 18),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          /// Instruction
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              getInstructionText(),
              style: const TextStyle(color: Colors.grey, fontSize: 14),
              textAlign: isUrdu ? TextAlign.right : TextAlign.left,
            ),
          ),

          /// Crop Selection
          SizedBox(
            height: 110,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: crops.length,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemBuilder: (context, index) {
                bool isSelected = index == selectedIndex;

                return GestureDetector(
                  onTap: () {
                    setState(() {
                      selectedIndex = index;
                    });

                    _scrollController.animateTo(
                      0,
                      duration: const Duration(milliseconds: 400),
                      curve: Curves.easeInOut,
                    );
                  },
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 10),
                    child: Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(3),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color:
                                  isSelected
                                      ? Colors.green
                                      : Colors.transparent,
                              width: 2,
                            ),
                          ),
                          child: CircleAvatar(
                            radius: 35,
                            backgroundColor: Colors.white,
                            child: ClipOval(
                              child: Image.asset(
                                crops[index].image,
                                width: 70,
                                height: 70,
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          crops[index].name,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: isSelected ? Colors.green : Colors.black,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),

          const SizedBox(height: 10),

          /// TIP CARD (Bilingual Support)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              margin: const EdgeInsets.only(bottom: 10),
              decoration: BoxDecoration(
                color: Colors.green[50],
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.green.shade200),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.tips_and_updates, color: Colors.green),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      getFertilizerTip(selectedCrop.name),
                      textAlign: isUrdu ? TextAlign.right : TextAlign.left,
                      textDirection:
                          isUrdu ? TextDirection.rtl : TextDirection.ltr,
                      style: const TextStyle(
                        fontSize: 13,
                        color: Colors.black87,
                        height: 1.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          /// Title
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  getRecommendedFertilizersText(),
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.green[100],
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    selectedCrop.name,
                    style: const TextStyle(
                      color: Colors.green,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),

          /// LIST
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: selectedCrop.fertilizers.length,
              itemBuilder: (context, index) {
                Fertilizer fert = selectedCrop.fertilizers[index];

                return Container(
                  margin: const EdgeInsets.symmetric(vertical: 10),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(22),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.08),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      /// IMAGE
                      SizedBox(
                        width: 110,
                        height: 150,
                        child: Center(
                          child:
                              fert.image != null
                                  ? Image.asset(fert.image!, fit: BoxFit.cover)
                                  : const Icon(Icons.science, size: 50),
                        ),
                      ),

                      /// DATA
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                fert.name,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),

                              Text(
                                "${getTypeText()}: ${fert.type}",
                                style: const TextStyle(color: Colors.green),
                              ),

                              const SizedBox(height: 6),

                              Text("${getDoseText()}: ${fert.dose}"),
                              Text("${getStageText()}: ${fert.stage}"),
                              Text("${getTimingText()}: ${fert.timing}"),

                              const SizedBox(height: 6),

                              Text(
                                fert.description,
                                style: const TextStyle(
                                  color: Colors.grey,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
