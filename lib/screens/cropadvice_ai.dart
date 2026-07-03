import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:geolocator/geolocator.dart';
import 'package:share_plus/share_plus.dart';

// ════════════════════════════════════════════════════════════════════════════
//  CropAdviceScreen — Smart Crop Advisor (Pakistan)
//  • Real-time weather via Open-Meteo (no key)
//  • Disease-specific pest & spray data embedded per crop
//  • Claude (Anthropic) as AI backend — Gemini removed
//  • Full Urdu UI, RTL-aware
// ════════════════════════════════════════════════════════════════════════════

class CropAdviceScreen extends StatefulWidget {
  final List<String> selectedCrops;
  const CropAdviceScreen({super.key, required this.selectedCrops});

  @override
  State<CropAdviceScreen> createState() => _CropAdviceScreenState();
}

class _CropAdviceScreenState extends State<CropAdviceScreen> {
  int _selectedCropIndex = 0;
  String _growthStage = "";
  String _problem = "عام صحت";
  String _aiAdvice = "";
  bool _isLoading = false;
  WeatherData? _weatherData;
  final TextEditingController _customProblemController =
      TextEditingController();

  // ── API Key ───────────────────────────────────────────────────────────────
  // Replace with your actual Anthropic API key
  final String _anthropicApiKey =
      "";
  // ─────────────────────────────────────────────────────────────────────────

  // ── Crop display names ────────────────────────────────────────────────────
  final Map<String, String> _cropDisplayNames = {
    "wheat": "گندم",
    "rice": "چاول",
    "maize": "مکئی",
    "cotton": "کپاس",
    "sugarcane": "گنا",
    "potato": "آلو",
    "tomato": "ٹماٹر",
    "onion": "پیاز",
    "chili": "مرچ",
    "garlic": "لہسن",
    "mustard": "سرسوں",
    "sunflower": "سورج مکھی",
    "barley": "جو",
    "millet": "باجرہ",
    "cucumber": "کھیرا",
    "cabbage": "بند گوبھی",
    "cauliflower": "پھول گوبھی",
    "ginger": "ادرک",
    "okra": "بھنڈی",
    "spinach": "پالک",
    "pumpkin": "کدو",
    "eggplant": "بینگن",
    "radish": "مولی",
    "zucchini": "توری",
    "carrot": "گاجر",
    "lemon": "لیموں",
    "peas": "مٹر",
  };

  // ── Growth Stages ─────────────────────────────────────────────────────────
  final Map<String, List<String>> _growthStages = {
    "wheat": [
      "انکرن اور پودے کا مرحلہ (فیکس 1-3)",
      "ٹہنیاں نکلنے کا مرحلہ (فیکس 3-5)",
      "تانے کا بڑھنے کا مرحلہ (فیکس 6-9)",
      "بالی بننے کا مرحلہ (فیکس 10.0)",
      "پھول آنے کا مرحلہ (فیکس 10.5.1)",
      "دانہ بھرنے اور پکنے کا مرحلہ (فیکس 11)",
    ],
    "rice": [
      "پودے کا مرحلہ (0-30 دن)",
      "پودوں کی نشوونما (30-60 دن)",
      "زیادہ سے زیادہ ٹہنیاں (60-80 دن)",
      "بالی بننا اور خوشہ نکلنا",
      "دودھیلا پن / دانہ بھرنے کا مرحلہ",
      "پختگی اور کٹائی",
    ],
    "maize": [
      "نکلنے سے ابتدائی نشوونما (VE-V5)",
      "درمیانی نشوونما (V6-V8)",
      "آخری نشوونما (V9-V12)",
      "جھنڈ اور ریشم نکلنا (VT اور R1)",
      "تولیدی مرحلہ (R2-R6)",
    ],
    "cotton": [
      "انکرن اور پودے کا مرحلہ (0-4 ہفتے)",
      "پتوں کی نشوونما (4-8 ہفتے)",
      "چوکور اور پھول آنے کا مرحلہ (8-12 ہفتے)",
      "بولی کی نشوونما (12-16 ہفتے)",
      "بولی کھلنا اور پختگی (16+ ہفتے)",
    ],
    "sugarcane": [
      "اگنے کا مرحلہ (0-60 دن)",
      "ٹہنیاں نکلنے کا مرحلہ (60-150 دن)",
      "لمبائی بڑھنے کا مرحلہ (150-240 دن)",
      "پختگی کا مرحلہ (240-360+ دن)",
    ],
    "potato": [
      "اگنا / انکرن (0-20 دن)",
      "پودوں کی نشوونما (20-50 دن)",
      "تند بننا اور پھول آنا (50-70 دن)",
      "تند کا بڑھنا (70-90 دن)",
      "پختگی اور کٹائی (90-120 دن)",
    ],
    "tomato": [
      "ابتدائی نشوونما (ہفتے 1-4)",
      "پھول اور پہلے پھل (ہفتے 5-7)",
      "پھل کی نشوونما (ہفتے 8-10)",
      "پکنے اور کٹائی کا مرحلہ (ہفتے 11+)",
    ],
    "onion": [
      "نرسری کا مرحلہ (0-30 دن)",
      "پودوں کی نشوونما (20-45 دن)",
      "پیاز بننے کا مرحلہ (40-70 دن)",
      "پختگی اور کٹائی کا مرحلہ (70-90 دن)",
    ],
    "chili": [
      "پودے کا مرحلہ (0-30 دن)",
      "پودوں کی نشوونما (30-60 دن)",
      "پھول آنے کا مرحلہ (60-75 دن)",
      "پھل کی نشوونما اور پختگی (75+ دن)",
    ],
    "garlic": [
      "غیر فعال / پودے لگانے کا مرحلہ",
      "اگنے کا مرحلہ (0-20 دن)",
      "پتوں کی نشوونما (20-60 دن)",
      "پیاز کی شروعات (60-90 دن)",
      "پختگی / کٹائی کا مرحلہ (90-150 دن)",
    ],
    "mustard": [
      "پودے کا مرحلہ (0-30 دن)",
      "شاخیں نکلنے کا مرحلہ (30-60 دن)",
      "پھول آنے کا مرحلہ (60-75 دن)",
      "پھلی بننے کا مرحلہ (75-90 دن)",
      "پختگی / کٹائی کا مرحلہ (90+ دن)",
    ],
    "sunflower": [
      "انکرن (VE-V2)",
      "پودوں کی نشوونما (V3-V12)",
      "کلی بننے کا مرحلہ (R1-R3)",
      "پھول آنے کا مرحلہ (R4-R5)",
      "دانہ بھرنے کا مرحلہ (R6-R8)",
      "پختگی کا مرحلہ (R9)",
    ],
    "barley": [
      "انکرن اور ابتدائی پودے (GS 10-25)",
      "ٹہنیوں سے تانے کا مرحلہ (GS 25-32)",
      "پرچم پتے کا نکلنا (GS 37-39)",
      "بالی بننے کا مرحلہ (GS 45-49)",
      "پھول آنے کا مرحلہ (GS 55-65)",
      "دانہ پکنے کا مرحلہ (GS 70-90)",
    ],
    "millet": [
      "انکرن اور پودے کا مرحلہ (0-15 دن)",
      "پودوں کی نشوونما (15-30 دن)",
      "ٹہنیاں نکلنا (30-45 دن)",
      "خوشہ بننے کا مرحلہ (45-60 دن)",
      "دانہ بھرنے کا مرحلہ (60-75 دن)",
      "پختگی اور کٹائی (75-90 دن)",
    ],
    "cucumber": [
      "انکرن کا مرحلہ (1-7 دن)",
      "پودے کا مرحلہ (7-21 دن)",
      "بیل کی نشوونما (21-35 دن)",
      "پھول آنے کا مرحلہ (35-45 دن)",
      "پھل کی نشوونما (45-60 دن)",
      "کٹائی کا مرحلہ (60+ دن)",
    ],
    "cabbage": [
      "نرسری کا مرحلہ (0-4 ہفتے)",
      "پودوں کی منتقلی اور ابتدائی نشوونما",
      "گلاب کی شکل کا مرحلہ",
      "گوبھی بننے کا مرحلہ",
      "گوبھی بھرنے کا مرحلہ",
      "پختگی اور کٹائی",
    ],
    "cauliflower": [
      "نرسری کا مرحلہ (0-4 ہفتے)",
      "پودوں کی نشوونما (4-6 ہفتے)",
      "پھول بننے کی شروعات (45-60 دن)",
      "پھول بڑھنے کا مرحلہ (60-80 دن)",
      "کٹائی کا مرحلہ (80-100 دن)",
    ],
    "ginger": [
      "پودے لگانے سے پہلے کا مرحلہ",
      "ابتدائی نشوونما (1-3 مہینے)",
      "تند کی نشوونما (3-5 مہینے)",
      "تیز نشوونما (5-7 مہینے)",
      "پختگی کا مرحلہ (7-9 مہینے)",
    ],
    "okra": [
      "انکرن کا مرحلہ (0-7 دن)",
      "پودے کا مرحلہ (7-20 دن)",
      "پودوں کی نشوونما (20-40 دن)",
      "پھول آنے کا مرحلہ (40-50 دن)",
      "پھل کی نشوونما اور کٹائی (50+ دن)",
    ],
    "spinach": [
      "انکرن کا مرحلہ (0-10 دن)",
      "پودے کا مرحلہ (10-25 دن)",
      "پتوں کی نشوونما (25-45 دن)",
      "پختہ نشوونما اور کٹائی (45-60 دن)",
      "پھول نکلنے کا مرحلہ",
    ],
    "pumpkin": [
      "انکرن اور پودے کا مرحلہ (0-15 دن)",
      "ابتدائی پودوں کی نشوونما (15-30 دن)",
      "بیل بننے کا مرحلہ (30-50 دن)",
      "پھول آنے کا مرحلہ (50-65 دن)",
      "پھل کی نشوونما (65-90 دن)",
      "پھل کی پختگی اور کٹائی (90+ دن)",
    ],
    "eggplant": [
      "نرسری کا مرحلہ (0-3 ہفتے)",
      "پودوں کی منتقلی (3-5 ہفتے)",
      "پودوں کی نشوونما (5-8 ہفتے)",
      "پھول آنے کا مرحلہ (8-10 ہفتے)",
      "پھل کی نشوونما اور کٹائی (10+ ہفتے)",
    ],
    "radish": [
      "انکرن (3-7 دن)",
      "پودے کا مرحلہ (7-15 دن)",
      "پتے اور جڑ کی نشوونما (15-30 دن)",
      "جڑ کی تیز نشوونما (30-45 دن)",
      "پختگی اور کٹائی (45-60 دن)",
    ],
    "zucchini": [
      "انکرن اور پودے کا مرحلہ (ہفتے 1-2)",
      "ابتدائی نشوونما (ہفتے 2-4)",
      "پودوں کی تیز نشوونما (ہفتے 4-5)",
      "پھول آنے کا مرحلہ (ہفتہ 5-6)",
      "پھل کی نشوونما اور کٹائی (ہفتہ 6+)",
    ],
    "carrot": [
      "انکرن کا مرحلہ (0-15 دن)",
      "پودے کا مرحلہ (15-40 دن)",
      "جڑ کی نشوونما (40-70 دن)",
      "جڑ کی تیز نشوونما (70-90 دن)",
      "پختگی اور کٹائی (90-120 دن)",
    ],
    "lemon": [
      "سردیوں کے بعد بہار کا آغاز",
      "پھولوں سے پہلے کا مرحلہ",
      "پھول آنے کا مرحلہ",
      "پنکھڑیاں گرنا اور پھل لگنا",
      "پھل کی نشوونما",
      "پھل کی پختگی اور کٹائی",
    ],
    "peas": [
      "انکرن اور پودے کا مرحلہ (0-15 دن)",
      "ابتدائی نشوونما (15-30 دن)",
      "پھولوں سے پہلے کا مرحلہ (30-45 دن)",
      "پھول آنے کا مرحلہ (45-55 دن)",
      "پھلی کی نشوونما (55-70 دن)",
      "پختگی اور کٹائی (70-90 دن)",
    ],
  };

  // ════════════════════════════════════════════════════════════════════════════
  //  DISEASE → PEST + SPRAY DATABASE
  //  Each entry: { pest, chemicalSprays: [{name, dose}], organicSprays: [{name, dose}], notes }
  // ════════════════════════════════════════════════════════════════════════════
  final Map<String, Map<String, DiseaseInfo>> _diseaseDatabase = {
    // ── WHEAT ────────────────────────────────────────────────────────────────
    "wheat": {
      "پتوں کا زنگ": DiseaseInfo(
        pest: "Puccinia triticina (فنگس)",
        chemicalSprays: [
          SprayProduct("پروپیکونازول (Tilt 25 EC)", "0.5 ml/L"),
          SprayProduct("ٹیبوکونازول (Folicur 250 EW)", "0.5 ml/L"),
          SprayProduct("مینکوزیب (Dithane M-45)", "2.5 g/L"),
        ],
        organicSprays: [
          SprayProduct("نیم آئل + صابن", "5 ml/L"),
          SprayProduct("لہسن عرق", "10 ml/L"),
        ],
        notes: "صبح سویرے سپرے کریں۔ 14 دن بعد دہرائیں۔",
      ),
      "تنا زنگ": DiseaseInfo(
        pest: "Puccinia graminis (فنگس)",
        chemicalSprays: [
          SprayProduct("ٹیبوکونازول", "0.5 ml/L"),
          SprayProduct("ٹرائی فلوکسی اسٹروبن", "0.3 ml/L"),
        ],
        organicSprays: [SprayProduct("بیکنگ سوڈا محلول", "5 g/L")],
        notes: "ابتدائی انفیکشن پر فوری اقدام ضروری ہے۔",
      ),
      "دھاری دار زنگ": DiseaseInfo(
        pest: "Puccinia striiformis (فنگس)",
        chemicalSprays: [
          SprayProduct("پروپیکونازول", "0.5 ml/L"),
          SprayProduct("فلوٹریافول", "0.4 ml/L"),
        ],
        organicSprays: [SprayProduct("نیم آئل", "5 ml/L")],
        notes: "ٹھنڈے اور نمی موسم میں زیادہ خطرناک۔",
      ),
      "سفیدی (پاؤڈری پھپھوندی)": DiseaseInfo(
        pest: "Blumeria graminis (فنگس)",
        chemicalSprays: [
          SprayProduct("ہیکساکونازول (Contaf)", "1 ml/L"),
          SprayProduct("مائیکلوبیوٹانل", "0.5 ml/L"),
        ],
        organicSprays: [
          SprayProduct("بیکنگ سوڈا + صابن", "5 g + 2 ml/L"),
          SprayProduct("دودھ محلول 10%", "100 ml/L"),
        ],
        notes: "خشک موسم اور زیادہ نمی میں بڑھتی ہے۔",
      ),
      "کانگ (لوز سمٹ)": DiseaseInfo(
        pest: "Ustilago tritici (فنگس)",
        chemicalSprays: [
          SprayProduct("کاربوکسن + تھیرام (Vitavax)", "2.5 g/kg بیج"),
          SprayProduct("ٹیبوکونازول بیج علاج", "1.5 g/kg بیج"),
        ],
        organicSprays: [SprayProduct("گرم پانی بیج علاج 52°C", "10 منٹ")],
        notes: "بوائی سے پہلے بیج کا علاج سب سے اہم ہے۔",
      ),
      "کرنل بنٹ": DiseaseInfo(
        pest: "Tilletia indica (فنگس)",
        chemicalSprays: [
          SprayProduct("کاربوکسن (Vitavax)", "2 g/kg بیج"),
          SprayProduct("فلوڈائی اوکسونل", "1 g/kg بیج"),
        ],
        organicSprays: [SprayProduct("لہسن عرق بیج علاج", "20 ml/kg بیج")],
        notes: "متاثرہ بیج استعمال نہ کریں۔",
      ),
      "فیوزیریم ہیڈ بلائٹ": DiseaseInfo(
        pest: "Fusarium graminearum (فنگس)",
        chemicalSprays: [
          SprayProduct("ٹیبوکونازول", "0.5 ml/L"),
          SprayProduct("میٹ کونازول", "0.6 ml/L"),
        ],
        organicSprays: [SprayProduct("Trichoderma viride محلول", "5 g/L")],
        notes: "پھول آنے کے وقت سپرے سب سے مؤثر۔",
      ),
      "تلی (اپھیڈ)": DiseaseInfo(
        pest: "Rhopalosiphum padi — گندم تلی",
        chemicalSprays: [
          SprayProduct("امیڈاکلوپریڈ (Confidor)", "0.5 ml/L"),
          SprayProduct("کلورپائری فاس", "2 ml/L"),
          SprayProduct("ڈائی میتھوایٹ (Roger 40 EC)", "2 ml/L"),
        ],
        organicSprays: [
          SprayProduct("نیم آئل", "5 ml/L"),
          SprayProduct("صابن محلول", "5 g/L"),
          SprayProduct("لہسن + مرچ عرق", "10 ml/L"),
        ],
        notes: "کیڑے کم ہوں تو نامیاتی علاج کافی ہے۔",
      ),
      "دیمک": DiseaseInfo(
        pest: "Odontotermes spp. — دیمک",
        chemicalSprays: [
          SprayProduct("کلورپائری فاس 2.5% گرانول", "10 kg/ایکڑ مٹی میں"),
          SprayProduct("امیڈاکلوپریڈ", "بیج علاج 5 ml/kg"),
        ],
        organicSprays: [SprayProduct("نیم کیک", "40 kg/ایکڑ مٹی میں")],
        notes: "بوائی سے پہلے مٹی کا علاج کریں۔",
      ),
      "گندم کا جیسڈ": DiseaseInfo(
        pest: "Jassids — گندم جیسڈ",
        chemicalSprays: [
          SprayProduct("لیمبڈا سائی ہیلوتھرن (Karate)", "1 ml/L"),
          SprayProduct("امیڈاکلوپریڈ", "0.5 ml/L"),
        ],
        organicSprays: [SprayProduct("نیم آئل", "5 ml/L")],
        notes: "شام کو سپرے کریں، شہد کی مکھیاں محفوظ رہیں گی۔",
      ),
    },

    // ── RICE ─────────────────────────────────────────────────────────────────
    "rice": {
      "پتوں کی جھولس (بلاسٹ)": DiseaseInfo(
        pest: "Magnaporthe oryzae (فنگس)",
        chemicalSprays: [
          SprayProduct("ٹرائی سائکلازول (Beam 75 WP)", "0.6 g/L"),
          SprayProduct("آئی سوپروتھیولین", "1 ml/L"),
          SprayProduct("پروپیکونازول", "0.5 ml/L"),
        ],
        organicSprays: [
          SprayProduct("سلیکا محلول", "2 g/L"),
          SprayProduct("Pseudomonas fluorescens", "5 g/L"),
        ],
        notes: "گردن بلاسٹ سب سے خطرناک — خوشہ نکلتے وقت فوری سپرے کریں۔",
      ),
      "بیکٹیریائی پتوں کی جھولس": DiseaseInfo(
        pest: "Xanthomonas oryzae pv. oryzae (بیکٹیریا)",
        chemicalSprays: [
          SprayProduct("کاپر آکسی کلورائیڈ", "3 g/L"),
          SprayProduct("کاپر ہائیڈروکسائیڈ (Kocide)", "2 g/L"),
          SprayProduct("سٹریپٹومائسن + تانبہ مکس", "2 g/L"),
        ],
        organicSprays: [SprayProduct("بانس سرکہ محلول 1%", "10 ml/L")],
        notes: "پانی بھرے کھیت میں بیماری تیز پھیلتی ہے، نکاس بہتر کریں۔",
      ),
      "میان جھولس": DiseaseInfo(
        pest: "Rhizoctonia solani (فنگس)",
        chemicalSprays: [
          SprayProduct("ہیکساکونازول", "1 ml/L"),
          SprayProduct("پروپیکونازول", "0.5 ml/L"),
          SprayProduct("ایزوکسی اسٹروبن", "1 ml/L"),
        ],
        organicSprays: [SprayProduct("Trichoderma harzianum", "5 g/L")],
        notes: "زیادہ نائٹروجن سے بیماری بڑھتی ہے۔",
      ),
      "تانا چھید کرنے والا کیڑا": DiseaseInfo(
        pest: "Scirpophaga incertulas — پیلا تانا چھیدک",
        chemicalSprays: [
          SprayProduct("کلورانٹرانلیپرول (Coragen 18.5 SC)", "0.3 ml/L"),
          SprayProduct("کارٹیپ ہائیڈروکلورائیڈ", "1 g/L"),
          SprayProduct("کلورپائری فاس + سائپرمیتھرن", "2 ml/L"),
        ],
        organicSprays: [
          SprayProduct("Bacillus thuringiensis (Bt)", "1 g/L"),
          SprayProduct("نیم آئل", "5 ml/L"),
        ],
        notes: "انڈے کے ٹکڑے دیکھتے ہی سپرے کریں۔",
      ),
      "بھورا پودا مچھر": DiseaseInfo(
        pest: "Nilaparvata lugens — BPH",
        chemicalSprays: [
          SprayProduct("بوپروفیزن (Applaud 25 SC)", "1 ml/L"),
          SprayProduct("امیڈاکلوپریڈ", "0.5 ml/L"),
          SprayProduct("ایتھی فین پراکس", "1 ml/L"),
        ],
        organicSprays: [
          SprayProduct("نیم آئل", "5 ml/L"),
          SprayProduct("صابن محلول", "5 g/L"),
        ],
        notes: "سپرے پودے کے نچلے حصے پر کریں جہاں کیڑے ہوتے ہیں۔",
      ),
      "جھوٹی سمٹ": DiseaseInfo(
        pest: "Ustilaginoidea virens (فنگس)",
        chemicalSprays: [
          SprayProduct("پروپیکونازول", "0.5 ml/L"),
          SprayProduct("ٹیبوکونازول + ٹرائی فلوکسی اسٹروبن", "0.4 ml/L"),
        ],
        organicSprays: [SprayProduct("Pseudomonas fluorescens", "5 g/L")],
        notes: "خوشہ نکلنے سے 7-10 دن پہلے سپرے کریں۔",
      ),
    },

    // ── MAIZE ────────────────────────────────────────────────────────────────
    "maize": {
      "شمالی مکئی کی پتی جھولس": DiseaseInfo(
        pest: "Exserohilum turcicum (فنگس)",
        chemicalSprays: [
          SprayProduct("مینکوزیب", "2.5 g/L"),
          SprayProduct("ایزوکسی اسٹروبن", "1 ml/L"),
          SprayProduct("پروتھیوکونازول", "0.5 ml/L"),
        ],
        organicSprays: [
          SprayProduct("نیم آئل", "5 ml/L"),
          SprayProduct("Trichoderma viride", "5 g/L"),
        ],
        notes: "14 دن کے وقفے سے 2 بار سپرے کریں۔",
      ),
      "خزاں فوجی کیڑا": DiseaseInfo(
        pest: "Spodoptera frugiperda — Fall Armyworm",
        chemicalSprays: [
          SprayProduct("کلورانٹرانلیپرول (Coragen)", "0.3 ml/L"),
          SprayProduct("اسپائنوسیڈ (Tracer)", "0.5 ml/L"),
          SprayProduct("لیمبڈا سائی ہیلوتھرن", "1 ml/L"),
        ],
        organicSprays: [
          SprayProduct("Bacillus thuringiensis (Bt)", "1.5 g/L"),
          SprayProduct("نیم آئل", "10 ml/L"),
          SprayProduct("اسپینوسیڈ نامیاتی", "0.5 ml/L"),
        ],
        notes: "پتوں کے مڑے ہوئے حصے پر سپرے کریں جہاں لاروا چھپتا ہے۔",
      ),
      "مکئی کا زنگ": DiseaseInfo(
        pest: "Puccinia polysora (فنگس)",
        chemicalSprays: [
          SprayProduct("پروپیکونازول", "0.5 ml/L"),
          SprayProduct("مینکوزیب", "2.5 g/L"),
        ],
        organicSprays: [SprayProduct("بیکنگ سوڈا محلول", "5 g/L")],
        notes: "نم اور گرم موسم میں زیادہ خطرہ۔",
      ),
      "فوجی کیڑا": DiseaseInfo(
        pest: "Spodoptera exempta — African Armyworm",
        chemicalSprays: [
          SprayProduct("کلوروپائری فاس", "2 ml/L"),
          SprayProduct("ایمامیکٹن بینزویٹ (Proclaim)", "0.4 g/L"),
        ],
        organicSprays: [
          SprayProduct("Bt محلول", "1 g/L"),
          SprayProduct("نیم آئل + صابن", "10+5 ml/L"),
        ],
        notes: "رات کو سپرے زیادہ مؤثر کیونکہ کیڑا رات کو فعال ہوتا ہے۔",
      ),
      "ڈنٹھل کی سڑاند": DiseaseInfo(
        pest: "Fusarium spp. / Diplodia (فنگس)",
        chemicalSprays: [
          SprayProduct("کاربینڈازم", "1 g/L"),
          SprayProduct("تھیوفینیٹ میتھائل", "1 g/L"),
        ],
        organicSprays: [SprayProduct("Trichoderma harzianum", "5 g/L مٹی میں")],
        notes: "فصل گردش اور نکاس بہتر کریں۔",
      ),
    },

    // ── COTTON ───────────────────────────────────────────────────────────────
    "cotton": {
      "بولی چھید کرنے والا کیڑا (امریکن سنڈی)": DiseaseInfo(
        pest: "Helicoverpa armigera — امریکن بول ورم",
        chemicalSprays: [
          SprayProduct("کلورانٹرانلیپرول (Coragen 18.5 SC)", "0.3 ml/L"),
          SprayProduct("ایمامیکٹن بینزویٹ (Proclaim 5 SG)", "0.4 g/L"),
          SprayProduct("اسپینوسیڈ (Tracer 45 SC)", "0.5 ml/L"),
        ],
        organicSprays: [
          SprayProduct("Bacillus thuringiensis (Bt)", "1 g/L"),
          SprayProduct("نیم آئل 1500 ppm", "5 ml/L"),
        ],
        notes: "جال (pheromone traps) لگائیں، 8/ایکڑ — فوری اطلاع ملے گی۔",
      ),
      "سفید مکھی": DiseaseInfo(
        pest: "Bemisia tabaci — سفید مکھی (CLCV وائرس کیریئر)",
        chemicalSprays: [
          SprayProduct("بوپروفیزن + امیڈاکلوپریڈ", "1+0.5 ml/L"),
          SprayProduct("اسپائرومیسی فین (Movento)", "0.5 ml/L"),
          SprayProduct("فلونیکامڈ (Ulala)", "0.3 g/L"),
        ],
        organicSprays: [
          SprayProduct("نیم آئل", "5 ml/L"),
          SprayProduct("صابن + پانی", "5 g/L"),
          SprayProduct("پیلے چپکنے والے جال", "10/ایکڑ"),
        ],
        notes: "کیمیائی دوائیں باری باری تبدیل کریں (resistance management)۔",
      ),
      "پتوں کا مڑنا وائرس (CLCV)": DiseaseInfo(
        pest: "Cotton Leaf Curl Virus (سفید مکھی سے پھیلتا ہے)",
        chemicalSprays: [
          SprayProduct("امیڈاکلوپریڈ (سفید مکھی کے لیے)", "0.5 ml/L"),
          SprayProduct("تھیامیتھوکسم (Actara)", "0.3 g/L"),
        ],
        organicSprays: [SprayProduct("نیم آئل (سفید مکھی روکنے کو)", "5 ml/L")],
        notes:
            "وائرس کا براہ راست علاج نہیں — ویکٹر (سفید مکھی) کنٹرول کریں۔ متاثرہ پودے اکھاڑ کر جلائیں۔",
      ),
      "تلی (اپھیڈ)": DiseaseInfo(
        pest: "Aphis gossypii — کپاس تلی",
        chemicalSprays: [
          SprayProduct("ڈائی میتھوایٹ", "2 ml/L"),
          SprayProduct("امیڈاکلوپریڈ", "0.5 ml/L"),
          SprayProduct("اسیٹامیپریڈ (Mospilan)", "0.4 g/L"),
        ],
        organicSprays: [
          SprayProduct("نیم آئل", "5 ml/L"),
          SprayProduct("صابن محلول", "5 g/L"),
          SprayProduct("لہسن + مرچ عرق", "10 ml/L"),
        ],
        notes: "قدرتی دشمن (لیڈی برڈ بیٹل) محفوظ رکھیں۔",
      ),
      "میلی بگ": DiseaseInfo(
        pest: "Phenacoccus solenopsis — کپاس میلی بگ",
        chemicalSprays: [
          SprayProduct("کلورپائری فاس", "2 ml/L"),
          SprayProduct("پروفینوفاس (Curacron)", "2 ml/L"),
          SprayProduct("امیڈاکلوپریڈ", "0.5 ml/L"),
        ],
        organicSprays: [
          SprayProduct("نیم آئل", "10 ml/L"),
          SprayProduct("اسپرٹ + صابن محلول", "5+5 ml/L"),
        ],
        notes: "چیونٹیوں کو بھی کنٹرول کریں جو میلی بگ کو پھیلاتی ہیں۔",
      ),
      "جڑوں کی سڑاند (ورٹیسیلیم)": DiseaseInfo(
        pest: "Verticillium dahliae (فنگس)",
        chemicalSprays: [
          SprayProduct("کاربینڈازم", "1 g/L مٹی ڈرینچ"),
          SprayProduct("تھیوفینیٹ میتھائل", "1 g/L"),
        ],
        organicSprays: [
          SprayProduct("Trichoderma viride", "5 g/L مٹی میں"),
          SprayProduct("نیم کیک", "40 kg/ایکڑ"),
        ],
        notes: "فصل گردش ضروری ہے۔ مٹی کی تبدیلی نہ ہو۔",
      ),
    },

    // ── TOMATO ───────────────────────────────────────────────────────────────
    "tomato": {
      "آخری جھولس": DiseaseInfo(
        pest: "Phytophthora infestans (فنگس/اوومائسیٹ)",
        chemicalSprays: [
          SprayProduct("میٹالیکسل + مینکوزیب (Ridomil Gold)", "2.5 g/L"),
          SprayProduct("سائموکسینل + مینکوزیب (Curzate M8)", "2 g/L"),
          SprayProduct("آئی پروویلیکارب + پروپینب (Melody Duo)", "2 g/L"),
        ],
        organicSprays: [
          SprayProduct("کاپر آکسی کلورائیڈ", "3 g/L"),
          SprayProduct("Bacillus subtilis (Serenade)", "4 ml/L"),
        ],
        notes: "بارش کے بعد فوری سپرے کریں۔ 7 دن کا وقفہ رکھیں۔",
      ),
      "ابتدائی جھولس": DiseaseInfo(
        pest: "Alternaria solani (فنگس)",
        chemicalSprays: [
          SprayProduct("مینکوزیب", "2.5 g/L"),
          SprayProduct("کلوروتھیلونل (Bravo)", "2 ml/L"),
          SprayProduct("ایزوکسی اسٹروبن", "1 ml/L"),
        ],
        organicSprays: [
          SprayProduct("نیم آئل", "5 ml/L"),
          SprayProduct("بیکنگ سوڈا", "5 g/L"),
        ],
        notes: "نیچے کے پتے زیادہ متاثر ہوتے ہیں — ملچنگ سے روکیں۔",
      ),
      "پھل چھید کرنے والا": DiseaseInfo(
        pest: "Helicoverpa armigera — ٹماٹر پھل چھیدک",
        chemicalSprays: [
          SprayProduct("کلورانٹرانلیپرول (Coragen)", "0.3 ml/L"),
          SprayProduct("ایمامیکٹن بینزویٹ", "0.4 g/L"),
          SprayProduct("اسپینوسیڈ", "0.5 ml/L"),
        ],
        organicSprays: [
          SprayProduct("Bacillus thuringiensis (Bt)", "1 g/L"),
          SprayProduct("نیم آئل", "5 ml/L"),
        ],
        notes: "pheromone traps لگائیں۔ متاثرہ پھل فوری اٹھائیں۔",
      ),
      "پتوں کا مڑنا وائرس (ToLCV)": DiseaseInfo(
        pest: "Tomato Leaf Curl Virus (سفید مکھی سے پھیلتا ہے)",
        chemicalSprays: [
          SprayProduct("امیڈاکلوپریڈ (ویکٹر کنٹرول)", "0.5 ml/L"),
          SprayProduct("تھیامیتھوکسم", "0.3 g/L"),
        ],
        organicSprays: [
          SprayProduct("نیم آئل (سفید مکھی)", "5 ml/L"),
          SprayProduct("پیلے جال", "10/ایکڑ"),
        ],
        notes: "مزاحم اقسام لگائیں۔ متاثرہ پودے اکھاڑ کر جلائیں۔",
      ),
      "سفید مکھی": DiseaseInfo(
        pest: "Bemisia tabaci",
        chemicalSprays: [
          SprayProduct("اسپائرومیسی فین (Movento)", "0.5 ml/L"),
          SprayProduct("بوپروفیزن", "1 ml/L"),
          SprayProduct("فلونیکامڈ", "0.3 g/L"),
        ],
        organicSprays: [
          SprayProduct("نیم آئل", "5 ml/L"),
          SprayProduct("صابن محلول", "5 g/L"),
        ],
        notes: "دوائیں rotate کریں resistance سے بچنے کے لیے۔",
      ),
      "بیکٹیریائی مرجھاؤ": DiseaseInfo(
        pest: "Ralstonia solanacearum (بیکٹیریا)",
        chemicalSprays: [
          SprayProduct("کاپر آکسی کلورائیڈ", "3 g/L"),
          SprayProduct("کاپر ہائیڈروکسائیڈ", "2 g/L"),
        ],
        organicSprays: [
          SprayProduct("Pseudomonas fluorescens", "10 g/L مٹی میں"),
          SprayProduct("Trichoderma harzianum", "5 g/L"),
        ],
        notes: "مٹی سے پھیلتا ہے — فصل گردش اور صاف اوزار ضروری ہیں۔",
      ),
      "پھل کے سرے کی سڑاند": DiseaseInfo(
        pest: "کیلشیم کی کمی (غیر متعدی)",
        chemicalSprays: [
          SprayProduct("کیلشیم نائٹریٹ", "2 g/L"),
          SprayProduct("کیلشیم کلورائیڈ", "4 g/L"),
        ],
        organicSprays: [SprayProduct("انڈے کے چھلکے پانی", "50 g/L")],
        notes: "پانی کی کمی اور زیادتی دونوں سے بچیں — یکساں آبپاشی کریں۔",
      ),
      "تھرپس": DiseaseInfo(
        pest: "Thrips tabaci / Frankliniella occidentalis",
        chemicalSprays: [
          SprayProduct("اسپینوسیڈ (Tracer)", "0.5 ml/L"),
          SprayProduct("فپرونل", "1.5 ml/L"),
          SprayProduct("ابامیکٹن (Vertimec)", "0.5 ml/L"),
        ],
        organicSprays: [
          SprayProduct("نیم آئل", "5 ml/L"),
          SprayProduct("نیلے چپکنے والے جال", "10/ایکڑ"),
        ],
        notes: "نئے پتے اور پھول چیک کریں — وہاں زیادہ پائے جاتے ہیں۔",
      ),
    },

    // ── POTATO ───────────────────────────────────────────────────────────────
    "potato": {
      "آخری جھولس (لیٹ بلائٹ)": DiseaseInfo(
        pest: "Phytophthora infestans (فنگس/اوومائسیٹ)",
        chemicalSprays: [
          SprayProduct("میٹالیکسل + مینکوزیب (Ridomil Gold MZ)", "2.5 g/L"),
          SprayProduct("سائموکسینل + فامو کسیڈون (Equation Pro)", "0.6 g/L"),
          SprayProduct("فلوپیکولائیڈ + پروپینب (Infinito)", "1.5 ml/L"),
        ],
        organicSprays: [
          SprayProduct("کاپر آکسی کلورائیڈ", "3 g/L"),
          SprayProduct("Bacillus subtilis", "4 ml/L"),
        ],
        notes: "نم اور ٹھنڈے موسم میں 5-7 دن کے وقفے سے سپرے۔",
      ),
      "ابتدائی جھولس (ارلی بلائٹ)": DiseaseInfo(
        pest: "Alternaria solani (فنگس)",
        chemicalSprays: [
          SprayProduct("مینکوزیب", "2.5 g/L"),
          SprayProduct("کلوروتھیلونل", "2 ml/L"),
          SprayProduct("بوسکالڈ + پائریکلوسٹروبن (Bellis)", "0.8 g/L"),
        ],
        organicSprays: [
          SprayProduct("بیکنگ سوڈا + صابن", "5+2 g/L"),
          SprayProduct("نیم آئل", "5 ml/L"),
        ],
        notes: "نیچے سے اوپر پھیلتی ہے — ملچنگ مددگار ہے۔",
      ),
      "تند کی سڑاند": DiseaseInfo(
        pest: "Erwinia carotovora (بیکٹیریا) / Fusarium (فنگس)",
        chemicalSprays: [
          SprayProduct("کاپر آکسی کلورائیڈ", "3 g/L"),
          SprayProduct("کاربینڈازم", "1 g/L"),
        ],
        organicSprays: [SprayProduct("Trichoderma viride", "5 g/L")],
        notes: "کٹے ہوئے بیج کو خشک کریں اور فنگسائیڈ لگائیں۔",
      ),
      "تلی (اپھیڈ)": DiseaseInfo(
        pest: "Myzus persicae — آلو تلی (وائرس کیریئر)",
        chemicalSprays: [
          SprayProduct("ڈائی میتھوایٹ", "2 ml/L"),
          SprayProduct("امیڈاکلوپریڈ", "0.5 ml/L"),
          SprayProduct("تھیامیتھوکسم", "0.3 g/L"),
        ],
        organicSprays: [
          SprayProduct("نیم آئل", "5 ml/L"),
          SprayProduct("صابن محلول", "5 g/L"),
        ],
        notes: "وائرس Y اور لیف رول وائرس سے بچنے کے لیے تلی ضرور کنٹرول کریں۔",
      ),
      "کولوراڈو بیٹل": DiseaseInfo(
        pest: "Leptinotarsa decemlineata — کولوراڈو بیٹل",
        chemicalSprays: [
          SprayProduct("اسپینوسیڈ", "0.5 ml/L"),
          SprayProduct("امیڈاکلوپریڈ", "0.5 ml/L"),
          SprayProduct("کلورپائری فاس", "2 ml/L"),
        ],
        organicSprays: [
          SprayProduct("Bacillus thuringiensis var. tenebrionis", "1 g/L"),
          SprayProduct("نیم آئل", "5 ml/L"),
        ],
        notes: "انڈے کے گروہ اور لاروا دستی چنیں۔",
      ),
      "عام کھجلی": DiseaseInfo(
        pest: "Streptomyces scabies (بیکٹیریا — مٹی میں)",
        chemicalSprays: [
          SprayProduct("گندھک (سلفر) پاؤڈر", "مٹی میں 20 kg/ایکڑ"),
        ],
        organicSprays: [
          SprayProduct("مٹی کا pH 5.0-5.2 رکھیں", "تیزابی بنائیں"),
        ],
        notes: "بیج کا علاج اور مٹی کو تیزابی رکھنا سب سے مؤثر۔",
      ),
    },

    // ── COTTON (additional diseases) ─────────────────────────────────────────
    // ── ONION ────────────────────────────────────────────────────────────────
    "onion": {
      "جامنی دھبے": DiseaseInfo(
        pest: "Alternaria porri (فنگس)",
        chemicalSprays: [
          SprayProduct("مینکوزیب", "2.5 g/L"),
          SprayProduct("پروپیکونازول", "0.5 ml/L"),
          SprayProduct("ایزوکسی اسٹروبن", "1 ml/L"),
        ],
        organicSprays: [
          SprayProduct("بیکنگ سوڈا", "5 g/L"),
          SprayProduct("نیم آئل", "5 ml/L"),
        ],
        notes: "نمی کم رکھیں۔ پانی براہ راست پتوں پر نہ دیں۔",
      ),
      "تھرپس": DiseaseInfo(
        pest: "Thrips tabaci — پیاز تھرپس",
        chemicalSprays: [
          SprayProduct("اسپینوسیڈ (Tracer)", "0.5 ml/L"),
          SprayProduct("ابامیکٹن", "0.5 ml/L"),
          SprayProduct("فپرونل", "1.5 ml/L"),
        ],
        organicSprays: [
          SprayProduct("نیم آئل", "5 ml/L"),
          SprayProduct("نیلے جال", "15/ایکڑ"),
        ],
        notes: "خشک موسم میں زیادہ حملہ — آبپاشی بڑھائیں۔",
      ),
      "سفید سڑاند": DiseaseInfo(
        pest: "Sclerotium cepivorum (فنگس)",
        chemicalSprays: [
          SprayProduct("ٹیبوکونازول", "1 ml/L"),
          SprayProduct("ہیکساکونازول", "1 ml/L"),
        ],
        organicSprays: [
          SprayProduct("Trichoderma harzianum", "5 g/L مٹی میں"),
          SprayProduct("نیم کیک", "40 kg/ایکڑ"),
        ],
        notes: "ایک بار آئے تو 8+ سال مٹی میں رہتی ہے۔ فصل گردش ضروری ہے۔",
      ),
      "گردن کی سڑاند": DiseaseInfo(
        pest: "Botrytis allii (فنگس)",
        chemicalSprays: [
          SprayProduct("آئی پروڈیون (Rovral)", "1.5 g/L"),
          SprayProduct("بوسکالڈ", "0.5 g/L"),
        ],
        organicSprays: [SprayProduct("Bacillus subtilis", "4 ml/L")],
        notes: "کٹائی کے بعد اچھی طرح خشک کریں — ذخیرے میں نمی نہ ہو۔",
      ),
      "نیچی پھپھوندی": DiseaseInfo(
        pest: "Peronospora destructor (فنگس)",
        chemicalSprays: [
          SprayProduct("میٹالیکسل + مینکوزیب (Ridomil)", "2.5 g/L"),
          SprayProduct("فوسیٹائل الومینیم (Aliette)", "2 g/L"),
        ],
        organicSprays: [SprayProduct("کاپر آکسی کلورائیڈ", "3 g/L")],
        notes: "ٹھنڈا اور نمی موسم خطرناک — 7 دن کے وقفے سے سپرے۔",
      ),
    },

    // ── CHILI ────────────────────────────────────────────────────────────────
    "chili": {
      "اینتھریکنوز (پھل سڑنا)": DiseaseInfo(
        pest: "Colletotrichum capsici (فنگس)",
        chemicalSprays: [
          SprayProduct("مینکوزیب", "2.5 g/L"),
          SprayProduct("ایزوکسی اسٹروبن", "1 ml/L"),
          SprayProduct("تھیوفینیٹ میتھائل", "1 g/L"),
        ],
        organicSprays: [
          SprayProduct("بیکنگ سوڈا", "5 g/L"),
          SprayProduct("نیم آئل", "5 ml/L"),
        ],
        notes: "گرم نمی موسم میں زیادہ خطرہ۔ نرم پھل توڑ کر تلف کریں۔",
      ),
      "بیکٹیریائی مرجھاؤ": DiseaseInfo(
        pest: "Ralstonia solanacearum (بیکٹیریا)",
        chemicalSprays: [
          SprayProduct("کاپر ہائیڈروکسائیڈ", "2 g/L"),
          SprayProduct("کاپر آکسی کلورائیڈ", "3 g/L"),
        ],
        organicSprays: [
          SprayProduct("Pseudomonas fluorescens", "10 g/L"),
          SprayProduct("Trichoderma harzianum", "5 g/L"),
        ],
        notes: "مٹی کے ذریعے پھیلتا ہے — صاف پودے لگائیں۔",
      ),
      "تھرپس": DiseaseInfo(
        pest: "Scirtothrips dorsalis — مرچ تھرپس",
        chemicalSprays: [
          SprayProduct("اسپینوسیڈ", "0.5 ml/L"),
          SprayProduct("فپرونل", "1.5 ml/L"),
          SprayProduct("ابامیکٹن", "0.5 ml/L"),
        ],
        organicSprays: [
          SprayProduct("نیم آئل", "5 ml/L"),
          SprayProduct("نیلے جال", "15/ایکڑ"),
        ],
        notes: "پتوں کا مڑنا وائرس بھی تھرپس سے پھیلتا ہے۔",
      ),
      "سرخ ذرات": DiseaseInfo(
        pest: "Tetranychus urticae — Red Spider Mite",
        chemicalSprays: [
          SprayProduct("ابامیکٹن (Vertimec 1.8 EC)", "0.5 ml/L"),
          SprayProduct("فینپائروکسیمیٹ (Dynamec)", "0.75 ml/L"),
          SprayProduct("ہیکسی تھیازوکس", "0.5 ml/L"),
        ],
        organicSprays: [
          SprayProduct("گندھک پاؤڈر (سلفر)", "3 g/L"),
          SprayProduct("نیم آئل", "5 ml/L"),
        ],
        notes: "گرم اور خشک موسم میں زیادہ — آبپاشی بڑھائیں۔",
      ),
      "سفید مکھی": DiseaseInfo(
        pest: "Bemisia tabaci",
        chemicalSprays: [
          SprayProduct("بوپروفیزن", "1 ml/L"),
          SprayProduct("اسپائرومیسی فین", "0.5 ml/L"),
          SprayProduct("فلونیکامڈ", "0.3 g/L"),
        ],
        organicSprays: [
          SprayProduct("نیم آئل", "5 ml/L"),
          SprayProduct("پیلے جال", "10/ایکڑ"),
        ],
        notes: "TYLCV وائرس کیریئر — فوری کنٹرول ضروری ہے۔",
      ),
    },

    // ── SUGARCANE ─────────────────────────────────────────────────────────────
    "sugarcane": {
      "لال سڑاند": DiseaseInfo(
        pest: "Colletotrichum falcatum (فنگس)",
        chemicalSprays: [
          SprayProduct("کاربینڈازم (Bavistin)", "1 g/L"),
          SprayProduct("تھیوفینیٹ میتھائل", "1 g/L"),
        ],
        organicSprays: [
          SprayProduct("Trichoderma viride", "5 g/L"),
          SprayProduct(
            "بیج کو Carbendazim محلول میں ڈبوئیں",
            "1 g/L میں 30 منٹ",
          ),
        ],
        notes: "مزاحم اقسام لگائیں — CO-1148، HSF-240 وغیرہ۔",
      ),
      "تنا چھید کرنے والا": DiseaseInfo(
        pest: "Chilo infuscatellus — شوٹ بورر",
        chemicalSprays: [
          SprayProduct("کلورپائری فاس 5% GR", "10 kg/ایکڑ مٹی میں"),
          SprayProduct("کارٹیپ", "1 g/L"),
          SprayProduct("کلورانٹرانلیپرول", "0.3 ml/L"),
        ],
        organicSprays: [
          SprayProduct("Cotesia flavipes (جیوی کنٹرول)", "مقامی لیب سے"),
          SprayProduct("Bacillus thuringiensis", "1 g/L"),
        ],
        notes: "گنے میں 'ڈیڈ ہارٹ' نظر آئے تو فوری سپرے۔",
      ),
      "روئیں دار تلی (وول اپھیڈ)": DiseaseInfo(
        pest: "Ceratovacuna lanigera — وولی اپھیڈ",
        chemicalSprays: [
          SprayProduct("ڈائی میتھوایٹ", "2 ml/L"),
          SprayProduct("امیڈاکلوپریڈ", "0.5 ml/L"),
          SprayProduct("تھیامیتھوکسم", "0.3 g/L"),
        ],
        organicSprays: [
          SprayProduct("نیم آئل", "5 ml/L"),
          SprayProduct("صابن محلول", "5 g/L"),
        ],
        notes: "پتوں کے نچلے حصے پر سپرے کریں۔",
      ),
      "پوکاہ بوانگ": DiseaseInfo(
        pest: "Fusarium moniliforme (فنگس)",
        chemicalSprays: [
          SprayProduct("کاربینڈازم", "1 g/L"),
          SprayProduct("مینکوزیب", "2.5 g/L"),
        ],
        organicSprays: [SprayProduct("Trichoderma harzianum", "5 g/L")],
        notes: "مون سون میں زیادہ۔ صحت مند بیج استعمال کریں۔",
      ),
    },

    // ── OKRA ─────────────────────────────────────────────────────────────────
    "okra": {
      "بھنڈی کے پتوں کا مڑنا وائرس (YVMV)": DiseaseInfo(
        pest: "Yellow Vein Mosaic Virus (سفید مکھی سے پھیلتا ہے)",
        chemicalSprays: [
          SprayProduct("امیڈاکلوپریڈ (ویکٹر کنٹرول)", "0.5 ml/L"),
          SprayProduct("تھیامیتھوکسم (Actara)", "0.3 g/L"),
        ],
        organicSprays: [
          SprayProduct("نیم آئل", "5 ml/L"),
          SprayProduct("پیلے چپکنے والے جال", "10/ایکڑ"),
        ],
        notes:
            "وائرس کا کوئی علاج نہیں — ویکٹر (سفید مکھی) کو فوری کنٹرول کریں۔ متاثرہ پودے اکھاڑیں۔",
      ),
      "سفیدی (پاؤڈری پھپھوندی)": DiseaseInfo(
        pest: "Erysiphe cichoracearum (فنگس)",
        chemicalSprays: [
          SprayProduct("ہیکساکونازول", "1 ml/L"),
          SprayProduct("مائیکلوبیوٹانل", "0.5 ml/L"),
          SprayProduct("سلفر WP", "3 g/L"),
        ],
        organicSprays: [
          SprayProduct("بیکنگ سوڈا + صابن", "5+2 g/L"),
          SprayProduct("دودھ + پانی 1:9", "100 ml/L"),
        ],
        notes: "خشک اور گرم موسم میں زیادہ۔",
      ),
      "ٹہنی اور پھل کا چھید کرنے والا کیڑا": DiseaseInfo(
        pest: "Earias vittella / E. insulana",
        chemicalSprays: [
          SprayProduct("کلورانٹرانلیپرول (Coragen)", "0.3 ml/L"),
          SprayProduct("ایمامیکٹن بینزویٹ", "0.4 g/L"),
          SprayProduct("اسپینوسیڈ", "0.5 ml/L"),
        ],
        organicSprays: [
          SprayProduct("Bacillus thuringiensis (Bt)", "1 g/L"),
          SprayProduct("نیم آئل", "5 ml/L"),
        ],
        notes: "متاثرہ ٹہنیاں کاٹ کر تلف کریں۔",
      ),
      "سفید مکھی": DiseaseInfo(
        pest: "Bemisia tabaci",
        chemicalSprays: [
          SprayProduct("بوپروفیزن", "1 ml/L"),
          SprayProduct("اسپائرومیسی فین", "0.5 ml/L"),
        ],
        organicSprays: [
          SprayProduct("نیم آئل", "5 ml/L"),
          SprayProduct("پیلے جال", "10/ایکڑ"),
        ],
        notes: "YVMV وائرس کیریئر — تیزی سے کنٹرول ضروری۔",
      ),
      "جیسڈز": DiseaseInfo(
        pest: "Amrasca biguttula — Leafhopper",
        chemicalSprays: [
          SprayProduct("امیڈاکلوپریڈ", "0.5 ml/L"),
          SprayProduct("ڈائی میتھوایٹ", "2 ml/L"),
        ],
        organicSprays: [SprayProduct("نیم آئل", "5 ml/L")],
        notes: "پتوں کا کنارہ پیلا اور مڑنا علامت ہے۔",
      ),
    },

    // ── MUSTARD ──────────────────────────────────────────────────────────────
    "mustard": {
      "الٹرنیریا جھولس": DiseaseInfo(
        pest: "Alternaria brassicae (فنگس)",
        chemicalSprays: [
          SprayProduct("مینکوزیب", "2.5 g/L"),
          SprayProduct("کلوروتھیلونل", "2 ml/L"),
          SprayProduct("بوسکالڈ", "0.5 g/L"),
        ],
        organicSprays: [
          SprayProduct("بیکنگ سوڈا", "5 g/L"),
          SprayProduct("نیم آئل", "5 ml/L"),
        ],
        notes: "پھول آنے کے وقت سب سے زیادہ خطرہ۔",
      ),
      "سفید زنگ": DiseaseInfo(
        pest: "Albugo candida (فنگس)",
        chemicalSprays: [
          SprayProduct("میٹالیکسل + مینکوزیب", "2.5 g/L"),
          SprayProduct("فوسیٹائل الومینیم", "2 g/L"),
        ],
        organicSprays: [SprayProduct("کاپر آکسی کلورائیڈ", "3 g/L")],
        notes: "نمی میں تیز پھیلتا ہے — بارش کے فوراً بعد سپرے۔",
      ),
      "تلی (اپھیڈ)": DiseaseInfo(
        pest: "Lipaphis erysimi — سرسوں تلی",
        chemicalSprays: [
          SprayProduct("ڈائی میتھوایٹ", "2 ml/L"),
          SprayProduct("امیڈاکلوپریڈ", "0.5 ml/L"),
          SprayProduct("تھیامیتھوکسم", "0.3 g/L"),
        ],
        organicSprays: [
          SprayProduct("نیم آئل", "5 ml/L"),
          SprayProduct("صابن محلول", "5 g/L"),
          SprayProduct("لہسن عرق", "10 ml/L"),
        ],
        notes: "پھول آنے سے پہلے کنٹرول ضروری — شہد کی مکھیاں متاثر نہ ہوں۔",
      ),
      "پیلا موزیک وائرس": DiseaseInfo(
        pest: "Turnip Mosaic Virus (تلی سے پھیلتا ہے)",
        chemicalSprays: [
          SprayProduct("امیڈاکلوپریڈ (ویکٹر کنٹرول)", "0.5 ml/L"),
        ],
        organicSprays: [
          SprayProduct("نیم آئل", "5 ml/L"),
          SprayProduct("پیلے جال", "10/ایکڑ"),
        ],
        notes: "متاثرہ پودے فوری اکھاڑیں — وائرس کا کوئی علاج نہیں۔",
      ),
    },

    // ── LEMON ────────────────────────────────────────────────────────────────
    "lemon": {
      "لیموں کا کینکر": DiseaseInfo(
        pest: "Xanthomonas axonopodis pv. citri (بیکٹیریا)",
        chemicalSprays: [
          SprayProduct("کاپر ہائیڈروکسائیڈ (Kocide)", "2 g/L"),
          SprayProduct("کاپر آکسی کلورائیڈ", "3 g/L"),
          SprayProduct("سٹریپٹومائسن سلفیٹ", "200 ppm"),
        ],
        organicSprays: [
          SprayProduct("بورڈو مکسچر 1%", "10 g CuSO4 + 10 g چونا/L"),
        ],
        notes: "نئی ٹہنیاں نکلتے وقت سپرے — 15 دن کا وقفہ رکھیں۔",
      ),
      "لیف مائنر": DiseaseInfo(
        pest: "Phyllocnistis citrella — سٹرس لیف مائنر",
        chemicalSprays: [
          SprayProduct("ابامیکٹن (Vertimec)", "0.5 ml/L"),
          SprayProduct("اسپینوسیڈ", "0.5 ml/L"),
          SprayProduct("امیڈاکلوپریڈ", "0.5 ml/L"),
        ],
        organicSprays: [SprayProduct("نیم آئل", "5 ml/L")],
        notes: "نئی نرم ٹہنیاں نکلتے وقت حملہ زیادہ — 10 دن کے وقفے سے سپرے۔",
      ),
      "گالی مائیج": DiseaseInfo(
        pest: "Eriophyes sheldoni — سٹرس بڈ مائٹ",
        chemicalSprays: [
          SprayProduct("ابامیکٹن", "0.5 ml/L"),
          SprayProduct("فینپائروکسیمیٹ", "0.75 ml/L"),
          SprayProduct("گندھک پاؤڈر", "3 g/L"),
        ],
        organicSprays: [
          SprayProduct("گندھک WP", "3 g/L"),
          SprayProduct("نیم آئل", "5 ml/L"),
        ],
        notes: "نئی ٹہنیوں اور پھل پر بڑھتا ہے — گرم موسم میں زیادہ۔",
      ),
      "سٹرس سائلا": DiseaseInfo(
        pest: "Diaphorina citri — ایشین سٹرس سائلڈ",
        chemicalSprays: [
          SprayProduct("امیڈاکلوپریڈ", "0.5 ml/L"),
          SprayProduct("تھیامیتھوکسم", "0.3 g/L"),
          SprayProduct("لیمبڈا سائی ہیلوتھرن", "1 ml/L"),
        ],
        organicSprays: [
          SprayProduct("نیم آئل", "5 ml/L"),
          SprayProduct("صابن محلول", "5 g/L"),
        ],
        notes: "Citrus Greening بیماری کا کیریئر ہے — فوری کنٹرول ضروری۔",
      ),
      "میلانوز": DiseaseInfo(
        pest: "Diaporthe citri (فنگس)",
        chemicalSprays: [
          SprayProduct("کاپر آکسی کلورائیڈ", "3 g/L"),
          SprayProduct("مینکوزیب", "2.5 g/L"),
          SprayProduct("کاپر ہائیڈروکسائیڈ", "2 g/L"),
        ],
        organicSprays: [SprayProduct("بورڈو مکسچر 1%", "10 g/L")],
        notes: "مردہ ٹہنیاں فوری کاٹیں — وہی انفیکشن کا ذریعہ ہیں۔",
      ),
    },

    // ── PEAS ─────────────────────────────────────────────────────────────────
    "peas": {
      "اسکوچائٹا جھولس": DiseaseInfo(
        pest: "Ascochyta pisi (فنگس)",
        chemicalSprays: [
          SprayProduct("مینکوزیب", "2.5 g/L"),
          SprayProduct("کلوروتھیلونل", "2 ml/L"),
          SprayProduct("ایزوکسی اسٹروبن", "1 ml/L"),
        ],
        organicSprays: [
          SprayProduct("بیکنگ سوڈا", "5 g/L"),
          SprayProduct("نیم آئل", "5 ml/L"),
        ],
        notes: "مزاحم اقسام لگائیں۔ بیج کا علاج ضروری ہے۔",
      ),
      "سفیدی (پاؤڈری پھپھوندی)": DiseaseInfo(
        pest: "Erysiphe pisi (فنگس)",
        chemicalSprays: [
          SprayProduct("ہیکساکونازول", "1 ml/L"),
          SprayProduct("ٹرائیڈیمورف", "0.5 ml/L"),
          SprayProduct("سلفر WP", "3 g/L"),
        ],
        organicSprays: [
          SprayProduct("بیکنگ سوڈا + صابن", "5+2 g/L"),
          SprayProduct("دودھ + پانی 1:9", "100 ml/L"),
        ],
        notes: "خشک موسم میں زیادہ۔ بیماری نظر آتے ہی سپرے۔",
      ),
      "مٹر کا تلا (اپھیڈ)": DiseaseInfo(
        pest: "Acyrthosiphon pisum — Pea Aphid",
        chemicalSprays: [
          SprayProduct("ڈائی میتھوایٹ", "2 ml/L"),
          SprayProduct("امیڈاکلوپریڈ", "0.5 ml/L"),
        ],
        organicSprays: [
          SprayProduct("نیم آئل", "5 ml/L"),
          SprayProduct("صابن محلول", "5 g/L"),
        ],
        notes: "وائرس پھیلانے سے پہلے کنٹرول کریں۔",
      ),
      "جڑوں کی سڑاند": DiseaseInfo(
        pest: "Fusarium spp. / Pythium spp. (فنگس)",
        chemicalSprays: [
          SprayProduct("کاربینڈازم بیج علاج", "2 g/kg بیج"),
          SprayProduct("میٹالیکسل (مٹی میں)", "1 g/L"),
        ],
        organicSprays: [
          SprayProduct("Trichoderma viride", "5 g/L مٹی میں"),
          SprayProduct("نیم کیک", "40 kg/ایکڑ"),
        ],
        notes: "نکاس بہتر کریں۔ گہری بوائی نہ کریں۔",
      ),
    },

    // ── GARLIC ───────────────────────────────────────────────────────────────
    "garlic": {
      "سفید سڑاند": DiseaseInfo(
        pest: "Sclerotium cepivorum (فنگس)",
        chemicalSprays: [
          SprayProduct("ٹیبوکونازول", "1 ml/L"),
          SprayProduct("فلوڈیوکسونل + میٹالیکسل (Celest XL)", "بیج علاج"),
        ],
        organicSprays: [
          SprayProduct("Trichoderma harzianum", "5 g/L"),
          SprayProduct("نیم کیک", "40 kg/ایکڑ"),
        ],
        notes: "8+ سال مٹی میں رہتا ہے — صاف بیج لگائیں۔",
      ),
      "لہسن کا زنگ": DiseaseInfo(
        pest: "Puccinia allii (فنگس)",
        chemicalSprays: [
          SprayProduct("مینکوزیب", "2.5 g/L"),
          SprayProduct("ٹیبوکونازول", "0.5 ml/L"),
        ],
        organicSprays: [SprayProduct("بیکنگ سوڈا", "5 g/L")],
        notes: "ٹھنڈے اور نمی موسم میں زیادہ خطرہ۔",
      ),
      "تھرپس": DiseaseInfo(
        pest: "Thrips tabaci",
        chemicalSprays: [
          SprayProduct("اسپینوسیڈ", "0.5 ml/L"),
          SprayProduct("ابامیکٹن", "0.5 ml/L"),
        ],
        organicSprays: [
          SprayProduct("نیم آئل", "5 ml/L"),
          SprayProduct("نیلے جال", "15/ایکڑ"),
        ],
        notes: "خشک موسم میں زیادہ — آبپاشی سے مدد ملتی ہے۔",
      ),
      "جامنی دھبے": DiseaseInfo(
        pest: "Alternaria porri (فنگس)",
        chemicalSprays: [
          SprayProduct("مینکوزیب", "2.5 g/L"),
          SprayProduct("ایزوکسی اسٹروبن", "1 ml/L"),
        ],
        organicSprays: [SprayProduct("نیم آئل", "5 ml/L")],
        notes: "نمی کم رکھیں — ڈرپ آبپاشی بہتر ہے۔",
      ),
    },

    // ── SPINACH ──────────────────────────────────────────────────────────────
    "spinach": {
      "نیچی پھپھوندی": DiseaseInfo(
        pest: "Peronospora farinosa (فنگس)",
        chemicalSprays: [
          SprayProduct("میٹالیکسل + مینکوزیب", "2.5 g/L"),
          SprayProduct("فوسیٹائل الومینیم", "2 g/L"),
        ],
        organicSprays: [
          SprayProduct("کاپر آکسی کلورائیڈ", "3 g/L"),
          SprayProduct("Bacillus subtilis", "4 ml/L"),
        ],
        notes: "ٹھنڈا نمی موسم خطرناک — 7 دن کے وقفے سے سپرے۔",
      ),
      "سفید زنگ": DiseaseInfo(
        pest: "Albugo occidentalis (فنگس)",
        chemicalSprays: [SprayProduct("میٹالیکسل + مینکوزیب", "2.5 g/L")],
        organicSprays: [SprayProduct("کاپر آکسی کلورائیڈ", "3 g/L")],
        notes: "پتوں کے نیچے سفید دھبے علامت — بارش میں تیز پھیلتا ہے۔",
      ),
      "تلی": DiseaseInfo(
        pest: "Myzus persicae / Aphis fabae",
        chemicalSprays: [
          SprayProduct("ڈائی میتھوایٹ", "2 ml/L"),
          SprayProduct("امیڈاکلوپریڈ", "0.5 ml/L"),
        ],
        organicSprays: [
          SprayProduct("نیم آئل", "5 ml/L"),
          SprayProduct("صابن محلول", "5 g/L"),
        ],
        notes:
            "کٹائی سے 7 دن پہلے سپرے بند — PHI (pre-harvest interval) ضضروری۔",
      ),
    },

    // ── EGGPLANT ─────────────────────────────────────────────────────────────
    "eggplant": {
      "تنا اور پھل چھید کرنے والا": DiseaseInfo(
        pest: "Leucinodes orbonalis — Brinjal Shoot & Fruit Borer",
        chemicalSprays: [
          SprayProduct("کلورانٹرانلیپرول (Coragen)", "0.3 ml/L"),
          SprayProduct("ایمامیکٹن بینزویٹ", "0.4 g/L"),
          SprayProduct("اسپینوسیڈ", "0.5 ml/L"),
        ],
        organicSprays: [
          SprayProduct("Bacillus thuringiensis (Bt)", "1 g/L"),
          SprayProduct("نیم آئل", "5 ml/L"),
        ],
        notes: "پھل چھیدنے سے پہلے روکنا ضروری — ہفتہ وار جانچ کریں۔",
      ),
      "بیکٹیریائی مرجھاؤ": DiseaseInfo(
        pest: "Ralstonia solanacearum",
        chemicalSprays: [
          SprayProduct("کاپر آکسی کلورائیڈ", "3 g/L"),
          SprayProduct("کاپر ہائیڈروکسائیڈ", "2 g/L"),
        ],
        organicSprays: [
          SprayProduct("Pseudomonas fluorescens", "10 g/L"),
          SprayProduct("Trichoderma harzianum", "5 g/L"),
        ],
        notes: "مٹی میں رہتا ہے — فصل گردش 3 سال ضروری ہے۔",
      ),
      "فوموپسس جھولس": DiseaseInfo(
        pest: "Phomopsis vexans (فنگس)",
        chemicalSprays: [
          SprayProduct("مینکوزیب", "2.5 g/L"),
          SprayProduct("کاربینڈازم", "1 g/L"),
        ],
        organicSprays: [
          SprayProduct("نیم آئل", "5 ml/L"),
          SprayProduct("Trichoderma viride", "5 g/L"),
        ],
        notes: "بیج کا علاج اور صاف پودے لگائیں۔",
      ),
    },

    // ── CUCUMBER ─────────────────────────────────────────────────────────────
    "cucumber": {
      "نیچی پھپھوندی": DiseaseInfo(
        pest: "Pseudoperonospora cubensis (فنگس)",
        chemicalSprays: [
          SprayProduct("میٹالیکسل + مینکوزیب", "2.5 g/L"),
          SprayProduct("آئی پروویلیکارب + پروپینب", "2 g/L"),
          SprayProduct("ڈائمیتھومورف", "1 g/L"),
        ],
        organicSprays: [
          SprayProduct("کاپر آکسی کلورائیڈ", "3 g/L"),
          SprayProduct("Bacillus subtilis", "4 ml/L"),
        ],
        notes: "نمی اور ٹھنڈا موسم بہت خطرناک — 5-7 دن کے وقفے سے سپرے۔",
      ),
      "سفیدی (پاؤڈری پھپھوندی)": DiseaseInfo(
        pest: "Podosphaera xanthii (فنگس)",
        chemicalSprays: [
          SprayProduct("ہیکساکونازول", "1 ml/L"),
          SprayProduct("مائیکلوبیوٹانل", "0.5 ml/L"),
          SprayProduct("سلفر WP", "3 g/L"),
        ],
        organicSprays: [
          SprayProduct("بیکنگ سوڈا + صابن", "5+2 g/L"),
          SprayProduct("دودھ 10%", "100 ml/L"),
        ],
        notes: "گرم خشک موسم میں زیادہ۔",
      ),
      "کدو کا برنگ": DiseaseInfo(
        pest: "Aulacophora foveicollis — Red Pumpkin Beetle",
        chemicalSprays: [
          SprayProduct("کلورپائری فاس", "2 ml/L"),
          SprayProduct("لیمبڈا سائی ہیلوتھرن", "1 ml/L"),
          SprayProduct("کارٹیپ", "1 g/L"),
        ],
        organicSprays: [
          SprayProduct("لکڑی کی راکھ (پتوں پر)", "چھڑکیں"),
          SprayProduct("نیم آئل", "5 ml/L"),
        ],
        notes: "صبح سویرے دستی جمع کریں — پیلے برنگ نظر آئیں تو فوری سپرے۔",
      ),
      "بیکٹیریائی مرجھاؤ": DiseaseInfo(
        pest: "Erwinia tracheiphila (striped cucumber beetle سے پھیلتا ہے)",
        chemicalSprays: [
          SprayProduct("کاپر آکسی کلورائیڈ", "3 g/L"),
          SprayProduct("اسٹریپٹومائسن", "200 ppm"),
        ],
        organicSprays: [SprayProduct("Pseudomonas fluorescens", "10 g/L")],
        notes: "کیڑے (beetle) کنٹرول کریں جو بیکٹیریا پھیلاتے ہیں۔",
      ),
    },

    // ── BARLEY ───────────────────────────────────────────────────────────────
    "barley": {
      "جلن (نیٹ بلاچ)": DiseaseInfo(
        pest: "Pyrenophora teres (فنگس)",
        chemicalSprays: [
          SprayProduct("پروپیکونازول", "0.5 ml/L"),
          SprayProduct("ٹیبوکونازول", "0.5 ml/L"),
          SprayProduct("ایزوکسی اسٹروبن", "1 ml/L"),
        ],
        organicSprays: [SprayProduct("Trichoderma viride", "5 g/L")],
        notes: "بیج کا علاج کریں اور مزاحم اقسام استعمال کریں۔",
      ),
      "سفیدی (پاؤڈری پھپھوندی)": DiseaseInfo(
        pest: "Blumeria graminis f. sp. hordei (فنگس)",
        chemicalSprays: [
          SprayProduct("ہیکساکونازول", "1 ml/L"),
          SprayProduct("پروپیکونازول", "0.5 ml/L"),
          SprayProduct("سلفر WP", "3 g/L"),
        ],
        organicSprays: [SprayProduct("بیکنگ سوڈا + صابن", "5+2 g/L")],
        notes: "زیادہ نائٹروجن سے بیماری بڑھتی ہے — متوازن کھاد دیں۔",
      ),
      "پتوں کا زنگ": DiseaseInfo(
        pest: "Puccinia hordei (فنگس)",
        chemicalSprays: [
          SprayProduct("پروپیکونازول", "0.5 ml/L"),
          SprayProduct("ٹیبوکونازول", "0.5 ml/L"),
        ],
        organicSprays: [SprayProduct("نیم آئل", "5 ml/L")],
        notes: "پتوں پر نارنجی دھبے علامت — فوری سپرے کریں۔",
      ),
    },

    // ── PUMPKIN ──────────────────────────────────────────────────────────────
    "pumpkin": {
      "سفیدی (پاؤڈری پھپھوندی)": DiseaseInfo(
        pest: "Erysiphe cichoracearum (فنگس)",
        chemicalSprays: [
          SprayProduct("ہیکساکونازول", "1 ml/L"),
          SprayProduct("مائیکلوبیوٹانل", "0.5 ml/L"),
          SprayProduct("سلفر WP", "3 g/L"),
        ],
        organicSprays: [
          SprayProduct("بیکنگ سوڈا + صابن", "5+2 g/L"),
          SprayProduct("دودھ 10%", "100 ml/L"),
        ],
        notes: "گرم خشک موسم میں زیادہ۔",
      ),
      "کدو کا برنگ": DiseaseInfo(
        pest: "Aulacophora foveicollis — Red Pumpkin Beetle",
        chemicalSprays: [
          SprayProduct("کلورپائری فاس", "2 ml/L"),
          SprayProduct("لیمبڈا سائی ہیلوتھرن", "1 ml/L"),
        ],
        organicSprays: [
          SprayProduct("لکڑی کی راکھ", "چھڑکیں"),
          SprayProduct("نیم آئل", "5 ml/L"),
        ],
        notes: "پودے چھوٹے ہوں تو زیادہ نقصان — ابتدا میں ڈھانپیں۔",
      ),
      "نیچی پھپھوندی": DiseaseInfo(
        pest: "Pseudoperonospora cubensis (فنگس)",
        chemicalSprays: [
          SprayProduct("میٹالیکسل + مینکوزیب", "2.5 g/L"),
          SprayProduct("ڈائمیتھومورف", "1 g/L"),
        ],
        organicSprays: [SprayProduct("کاپر آکسی کلورائیڈ", "3 g/L")],
        notes: "نمی اور ٹھنڈے موسم میں 7 دن کے وقفے سے سپرے۔",
      ),
    },

    // ── CARROT ───────────────────────────────────────────────────────────────
    "carrot": {
      "الٹرنیریا پتوں کی جھولس": DiseaseInfo(
        pest: "Alternaria dauci (فنگس)",
        chemicalSprays: [
          SprayProduct("مینکوزیب", "2.5 g/L"),
          SprayProduct("کلوروتھیلونل", "2 ml/L"),
          SprayProduct("ایزوکسی اسٹروبن", "1 ml/L"),
        ],
        organicSprays: [
          SprayProduct("بیکنگ سوڈا", "5 g/L"),
          SprayProduct("نیم آئل", "5 ml/L"),
        ],
        notes: "بیج کا علاج کریں اور فصل گردش اپنائیں۔",
      ),
      "کالی سڑاند": DiseaseInfo(
        pest: "Alternaria radicina (فنگس)",
        chemicalSprays: [
          SprayProduct("تھیرام بیج علاج", "3 g/kg"),
          SprayProduct("کاربینڈازم", "1 g/L"),
        ],
        organicSprays: [SprayProduct("Trichoderma viride", "5 g/L")],
        notes: "ذخیرہ کرتے وقت خشک اور ٹھنڈی جگہ رکھیں۔",
      ),
    },

    // ── MILLET ───────────────────────────────────────────────────────────────
    "millet": {
      "نیچی پھپھوندی": DiseaseInfo(
        pest: "Sclerospora graminicola (فنگس)",
        chemicalSprays: [
          SprayProduct("میٹالیکسل بیج علاج (Apron Star)", "3 g/kg بیج"),
          SprayProduct("ریڈومل MZ", "2.5 g/L"),
        ],
        organicSprays: [SprayProduct("Trichoderma viride بیج علاج", "5 g/kg")],
        notes: "بیج کا علاج سب سے مؤثر روک تھام ہے۔",
      ),
      "تانا چھید کرنے والا": DiseaseInfo(
        pest: "Coniesta ignefusalis — باجرہ تانا چھیدک",
        chemicalSprays: [
          SprayProduct("کلورپائری فاس", "2 ml/L"),
          SprayProduct("کارٹیپ", "1 g/L"),
        ],
        organicSprays: [
          SprayProduct("Bacillus thuringiensis (Bt)", "1 g/L"),
          SprayProduct("نیم آئل", "5 ml/L"),
        ],
        notes: "ڈیڈ ہارٹ نظر آتے ہی سپرے کریں۔",
      ),
    },

    // ── SUNFLOWER ────────────────────────────────────────────────────────────
    "sunflower": {
      "زنگ": DiseaseInfo(
        pest: "Puccinia helianthi (فنگس)",
        chemicalSprays: [
          SprayProduct("پروپیکونازول", "0.5 ml/L"),
          SprayProduct("ٹیبوکونازول", "0.5 ml/L"),
          SprayProduct("ٹرائی فلوکسی اسٹروبن", "0.3 ml/L"),
        ],
        organicSprays: [SprayProduct("بیکنگ سوڈا", "5 g/L")],
        notes: "نم گرم موسم میں 10-14 دن کے وقفے سے سپرے۔",
      ),
      "سکلیروٹینیا سر کی سڑاند": DiseaseInfo(
        pest: "Sclerotinia sclerotiorum (فنگس)",
        chemicalSprays: [
          SprayProduct("بوسکالڈ (Cantus)", "0.5 g/L"),
          SprayProduct("آئی پروڈیون (Rovral)", "1.5 g/L"),
        ],
        organicSprays: [
          SprayProduct("Coniothyrium minitans (جیوی)", "مقامی لیب سے"),
          SprayProduct("Trichoderma harzianum", "5 g/L"),
        ],
        notes: "پھول آنے پر سپرے کریں — نمی میں زیادہ خطرہ۔",
      ),
    },

    // ── CABBAGE ──────────────────────────────────────────────────────────────
    "cabbage": {
      "کالی سڑاند": DiseaseInfo(
        pest: "Xanthomonas campestris pv. campestris (بیکٹیریا)",
        chemicalSprays: [
          SprayProduct("کاپر آکسی کلورائیڈ", "3 g/L"),
          SprayProduct("کاپر ہائیڈروکسائیڈ", "2 g/L"),
          SprayProduct("اسٹریپٹومائسن", "200 ppm"),
        ],
        organicSprays: [SprayProduct("بورڈو مکسچر 1%", "10 g/L")],
        notes: "صاف بیج استعمال کریں۔ کیڑے (تھرپس) جو پھیلاتے ہیں کنٹرول کریں۔",
      ),
      "ہیرے کی پشت کا کیڑا": DiseaseInfo(
        pest: "Plutella xylostella — Diamond Back Moth",
        chemicalSprays: [
          SprayProduct("اسپینوسیڈ (Tracer)", "0.5 ml/L"),
          SprayProduct("کلورانٹرانلیپرول", "0.3 ml/L"),
          SprayProduct("ایمامیکٹن بینزویٹ", "0.4 g/L"),
        ],
        organicSprays: [
          SprayProduct("Bacillus thuringiensis var. kurstaki (Bt)", "1 g/L"),
          SprayProduct("نیم آئل", "5 ml/L"),
        ],
        notes: "دوائیں rotate کریں — resistance بہت تیز پیدا ہوتی ہے۔",
      ),
      "گوبھی کی تتلی": DiseaseInfo(
        pest: "Pieris brassicae — Large White Butterfly",
        chemicalSprays: [
          SprayProduct("کلورپائری فاس", "2 ml/L"),
          SprayProduct("لیمبڈا سائی ہیلوتھرن", "1 ml/L"),
        ],
        organicSprays: [
          SprayProduct("Bacillus thuringiensis (Bt)", "1 g/L"),
          SprayProduct("نیم آئل", "5 ml/L"),
        ],
        notes: "انڈے اور چھوٹے لاروا دستی ہٹائیں۔",
      ),
    },

    // ── CAULIFLOWER ──────────────────────────────────────────────────────────
    "cauliflower": {
      "الٹرنیریا جھولس": DiseaseInfo(
        pest: "Alternaria brassicicola (فنگس)",
        chemicalSprays: [
          SprayProduct("مینکوزیب", "2.5 g/L"),
          SprayProduct("کلوروتھیلونل", "2 ml/L"),
          SprayProduct("ایزوکسی اسٹروبن", "1 ml/L"),
        ],
        organicSprays: [
          SprayProduct("بیکنگ سوڈا + صابن", "5+2 g/L"),
          SprayProduct("نیم آئل", "5 ml/L"),
        ],
        notes: "نمی میں تیز پھیلتی ہے — 10 دن کے وقفے سے سپرے۔",
      ),
      "ہیرے کی پشت کا کیڑا": DiseaseInfo(
        pest: "Plutella xylostella",
        chemicalSprays: [
          SprayProduct("اسپینوسیڈ", "0.5 ml/L"),
          SprayProduct("کلورانٹرانلیپرول", "0.3 ml/L"),
          SprayProduct("ایمامیکٹن بینزویٹ", "0.4 g/L"),
        ],
        organicSprays: [
          SprayProduct("Bt", "1 g/L"),
          SprayProduct("نیم آئل", "5 ml/L"),
        ],
        notes: "resistance کا خطرہ — مختلف کیمیائی گروپ rotate کریں۔",
      ),
      "تلی": DiseaseInfo(
        pest: "Brevicoryne brassicae — Cabbage Aphid",
        chemicalSprays: [
          SprayProduct("ڈائی میتھوایٹ", "2 ml/L"),
          SprayProduct("امیڈاکلوپریڈ", "0.5 ml/L"),
        ],
        organicSprays: [
          SprayProduct("نیم آئل", "5 ml/L"),
          SprayProduct("صابن محلول", "5 g/L"),
        ],
        notes: "پھول بننے سے پہلے کنٹرول کریں۔",
      ),
    },

    // ── GINGER ───────────────────────────────────────────────────────────────
    "ginger": {
      "نرم سڑاند (رائزوم روٹ)": DiseaseInfo(
        pest: "Pythium aphanidermatum (فنگس/اوومائسیٹ)",
        chemicalSprays: [
          SprayProduct("میٹالیکسل + مینکوزیب", "2.5 g/L"),
          SprayProduct("فوسیٹائل الومینیم", "2 g/L"),
        ],
        organicSprays: [
          SprayProduct("Trichoderma harzianum", "5 g/L"),
          SprayProduct("نیم کیک", "40 kg/ایکڑ مٹی میں"),
        ],
        notes: "پانی بھرنے نہ دیں — raised beds پر لگائیں۔",
      ),
      "بیکٹیریائی مرجھاؤ": DiseaseInfo(
        pest: "Ralstonia solanacearum (بیکٹیریا)",
        chemicalSprays: [
          SprayProduct("کاپر آکسی کلورائیڈ", "3 g/L"),
          SprayProduct("کاپر ہائیڈروکسائیڈ", "2 g/L"),
        ],
        organicSprays: [SprayProduct("Pseudomonas fluorescens", "10 g/L")],
        notes: "متاثرہ پودے فوری اکھاڑ کر جلائیں — مٹی میں رہتا ہے۔",
      ),
      "ٹہنی چھید کرنے والا": DiseaseInfo(
        pest: "Conogethes punctiferalis — Shoot Borer",
        chemicalSprays: [
          SprayProduct("کلورانٹرانلیپرول", "0.3 ml/L"),
          SprayProduct("کارٹیپ", "1 g/L"),
        ],
        organicSprays: [
          SprayProduct("Bacillus thuringiensis (Bt)", "1 g/L"),
          SprayProduct("نیم آئل", "5 ml/L"),
        ],
        notes: "مردہ ٹہنیاں نظر آئیں تو فوری کاٹیں اور سپرے کریں۔",
      ),
    },

    // ── RADISH ───────────────────────────────────────────────────────────────
    "radish": {
      "الٹرنیریا جھولس": DiseaseInfo(
        pest: "Alternaria brassicae (فنگس)",
        chemicalSprays: [
          SprayProduct("مینکوزیب", "2.5 g/L"),
          SprayProduct("کلوروتھیلونل", "2 ml/L"),
        ],
        organicSprays: [
          SprayProduct("بیکنگ سوڈا", "5 g/L"),
          SprayProduct("نیم آئل", "5 ml/L"),
        ],
        notes: "10 دن کے وقفے سے سپرے کریں۔",
      ),
      "پسو برنگ (فلیا بیٹل)": DiseaseInfo(
        pest: "Phyllotreta spp. — Flea Beetles",
        chemicalSprays: [
          SprayProduct("لیمبڈا سائی ہیلوتھرن", "1 ml/L"),
          SprayProduct("کلورپائری فاس", "2 ml/L"),
        ],
        organicSprays: [
          SprayProduct("لکڑی کی راکھ (پتوں پر)", "چھڑکیں"),
          SprayProduct("نیم آئل", "5 ml/L"),
          SprayProduct("ڈی اٹومیشیس ارتھ", "50 g/L"),
        ],
        notes: "چھوٹے سوراخ پتوں پر علامت ہے — ابتدا میں روکیں۔",
      ),
    },

    // ── ZUCCHINI ─────────────────────────────────────────────────────────────
    "zucchini": {
      "سفیدی (پاؤڈری پھپھوندی)": DiseaseInfo(
        pest: "Podosphaera xanthii (فنگس)",
        chemicalSprays: [
          SprayProduct("ہیکساکونازول", "1 ml/L"),
          SprayProduct("مائیکلوبیوٹانل", "0.5 ml/L"),
          SprayProduct("سلفر WP", "3 g/L"),
        ],
        organicSprays: [
          SprayProduct("بیکنگ سوڈا + صابن", "5+2 g/L"),
          SprayProduct("دودھ 10%", "100 ml/L"),
        ],
        notes: "گرم خشک موسم میں زیادہ — 7 دن کے وقفے سے سپرے۔",
      ),
      "نیچی پھپھوندی": DiseaseInfo(
        pest: "Pseudoperonospora cubensis (فنگس)",
        chemicalSprays: [
          SprayProduct("میٹالیکسل + مینکوزیب", "2.5 g/L"),
          SprayProduct("ڈائمیتھومورف", "1 g/L"),
        ],
        organicSprays: [SprayProduct("کاپر آکسی کلورائیڈ", "3 g/L")],
        notes: "ٹھنڈا نمی موسم خطرناک۔",
      ),
      "کدو کا برنگ": DiseaseInfo(
        pest: "Aulacophora foveicollis",
        chemicalSprays: [
          SprayProduct("کلورپائری فاس", "2 ml/L"),
          SprayProduct("لیمبڈا سائی ہیلوتھرن", "1 ml/L"),
        ],
        organicSprays: [
          SprayProduct("لکڑی کی راکھ", "چھڑکیں"),
          SprayProduct("نیم آئل", "5 ml/L"),
        ],
        notes: "پودے چھوٹے ہوں تو نمو کپڑے سے ڈھانپیں۔",
      ),
    },
  };

  // ── Base Problems ──────────────────────────────────────────────────────────
  final List<String> _baseProblems = [
    "عام صحت",
    "کیڑوں کا حملہ",
    "بیماری کی علامات",
    "غذائیت کی کمی",
    "پانی کی کمی / زیادتی",
    "جنگلی پودوں کا مسئلہ",
    "کم پیداوار",
    "موسمی نقصان",
    "مٹی کا مسئلہ",
    "فنگل انفیکشن",
    "اپنا مسئلہ لکھیں",
  ];

  // ── Crop-specific problems list ────────────────────────────────────────────
  final Map<String, List<String>> _cropSpecificProblems = {
    "wheat": [
      "پتوں کا زنگ",
      "تنا زنگ",
      "دھاری دار زنگ",
      "سفیدی (پاؤڈری پھپھوندی)",
      "کانگ (لوز سمٹ)",
      "کرنل بنٹ",
      "سیپٹوریا پتوں کے دھبے",
      "فیوزیریم ہیڈ بلائٹ",
      "تلی (اپھیڈ)",
      "دیمک",
      "گندم کا جیسڈ",
    ],
    "rice": [
      "پتوں کی جھولس (بلاسٹ)",
      "بیکٹیریائی پتوں کی جھولس",
      "میان جھولس",
      "بھورے دھبے",
      "تانا چھید کرنے والا کیڑا",
      "پتوں کو مروڑنے والا کیڑا",
      "گردن جھولس",
      "جھوٹی سمٹ",
      "بھورا پودا مچھر",
      "پانی کی کمی کا تناؤ",
    ],
    "maize": [
      "شمالی مکئی کی پتی جھولس",
      "جنوبی مکئی کی پتی جھولس",
      "مکئی کا زنگ",
      "تانا چھید کرنے والا",
      "خزاں فوجی کیڑا",
      "فوجی کیڑا",
      "تار کا دھبہ",
      "ڈنٹھل کی سڑاند",
      "بالوں کی سڑاند",
      "نیچی پھپھوندی",
    ],
    "cotton": [
      "بولی چھید کرنے والا کیڑا (امریکن سنڈی)",
      "سفید مکھی",
      "تلی (اپھیڈ)",
      "پتوں کا مڑنا وائرس (CLCV)",
      "جڑوں کی سڑاند (ورٹیسیلیم)",
      "نشانے کا دھبہ",
      "اریولیٹ پھپھوندی",
      "ریڈ کپاس بگ",
      "میلی بگ",
      "سرمئی مرجھاؤ",
    ],
    "sugarcane": [
      "لال سڑاند",
      "تنا چھید کرنے والا",
      "اوپری تنا چھید کرنے والا",
      "روئیں دار تلی (وول اپھیڈ)",
      "سمٹ بیماری",
      "پوکاہ بوانگ",
      "انناس کی بیماری",
      "پائروگرافی",
      "گنے کا پیر پلگ",
    ],
    "potato": [
      "آخری جھولس (لیٹ بلائٹ)",
      "ابتدائی جھولس (ارلی بلائٹ)",
      "تلی (اپھیڈ)",
      "عام کھجلی",
      "کالے پاؤں",
      "تند کی سڑاند",
      "وائرس Y",
      "لیف رول وائرس",
      "کولوراڈو بیٹل",
      "آلو کا کیڑا",
    ],
    "tomato": [
      "آخری جھولس",
      "ابتدائی جھولس",
      "پھل چھید کرنے والا",
      "پتوں کا مڑنا وائرس (ToLCV)",
      "سفیدی (پاؤڈری پھپھوندی)",
      "اینتھریکنوز",
      "پھل کے سرے کی سڑاند",
      "بیکٹیریائی مرجھاؤ",
      "سفید مکھی",
      "تھرپس",
      "ذرات (مائٹس)",
    ],
    "onion": [
      "جامنی دھبے",
      "تھرپس",
      "نیچی پھپھوندی",
      "سفید سڑاند",
      "گردن کی سڑاند",
      "کالا پھپھوند",
      "بیسل سڑاند",
      "پتوں کا جھلسنا",
      "اونین فلائی",
    ],
    "chili": [
      "اینتھریکنوز (پھل سڑنا)",
      "بیکٹیریائی مرجھاؤ",
      "پتوں کا مڑنا وائرس",
      "سفیدی (پاؤڈری پھپھوندی)",
      "تھرپس",
      "سرخ ذرات",
      "سفید مکھی",
      "پتوں کے دھبے",
      "جڑوں کی سڑاند",
    ],
    "garlic": [
      "سفید سڑاند",
      "لہسن کا زنگ",
      "جامنی دھبے",
      "فیوزیریم بیسل سڑاند",
      "ذخیرہ سڑاند",
      "تھرپس",
      "پتوں کا پیلاپن",
    ],
    "mustard": [
      "الٹرنیریا جھولس",
      "سفید زنگ",
      "نیچی پھپھوندی",
      "سکلیروٹینیا تنا سڑاند",
      "تلی (اپھیڈ)",
      "آرا مکھی",
      "پیلا موزیک وائرس",
    ],
    "sunflower": [
      "زنگ",
      "سکلیروٹینیا سر کی سڑاند",
      "الٹرنیریا پتوں کے دھبے",
      "فوموپسس تنا کینسر",
      "نیچی پھپھوندی",
      "ڈنٹھل کا گلنا",
      "ہیڈ موتھ",
    ],
    "barley": [
      "جلن (نیٹ بلاچ)",
      "جال دار دھبے",
      "رامولیریا پتوں کے دھبے",
      "سفیدی (پاؤڈری پھپھوندی)",
      "پتوں کا زنگ",
      "فیوزیریم ہیڈ بلائٹ",
      "ڈھیلی سمٹ",
      "پٹی کی بیماری",
    ],
    "millet": [
      "جھولس",
      "نیچی پھپھوندی",
      "ارگٹ",
      "سر کی سمٹ",
      "دانے کا پھپھوند",
      "تانا چھید کرنے والا",
      "باجرہ کا پودا مچھر",
    ],
    "cucumber": [
      "نیچی پھپھوندی",
      "سفیدی (پاؤڈری پھپھوندی)",
      "کونے دار پتوں کے دھبے",
      "بیکٹیریائی مرجھاؤ",
      "پیٹ کی سڑاند",
      "کھیرے کا موزیک وائرس",
      "کدو کا برنگ",
      "تربوز کا موزیک وائرس",
    ],
    "cabbage": [
      "کالی سڑاند",
      "الٹرنیریا پتوں کے دھبے",
      "نیچی پھپھوندی",
      "ہیرے کی پشت کا کیڑا",
      "سکلیروٹینیا",
      "گوبھی کی تتلی",
      "سلگ اور گھونگے",
    ],
    "cauliflower": [
      "ڈیمپنگ آف",
      "الٹرنیریا جھولس",
      "نیچی پھپھوندی",
      "کالی سڑاند",
      "پھول کی سڑاند",
      "ہیرے کی پشت کا کیڑا",
      "تلی",
    ],
    "ginger": [
      "نرم سڑاند (رائزوم روٹ)",
      "بیکٹیریائی مرجھاؤ",
      "پتوں کے دھبے",
      "ٹہنی چھید کرنے والا",
      "تند کی سڑاند",
      "نیچی پھپھوندی",
    ],
    "okra": [
      "بھنڈی کے پتوں کا مڑنا وائرس (YVMV)",
      "سرکوسپورا پتوں کے دھبے",
      "سفیدی (پاؤڈری پھپھوندی)",
      "سفید مکھی",
      "جیسڈز",
      "ٹہنی اور پھل کا چھید کرنے والا کیڑا",
      "پھل کی سڑاند",
    ],
    "spinach": [
      "نیچی پھپھوندی",
      "سٹیمفیلیم پتوں کے دھبے",
      "سرکوسپورا پتوں کے دھبے",
      "ڈیمپنگ آف",
      "سفید زنگ",
      "پتوں کا کھنی",
      "تلی",
    ],
    "pumpkin": [
      "سفیدی (پاؤڈری پھپھوندی)",
      "نیچی پھپھوندی",
      "پلیکٹوسپوریم جھولس",
      "فائٹوفتھورا جھولس",
      "بیکٹیریائی مرجھاؤ",
      "کدو کا برنگ",
      "پھل کی سڑاند",
    ],
    "eggplant": [
      "بیکٹیریائی مرجھاؤ",
      "فوموپسس جھولس",
      "سرکوسپورا پتوں کے دھبے",
      "پھل کے سرے کی سڑاند",
      "جڑوں کی سڑاند",
      "تنا اور پھل چھید کرنے والا",
      "کولوراڈو بیٹل",
    ],
    "radish": [
      "الٹرنیریا جھولس",
      "سفید زنگ",
      "ڈیمپنگ آف",
      "کالی جڑ",
      "پسو برنگ (فلیا بیٹل)",
      "جڑ کا مچھر",
    ],
    "zucchini": [
      "سفیدی (پاؤڈری پھپھوندی)",
      "نیچی پھپھوندی",
      "پھل کے سرے کی سڑاند",
      "کدو کا برنگ",
      "تربوز موزیک وائرس",
      "بیکٹیریائی مرجھاؤ",
    ],
    "carrot": [
      "الٹرنیریا پتوں کی جھولس",
      "سرکوسپورا پتوں کے دھبے",
      "کھوکھلے دھبے",
      "کالی سڑاند",
      "ایسٹر پیلاپن",
      "جڑ کا مچھر",
      "گاجر کی مکھی",
    ],
    "lemon": [
      "لیموں کا کینکر",
      "لیموں کی کھجلی",
      "میلانوز",
      "کاجلی پھپھوند",
      "خشک سڑاند",
      "گالی مائیج",
      "لیف مائنر",
      "سٹرس سائلا",
    ],
    "peas": [
      "اسکوچائٹا جھولس",
      "سفیدی (پاؤڈری پھپھوندی)",
      "نیچی پھپھوندی",
      "جڑوں کی سڑاند",
      "بیکٹیریائی جھولس",
      "مٹر کا تلا (اپھیڈ)",
      "مٹر کا مچھر",
    ],
  };

  // ── Helpers ────────────────────────────────────────────────────────────────
  List<String> get _problems {
    String cropKey = widget.selectedCrops[_selectedCropIndex];
    List<String> specific = _cropSpecificProblems[cropKey] ?? [];
    return [..._baseProblems, ...specific];
  }

  String _displayName(String cropKey) =>
      _cropDisplayNames[cropKey] ?? cropKey.toUpperCase();

  DiseaseInfo? _getDiseaseInfo(String cropKey, String problem) {
    return _diseaseDatabase[cropKey]?[problem];
  }

  String _buildDiseaseContext(String cropKey, String problem) {
    final info = _getDiseaseInfo(cropKey, problem);
    if (info == null) return "";

    final chemicals = info.chemicalSprays
        .map((s) => "   • ${s.name}: ${s.dose}")
        .join("\n");
    final organics = info.organicSprays
        .map((s) => "   • ${s.name}: ${s.dose}")
        .join("\n");

    return """
═══ ڈیٹابیس سے متعلقہ معلومات ═══
• بیماری کا جرثومہ / کیڑا: ${info.pest}
• تجویز کردہ کیمیائی سپرے:
$chemicals
• تجویز کردہ نامیاتی سپرے:
$organics
• اہم نوٹ: ${info.notes}""";
  }

  @override
  void initState() {
    super.initState();
    _initializeGrowthStage();
    _fetchWeatherData();
  }

  void _initializeGrowthStage() {
    if (widget.selectedCrops.isNotEmpty) {
      String key = widget.selectedCrops[_selectedCropIndex];
      _growthStage = _growthStages[key]?.first ?? "ابتدائی مرحلہ";
    }
  }

  // ── Weather via Open-Meteo ─────────────────────────────────────────────────
  Future<void> _fetchWeatherData() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        await Geolocator.openLocationSettings();
        return;
      }
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) return;
      }
      if (permission == LocationPermission.deniedForever) return;

      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.medium,
      );

      final url =
          "https://api.open-meteo.com/v1/forecast"
          "?latitude=${position.latitude}&longitude=${position.longitude}"
          "&current=temperature_2m,relative_humidity_2m,wind_speed_10m,"
          "surface_pressure,apparent_temperature,weather_code,"
          "precipitation,rain,uv_index,soil_temperature_0cm,soil_moisture_0_to_1cm"
          "&daily=precipitation_sum,rain_sum,uv_index_max,"
          "temperature_2m_max,temperature_2m_min,wind_speed_10m_max"
          "&timezone=auto&forecast_days=3";

      final response = await http
          .get(Uri.parse(url))
          .timeout(const Duration(seconds: 15));

      if (response.statusCode == 200 && mounted) {
        final data = json.decode(response.body);
        final cur = data['current'];
        final daily = data['daily'];

        final double todayRain = (daily['rain_sum']?[0] ?? 0).toDouble();
        final double tomorrowRain = (daily['rain_sum']?[1] ?? 0).toDouble();
        final int uvMax = (daily['uv_index_max']?[0] ?? 0).round();
        final int maxTemp = (daily['temperature_2m_max']?[0] ?? 0).round();
        final int minTemp = (daily['temperature_2m_min']?[0] ?? 0).round();
        final int maxWind = (daily['wind_speed_10m_max']?[0] ?? 0).round();
        final double soilTemp = (cur['soil_temperature_0cm'] ?? 0).toDouble();
        final double soilMoisture =
            (cur['soil_moisture_0_to_1cm'] ?? 0).toDouble();
        final double currentRain = (cur['precipitation'] ?? 0).toDouble();
        final int uvNow = (cur['uv_index'] ?? 0).round();

        setState(() {
          _weatherData = WeatherData(
            temp: (cur['temperature_2m'] as num).round(),
            humidity: cur['relative_humidity_2m'].toString(),
            condition: _weatherCodeToUrdu(cur['weather_code'] as int),
            windSpeed: (cur['wind_speed_10m'] as num).round(),
            pressure: (cur['surface_pressure'] as num).round(),
            feelsLike: (cur['apparent_temperature'] as num).round(),
            soilTemp: soilTemp,
            soilMoisture: soilMoisture,
            currentRainMm: currentRain,
            todayRainMm: todayRain,
            tomorrowRainMm: tomorrowRain,
            uvIndex: uvNow,
            uvMax: uvMax,
            maxTemp: maxTemp,
            minTemp: minTemp,
            maxWindSpeed: maxWind,
          );
        });
      }
    } catch (e) {
      debugPrint("Weather error: $e");
    }
  }

  String _weatherCodeToUrdu(int code) {
    if (code == 0) return "صاف آسمان ☀️";
    if (code <= 2) return "جزوی ابر آلود 🌤";
    if (code == 3) return "ابر آلود ☁️";
    if (code <= 49) return "دھند 🌫";
    if (code <= 57) return "ہلکی بارش 🌦";
    if (code <= 67) return "بارش 🌧";
    if (code <= 77) return "برف باری ❄️";
    if (code <= 82) return "شاور بارش 🌨";
    if (code <= 86) return "برفانی شاور 🌨";
    if (code <= 99) return "آندھی / طوفان ⛈";
    return "غیر متعین";
  }

  String _buildWeatherPromptString() {
    if (_weatherData == null) return "موسم کا ڈیٹا دستیاب نہیں";
    final w = _weatherData!;
    final sprayOk = w.windSpeed < 15 && w.currentRainMm == 0;
    return """
• درجہ حرارت: ${w.temp}°C (محسوس: ${w.feelsLike}°C) | آج زیادہ: ${w.maxTemp}°C کم: ${w.minTemp}°C
• نمی: ${w.humidity}% | ہوا: ${w.windSpeed} km/h (زیادہ سے زیادہ: ${w.maxWindSpeed} km/h)
• موسمی حالت: ${w.condition} | UV انڈیکس: ${w.uvIndex} (آج زیادہ: ${w.uvMax})
• ابھی بارش: ${w.currentRainMm} mm | آج کل بارش: ${w.todayRainMm} mm | کل متوقع: ${w.tomorrowRainMm} mm
• مٹی کا درجہ حرارت: ${w.soilTemp.toStringAsFixed(1)}°C | مٹی کی نمی: ${w.soilMoisture.toStringAsFixed(3)} m³/m³
• سپرے مشورہ: ${sprayOk ? "ابھی موزوں ✅" : "مناسب نہیں ❌ (تیز ہوا یا بارش)"}""";
  }

  // ── AI Advice via Anthropic Claude ────────────────────────────────────────
  Future<void> _getAIAdvice() async {
    setState(() {
      _isLoading = true;
      _aiAdvice = "";
    });

    String cropKey = widget.selectedCrops[_selectedCropIndex];
    String cropName = _displayName(cropKey);
    bool isCustomProblem = _problem == "اپنا مسئلہ لکھیں";
    String effectiveProblem =
        isCustomProblem ? _customProblemController.text.trim() : _problem;

    if (isCustomProblem && effectiveProblem.isEmpty) {
      setState(() {
        _aiAdvice = "⚠️ براہ کرم پہلے اپنا مسئلہ لکھیں پھر مشورہ حاصل کریں۔";
        _isLoading = false;
      });
      return;
    }

    final weatherString = _buildWeatherPromptString();
    final diseaseContext = _buildDiseaseContext(cropKey, _problem);
    final w = _weatherData;
    final sprayFeasible = w != null && w.windSpeed < 15 && w.currentRainMm == 0;

    final String systemPrompt =
        "آپ پاکستان کے ایک ماہر زرعی مشیر ہیں جو صرف اردو میں جواب دیتے ہیں۔ "
        "آپ کے مشورے عملی، سائنسی، اور کسان دوست ہوتے ہیں۔ "
        "ہمیشہ real-time موسم اور دی گئی بیماری کی معلومات کو مدنظر رکھیں۔ "
        "سپرے کے نام، مقدار اور وقت بالکل درست دیں۔ "
        "صرف اردو زبان استعمال کریں۔";

    final String userPrompt = """فصل کی تفصیل:
• فصل: $cropName
• نشوونما کا مرحلہ: $_growthStage
• مسئلہ/بیماری: $effectiveProblem
• سپرے ابھی ممکن ہے: ${sprayFeasible ? "ہاں ✅" : "نہیں ❌"}

ریئل ٹائم موسم (Open-Meteo ڈیٹا):
$weatherString
$diseaseContext

براہ کرم مندرجہ ذیل سیکشنز میں مکمل مشورہ دیں:

🔬 تشخیص:
[مسئلے کی تفصیلی تشخیص — موسم اور مرحلے کے مطابق]

🐛 متعلقہ کیڑا / جرثومہ:
[سائنسی نام اور اردو نام — کیسے پہچانیں]

🧪 کیمیائی سپرے (ترجیحی ترتیب میں):
1. [پروڈکٹ نام + مقدار فی لیٹر پانی + PHI]
2. [پروڈکٹ نام + مقدار فی لیٹر پانی + PHI]
3. [پروڈکٹ نام + مقدار فی لیٹر پانی + PHI]
• موزوں وقت: [موجودہ موسم ${w?.condition ?? ""} کے مطابق]
• پانی کی مقدار: [فی ایکڑ کتنا پانی]

🌿 نامیاتی / گھریلو علاج:
1. [نسخہ + طریقہ]
2. [نسخہ + طریقہ]
3. [نسخہ + طریقہ]

🛡️ بیماری سے بچاؤ (اس موسم کے مطابق):
[روک تھام کے اقدامات]

💊 کھاد اور آبپاشی:
[مٹی نمی ${w != null ? w.soilMoisture.toStringAsFixed(3) : "N/A"} m³/m³ اور درجہ حرارت ${w?.temp ?? "N/A"}°C کے مطابق]

📋 فوری اقدامات (آج کریں):
• [اقدام 1]
• [اقدام 2]
• [اقدام 3]

⚠️ موسمی خبردار:
[ابھی کے موسم سے کیا خطرہ ہے اور کیا احتیاط]

🔄 Resistance Management:
[دوائیں rotate کرنے کا مشورہ اگر مناسب ہو]

⛑️ حفاظتی ہدایات:
[سپرے کے وقت حفاظت اور PHI کا خیال]

آسان کسان دوست زبان میں جواب دیں۔""";

    try {
      final response = await http
          .post(
            Uri.parse("https://api.anthropic.com/v1/messages"),
            headers: {
              "Content-Type": "application/json",
              "x-api-key": _anthropicApiKey,
              "anthropic-version": "2023-06-01",
            },
            body: json.encode({
              "model": "claude-sonnet-4-6",
              "max_tokens": 2000,
              "system": systemPrompt,
              "messages": [
                {"role": "user", "content": userPrompt},
              ],
            }),
          )
          .timeout(const Duration(seconds: 45));

      if (response.statusCode == 200 && mounted) {
        final Map<String, dynamic> data = json.decode(response.body);
        if (data['content'] != null && (data['content'] as List).isNotEmpty) {
          String advice = (data['content'] as List)
              .where((block) => block['type'] == 'text')
              .map((block) => block['text'] as String)
              .join('\n');
          setState(() {
            _aiAdvice =
                advice.isNotEmpty
                    ? advice
                    : _getFallbackAdvice(cropKey, cropName);
          });
        } else {
          setState(() => _aiAdvice = _getFallbackAdvice(cropKey, cropName));
        }
      } else {
        debugPrint("API error ${response.statusCode}: ${response.body}");
        setState(() => _aiAdvice = _getFallbackAdvice(cropKey, cropName));
      }
    } catch (e) {
      debugPrint("AI error: $e");
      if (mounted)
        setState(() => _aiAdvice = _getFallbackAdvice(cropKey, cropName));
    }
    if (mounted) setState(() => _isLoading = false);
  }

  String _getFallbackAdvice(String cropKey, String cropName) {
    final info = _getDiseaseInfo(cropKey, _problem);
    if (info != null) {
      final chemicals = info.chemicalSprays
          .map((s) => "• ${s.name}: ${s.dose}")
          .join("\n");
      final organics = info.organicSprays
          .map((s) => "• ${s.name}: ${s.dose}")
          .join("\n");
      return """🔬 تشخیص:
$cropName میں $_problem کی علامات نظر آ رہی ہیں۔

🐛 متعلقہ کیڑا / جرثومہ:
${info.pest}

🧪 کیمیائی سپرے:
$chemicals
⏰ صبح سویرے یا شام کو سپرے کریں۔

🌿 نامیاتی علاج:
$organics

📋 فوری اقدامات:
• ${info.notes}
• متاثرہ حصے کاٹ کر تلف کریں
• کھیت میں پانی کا نکاس بہتر کریں

⛑️ حفاظتی ہدایات:
• سپرے کے وقت ماسک اور دستانے پہنیں
• سپرے کے بعد ہاتھ اچھی طرح دھوئیں
• PHI کا خیال رکھیں""";
    }
    return """🌾 $cropName — عمومی مشورہ:
$_growthStage مرحلے پر فوری معائنہ کریں۔

🧪 سپرے:
• کاپر آکسی کلورائیڈ: 3 g/L
• مینکوزیب: 2.5 g/L
• نیم آئل (نامیاتی): 5 ml/L

📋 اقدامات:
• متاثرہ پودے الگ کریں
• کھیت صاف رکھیں
• باقاعدہ معائنہ کریں""";
  }

  Future<void> _shareAdvice() async {
    String cropKey = widget.selectedCrops[_selectedCropIndex];
    String shareText =
        "سمارٹ کراپ کیئر - زرعی مشورہ\n\n"
        "فصل: ${_displayName(cropKey)}\n"
        "مرحلہ: $_growthStage\n"
        "مسئلہ: $_problem\n\n"
        "مشورہ:\n$_aiAdvice";
    await Share.share(shareText);
  }

  void _showExpertDialog() {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            title: const Row(
              children: [
                Icon(Icons.support_agent, color: Colors.orange),
                SizedBox(width: 8),
                Text("ماہر سے مدد"),
              ],
            ),
            content: const Text(
              "📞 کیسان کال سینٹر: 0800-15000\n\n"
              "📍 قریبی کرشی وگیان کیندرا سے رابطہ کریں\n\n"
              "🌐 www.agriculture.gov.pk",
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text("بند کریں"),
              ),
            ],
          ),
    );
  }

  @override
  void dispose() {
    _customProblemController.dispose();
    super.dispose();
  }

  // ── BUILD ─────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    if (widget.selectedCrops.isEmpty) {
      return Scaffold(
        backgroundColor: Colors.grey[100],
        appBar: AppBar(
          title: const Text(
            "فصل منتخب کریں",
            style: TextStyle(color: Colors.white),
          ),
          backgroundColor: Colors.green,
          centerTitle: true,
          automaticallyImplyLeading: false,
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.agriculture, size: 80, color: Colors.green[300]),
              const SizedBox(height: 16),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 32),
                child: Text(
                  "براہ کرم فصل منتخب کریں اور AI مشورہ حاصل کریں",
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 16),
                ),
              ),
            ],
          ),
        ),
      );
    }

    String cropKey = widget.selectedCrops[_selectedCropIndex];
    List<String> currentStages = _growthStages[cropKey] ?? ["ابتدائی مرحلہ"];
    if (!currentStages.contains(_growthStage)) {
      _growthStage = currentStages.first;
    }

    // Check if selected problem has database info
    final hasDiseaseInfo = _getDiseaseInfo(cropKey, _problem) != null;

    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text(
          "سمارٹ کراپ ایڈوائزر",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.green[700],
        centerTitle: true,
        automaticallyImplyLeading: false,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.share, color: Colors.white),
            onPressed: (_aiAdvice.isEmpty || _isLoading) ? null : _shareAdvice,
            tooltip: "مشورہ شیئر کریں",
          ),
        ],
      ),
      body: Column(
        children: [
          // ── Crop selector ─────────────────────────────────────────────────
          Container(
            height: 50,
            margin: const EdgeInsets.symmetric(vertical: 10),
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: widget.selectedCrops.length,
              itemBuilder: (context, index) {
                String key = widget.selectedCrops[index];
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: Text(
                      _displayName(key),
                      style: const TextStyle(fontWeight: FontWeight.w500),
                    ),
                    selected: _selectedCropIndex == index,
                    onSelected:
                        (_) => setState(() {
                          _selectedCropIndex = index;
                          _problem = "عام صحت";
                          _growthStage =
                              _growthStages[key]?.first ?? "ابتدائی مرحلہ";
                          _aiAdvice = "";
                        }),
                    backgroundColor: Colors.white,
                    selectedColor: Colors.green[100],
                    checkmarkColor: Colors.green[700],
                  ),
                );
              },
            ),
          ),

          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Column(
                children: [
                  // ── Weather Card ──────────────────────────────────────────
                  if (_weatherData != null) ...[
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Colors.green[600]!, Colors.green[900]!],
                        ),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(
                                Icons.wb_sunny,
                                color: Colors.white,
                                size: 32,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      "ریئل ٹائم موسم (Open-Meteo)",
                                      style: TextStyle(
                                        color: Colors.white70,
                                        fontSize: 11,
                                      ),
                                    ),
                                    Text(
                                      "${_weatherData!.temp}°C  |  ${_weatherData!.condition}",
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    Text(
                                      "محسوس: ${_weatherData!.feelsLike}°C  •  "
                                      "زیادہ: ${_weatherData!.maxTemp}°C  کم: ${_weatherData!.minTemp}°C",
                                      style: const TextStyle(
                                        color: Colors.white70,
                                        fontSize: 11,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          const Divider(color: Colors.white24, height: 1),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              _weatherTile(
                                "💧",
                                "نمی",
                                "${_weatherData!.humidity}%",
                              ),
                              _weatherTile(
                                "💨",
                                "ہوا",
                                "${_weatherData!.windSpeed} km/h",
                              ),
                              _weatherTile(
                                "🌧",
                                "بارش آج",
                                "${_weatherData!.todayRainMm} mm",
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              _weatherTile(
                                "🌡",
                                "مٹی",
                                "${_weatherData!.soilTemp.toStringAsFixed(0)}°C",
                              ),
                              _weatherTile(
                                "☀️",
                                "UV",
                                "${_weatherData!.uvIndex}/${_weatherData!.uvMax}",
                              ),
                              _weatherTile(
                                "🔮",
                                "کل بارش",
                                "${_weatherData!.tomorrowRainMm} mm",
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(
                              vertical: 8,
                              horizontal: 12,
                            ),
                            decoration: BoxDecoration(
                              color:
                                  (_weatherData!.windSpeed < 15 &&
                                          _weatherData!.currentRainMm == 0)
                                      ? Colors.green[300]!.withOpacity(0.5)
                                      : Colors.red[300]!.withOpacity(0.5),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              (_weatherData!.windSpeed < 15 &&
                                      _weatherData!.currentRainMm == 0)
                                  ? "✅ ابھی سپرے کے لیے موزوں موسم ہے"
                                  : "❌ ابھی سپرے مناسب نہیں — ہوا تیز یا بارش",
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                  ],

                  // ── Growth Stage ──────────────────────────────────────────
                  _buildDropdown(
                    label: "نشوونما کا مرحلہ",
                    icon: Icons.timeline,
                    value: _growthStage,
                    items: currentStages,
                    onChanged: (v) {
                      if (v != null)
                        setState(() {
                          _growthStage = v;
                          _aiAdvice = "";
                        });
                    },
                  ),
                  const SizedBox(height: 12),

                  // ── Problem ───────────────────────────────────────────────
                  _buildDropdown(
                    label: "بیماری / مسئلہ منتخب کریں",
                    icon: Icons.bug_report_rounded,
                    value: _problem,
                    items: _problems,
                    onChanged: (v) {
                      if (v != null)
                        setState(() {
                          _problem = v;
                          _aiAdvice = "";
                        });
                    },
                  ),

                  // ── Disease Info Badge ────────────────────────────────────
                  if (hasDiseaseInfo) ...[
                    const SizedBox(height: 10),
                    _buildDiseaseInfoBadge(cropKey),
                  ],

                  // ── Custom problem ────────────────────────────────────────
                  if (_problem == "اپنا مسئلہ لکھیں") ...[
                    const SizedBox(height: 12),
                    TextField(
                      controller: _customProblemController,
                      maxLines: 3,
                      textDirection: TextDirection.rtl,
                      decoration: InputDecoration(
                        hintText: "اپنے فصل کے مسئلے کی تفصیل لکھیں...",
                        hintTextDirection: TextDirection.rtl,
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide.none,
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide(
                            color: Colors.green[600]!,
                            width: 2,
                          ),
                        ),
                      ),
                      onChanged: (_) => setState(() => _aiAdvice = ""),
                    ),
                  ],

                  const SizedBox(height: 18),

                  // ── AI Button ─────────────────────────────────────────────
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton.icon(
                      onPressed: _isLoading ? null : _getAIAdvice,
                      icon:
                          _isLoading
                              ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2,
                                ),
                              )
                              : const Icon(
                                Icons.smart_toy,
                                color: Colors.white,
                              ),
                      label: Text(
                        _isLoading
                            ? "تجزیہ ہو رہا ہے..."
                            : "AI مشورہ حاصل کریں",
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green[700],
                        disabledBackgroundColor: Colors.green[300],
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        elevation: 3,
                      ),
                    ),
                  ),

                  // ── AI Advice Card ────────────────────────────────────────
                  if (_aiAdvice.isNotEmpty) ...[
                    const SizedBox(height: 18),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: const [
                          BoxShadow(color: Colors.black12, blurRadius: 10),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.agriculture,
                                color: Colors.green[700],
                                size: 22,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                "AI زرعی مشورہ",
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                  color: Colors.green[800],
                                ),
                              ),
                              const Spacer(),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.green[50],
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(color: Colors.green[200]!),
                                ),
                                child: Text(
                                  "Claude AI",
                                  style: TextStyle(
                                    fontSize: 10,
                                    color: Colors.green[700],
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const Divider(height: 20),
                          SelectableText(
                            _aiAdvice,
                            style: const TextStyle(height: 1.8, fontSize: 14),
                            textDirection: TextDirection.rtl,
                          ),
                        ],
                      ),
                    ),
                  ],

                  const SizedBox(height: 16),

                  // ── Expert Contact ────────────────────────────────────────
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.orange[50],
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.orange[200]!),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.orange[100],
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            Icons.support_agent,
                            color: Colors.orange[700],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                "ماہر سے مدد چاہیے؟",
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                              Text(
                                "کیسان کال سینٹر: 0800-15000",
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey[700],
                                ),
                              ),
                            ],
                          ),
                        ),
                        ElevatedButton(
                          onPressed: _showExpertDialog,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.orange[700],
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: const Text(
                            "رابطہ",
                            style: TextStyle(color: Colors.white),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Disease Info Preview Badge ─────────────────────────────────────────────
  Widget _buildDiseaseInfoBadge(String cropKey) {
    final info = _getDiseaseInfo(cropKey, _problem)!;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.blue[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.blue[200]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.info_outline, color: Colors.blue[700], size: 18),
              const SizedBox(width: 6),
              Text(
                "ڈیٹابیس میں معلومات موجود ہیں",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                  color: Colors.blue[800],
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            "🐛 ${info.pest}",
            style: const TextStyle(fontSize: 12),
            textDirection: TextDirection.rtl,
          ),
          const SizedBox(height: 4),
          Text(
            "💊 ${info.chemicalSprays.first.name}: ${info.chemicalSprays.first.dose}",
            style: const TextStyle(fontSize: 12),
            textDirection: TextDirection.rtl,
          ),
          if (info.organicSprays.isNotEmpty)
            Text(
              "🌿 ${info.organicSprays.first.name}: ${info.organicSprays.first.dose}",
              style: const TextStyle(fontSize: 12),
              textDirection: TextDirection.rtl,
            ),
          Text(
            "📝 ${info.notes}",
            style: TextStyle(fontSize: 11, color: Colors.grey[700]),
            textDirection: TextDirection.rtl,
          ),
        ],
      ),
    );
  }

  Widget _weatherTile(String emoji, String label, String value) {
    return Expanded(
      child: Column(
        children: [
          Text(emoji, style: const TextStyle(fontSize: 18)),
          const SizedBox(height: 2),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 13,
            ),
          ),
          Text(
            label,
            style: const TextStyle(color: Colors.white60, fontSize: 10),
          ),
        ],
      ),
    );
  }

  Widget _buildDropdown({
    required String label,
    required IconData icon,
    required String value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4)],
      ),
      child: DropdownButtonFormField<String>(
        value: items.contains(value) ? value : items.first,
        isExpanded: true,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, color: Colors.green[700]),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide.none,
          ),
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(
            vertical: 16,
            horizontal: 12,
          ),
        ),
        items:
            items
                .map((s) => DropdownMenuItem<String>(value: s, child: Text(s)))
                .toList(),
        onChanged: onChanged,
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════════════════════
//  Data Models
// ════════════════════════════════════════════════════════════════════════════

class SprayProduct {
  final String name;
  final String dose;
  const SprayProduct(this.name, this.dose);
}

class DiseaseInfo {
  final String pest;
  final List<SprayProduct> chemicalSprays;
  final List<SprayProduct> organicSprays;
  final String notes;

  const DiseaseInfo({
    required this.pest,
    required this.chemicalSprays,
    required this.organicSprays,
    required this.notes,
  });
}

class WeatherData {
  final int temp;
  final String humidity;
  final String condition;
  final int windSpeed;
  final int pressure;
  final int feelsLike;
  final double soilTemp;
  final double soilMoisture;
  final double currentRainMm;
  final double todayRainMm;
  final double tomorrowRainMm;
  final int uvIndex;
  final int uvMax;
  final int maxTemp;
  final int minTemp;
  final int maxWindSpeed;

  const WeatherData({
    required this.temp,
    required this.humidity,
    required this.condition,
    required this.windSpeed,
    required this.pressure,
    required this.feelsLike,
    this.soilTemp = 0,
    this.soilMoisture = 0,
    this.currentRainMm = 0,
    this.todayRainMm = 0,
    this.tomorrowRainMm = 0,
    this.uvIndex = 0,
    this.uvMax = 0,
    this.maxTemp = 0,
    this.minTemp = 0,
    this.maxWindSpeed = 0,
  });
}
