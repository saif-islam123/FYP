// lib/screens/smart_crop_care.dart

import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:smartcrop_care/screens/login_screen.dart';
import 'package:smartcrop_care/screens/signup_screen.dart';

class SmartCropCare extends StatelessWidget {
  const SmartCropCare({super.key});

  @override
  Widget build(BuildContext context) {
    return const SmartCropCareHome();
  }
}

class SmartCropCareHome extends StatefulWidget {
  const SmartCropCareHome({super.key});

  @override
  State<SmartCropCareHome> createState() => _SmartCropCareHomeState();
}

class _SmartCropCareHomeState extends State<SmartCropCareHome> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Container(
            decoration: const BoxDecoration(
              image: DecorationImage(
                image: AssetImage('images/new11.jpg'),
                fit: BoxFit.cover,
              ),
            ),
          ),

          Container(color: Colors.black.withOpacity(0.35)),

          SafeArea(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),

                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,

                  children: [
                    const Icon(
                      Icons.agriculture_rounded,
                      color: Colors.lightGreenAccent,
                      size: 80,
                    ),

                    const SizedBox(height: 16),

                    Text(
                      "app_name".tr(),
                      textAlign: TextAlign.center,

                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 12),

                    Text(
                      "app_desc".tr(),
                      textAlign: TextAlign.center,

                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 16,
                      ),
                    ),

                    const SizedBox(height: 40),

                    /// LANGUAGE SWITCHER
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 8,
                      ),

                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),

                        borderRadius: BorderRadius.circular(30),

                        border: Border.all(
                          color: Colors.white.withOpacity(0.3),
                        ),
                      ),

                      child: Row(
                        mainAxisSize: MainAxisSize.min,

                        children: [
                          _buildLanguageOption('en', 'English'),

                          Container(
                            width: 1,
                            height: 20,
                            color: Colors.white.withOpacity(0.5),
                            margin: const EdgeInsets.symmetric(horizontal: 4),
                          ),

                          _buildLanguageOption('ur', 'اردو'),
                        ],
                      ),
                    ),

                    const SizedBox(height: 60),

                    /// SIGN IN BUTTON
                    SizedBox(
                      width: double.infinity,

                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.push(
                            context,

                            MaterialPageRoute(
                              builder: (_) => const SmartCropCareLogin(),
                            ),
                          );
                        },

                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green.shade600,

                          padding: const EdgeInsets.symmetric(vertical: 16),

                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),

                        child: Text(
                          "sign_in".tr(),

                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 16),

                    /// SIGN UP BUTTON
                    SizedBox(
                      width: double.infinity,

                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.push(
                            context,

                            MaterialPageRoute(
                              builder: (_) => const MultiStepSignup(),
                            ),
                          );
                        },

                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green.shade600,

                          padding: const EdgeInsets.symmetric(vertical: 16),

                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),

                        child: Text(
                          "sign_up".tr(),

                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLanguageOption(String languageCode, String label) {
    bool isSelected = context.locale.languageCode == languageCode;

    return GestureDetector(
      onTap: () async {
        await context.setLocale(Locale(languageCode));

        if (mounted) {
          setState(() {});
        }

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: Colors.green,

            duration: const Duration(seconds: 1),

            content: Text(
              languageCode == "en"
                  ? "Language changed to English"
                  : "زبان اردو میں تبدیل کردی گئی",

              style: const TextStyle(color: Colors.white),
            ),
          ),
        );
      },

      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),

        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),

        decoration: BoxDecoration(
          color: isSelected ? Colors.green.shade600 : Colors.transparent,

          borderRadius: BorderRadius.circular(20),
        ),

        child: Text(
          label,

          style: TextStyle(
            color: Colors.white,

            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }
}
