// lib/screens/farmer_settings_screen.dart

import 'dart:ui' as ui;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'package:smartcrop_care/screens/edit_profile.dart';
import 'package:smartcrop_care/screens/feedbackscreen.dart';
import 'package:smartcrop_care/screens/welcom_screen.dart';

class FarmerSettingsScreen extends StatefulWidget {
  const FarmerSettingsScreen({super.key});

  @override
  State<FarmerSettingsScreen> createState() => _FarmerSettingsScreenState();
}

class _FarmerSettingsScreenState extends State<FarmerSettingsScreen> {
  String name = "";
  String email = "";
  String profileImage = "";
  String createdAt = "";

  bool notificationsEnabled = true;
  bool loading = true;

  @override
  void initState() {
    super.initState();
    fetchUserData();
  }

  Future<void> fetchUserData() async {
    try {
      final User? user = FirebaseAuth.instance.currentUser;

      if (user == null) return;

      final DocumentSnapshot doc =
          await FirebaseFirestore.instance
              .collection("users")
              .doc(user.uid)
              .get();

      if (doc.exists) {
        Timestamp? created = doc['createdAt'];

        setState(() {
          name = doc['name'] ?? "";
          email = doc['email'] ?? "";
          profileImage = doc['profileImage'] ?? "";

          if (created != null) {
            DateTime date = created.toDate();
            createdAt = "${date.day}/${date.month}/${date.year}";
          } else {
            createdAt = "N/A";
          }

          loading = false;
        });
      } else {
        setState(() {
          loading = false;
        });
      }
    } catch (e) {
      setState(() {
        loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isUrdu = context.locale.languageCode == 'ur';

    return Directionality(
      textDirection: isUrdu ? ui.TextDirection.rtl : ui.TextDirection.ltr,
      child: Scaffold(
        backgroundColor: const Color(0xffF8F9FA),

        appBar: AppBar(
          backgroundColor: const Color(0xff4CAF50),
          elevation: 0,
          automaticallyImplyLeading: false,
          centerTitle: true,
          title: Text(
            "settings".tr(),
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),

        body:
            loading
                ? const Center(
                  child: CircularProgressIndicator(color: Color(0xff4CAF50)),
                )
                : SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      /// PROFILE
                      CircleAvatar(
                        radius: 60,
                        backgroundColor: Colors.grey.shade200,
                        backgroundImage:
                            profileImage.isNotEmpty
                                ? NetworkImage(profileImage)
                                : null,
                        child:
                            profileImage.isEmpty
                                ? Icon(
                                  Icons.person,
                                  size: 60,
                                  color: Colors.grey.shade600,
                                )
                                : null,
                      ),

                      const SizedBox(height: 15),

                      Text(
                        name.isEmpty ? "fetching_name".tr() : name,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 5),

                      Text(
                        email,
                        style: TextStyle(color: Colors.grey.shade600),
                      ),

                      const SizedBox(height: 30),

                      /// ACCOUNT SECTION
                      buildSectionTitle("account".tr()),

                      buildSettingTile(
                        Icons.person_outline,
                        "edit_profile".tr(),
                        () async {
                          final result = await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const EditProfileScreen(),
                            ),
                          );
                          if (result == true) {
                            fetchUserData();
                          }
                        },
                      ),

                      buildSettingTile(
                        Icons.lock_outline,
                        "privacy_security".tr(),
                        () {
                          _showPrivacyDialog();
                        },
                      ),

                      const SizedBox(height: 20),

                      /// APP PREFERENCES
                      buildSectionTitle("app_preferences".tr()),

                      /// LANGUAGE
                      Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: ListTile(
                          leading: const Icon(
                            Icons.language,
                            color: Color(0xff4CAF50),
                          ),
                          title: Text("language".tr()),
                          trailing: DropdownButton<String>(
                            value: isUrdu ? "اردو" : "English",
                            underline: const SizedBox(),
                            items: const [
                              DropdownMenuItem(
                                value: "English",
                                child: Text("English"),
                              ),
                              DropdownMenuItem(
                                value: "اردو",
                                child: Text("اردو"),
                              ),
                            ],
                            onChanged: (value) async {
                              Locale newLocale;
                              if (value == "English") {
                                newLocale = const Locale('en');
                              } else {
                                newLocale = const Locale('ur');
                              }

                              await context.setLocale(newLocale);

                              if (mounted) {
                                setState(() {});
                              }

                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  backgroundColor: Colors.green,
                                  duration: const Duration(seconds: 1),
                                  content: Text(
                                    value == "English"
                                        ? "Language changed to English"
                                        : "زبان اردو میں تبدیل کردی گئی",
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ),

                      /// NOTIFICATIONS
                      buildToggleTile(
                        Icons.notifications_active_outlined,
                        "notifications".tr(),
                        notificationsEnabled,
                        (value) {
                          setState(() {
                            notificationsEnabled = value;
                          });
                        },
                      ),

                      const SizedBox(height: 20),

                      /// SUPPORT SECTION
                      buildSectionTitle("support".tr()),

                      buildSettingTile(
                        Icons.help_outline,
                        "help_support".tr(),
                        () {
                          _showHelpDialog();
                        },
                      ),

                      buildSettingTile(
                        Icons.question_answer_outlined,
                        "faq".tr(),
                        () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const FeedbackScreen(),
                            ),
                          );
                        },
                      ),

                      buildSettingTile(
                        Icons.info_outline,
                        "about_app".tr(),
                        () {
                          _showAboutDialog();
                        },
                      ),

                      const SizedBox(height: 30),

                      /// LOGOUT BUTTON
                      GestureDetector(
                        onTap: () async {
                          await FirebaseAuth.instance.signOut();
                          if (mounted) {
                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const SmartCropCare(),
                              ),
                            );
                          }
                        },
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xff4CAF50), Color(0xff66BB6A)],
                            ),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Center(
                            child: Text(
                              "logout".tr(),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
      ),
    );
  }

  /// ABOUT DIALOG
  void _showAboutDialog() {
    final isUrdu = context.locale.languageCode == 'ur';
    showDialog(
      context: context,
      builder: (context) {
        return Directionality(
          textDirection: isUrdu ? ui.TextDirection.rtl : ui.TextDirection.ltr,
          child: AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            title: Text("about_app".tr()),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("${"version".tr()}: 1.5.10"),
                const SizedBox(height: 10),
                Text("about_app_desc".tr()),
                const SizedBox(height: 15),
                Text("${"member_since".tr()}: $createdAt"),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text("ok".tr()),
              ),
            ],
          ),
        );
      },
    );
  }

  /// PRIVACY DIALOG
  void _showPrivacyDialog() {
    final isUrdu = context.locale.languageCode == 'ur';
    showDialog(
      context: context,
      builder: (context) {
        return Directionality(
          textDirection: isUrdu ? ui.TextDirection.rtl : ui.TextDirection.ltr,
          child: AlertDialog(
            title: Text("privacy_security".tr()),
            content: Text("privacy_desc".tr()),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text("close".tr()),
              ),
            ],
          ),
        );
      },
    );
  }

  /// HELP DIALOG
  void _showHelpDialog() {
    final isUrdu = context.locale.languageCode == 'ur';
    showDialog(
      context: context,
      builder: (context) {
        return Directionality(
          textDirection: isUrdu ? ui.TextDirection.rtl : ui.TextDirection.ltr,
          child: AlertDialog(
            title: Text("help_support".tr()),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("${"email_support".tr()}: support@cropcareai.com"),
                const SizedBox(height: 10),
                Text("${"phone_support".tr()}: +92 334 2613999"),
                const SizedBox(height: 10),
                Text("${"live_chat".tr()}: ${"available_247".tr()}"),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text("close".tr()),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget buildSectionTitle(String title) {
    return Align(
      // ✅ centerStart = right in Urdu, left in English automatically
      alignment: AlignmentDirectional.centerStart,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Text(
          title,
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.bold,
            color: Colors.grey.shade700,
          ),
        ),
      ),
    );
  }

  Widget buildSettingTile(IconData icon, String title, VoidCallback onTap) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: ListTile(
        onTap: onTap,
        leading: Icon(icon, color: const Color(0xff4CAF50)),
        title: Text(title),
        trailing: const Icon(
          Icons.arrow_forward_ios,
          size: 16,
          color: Colors.grey,
        ),
      ),
    );
  }

  Widget buildToggleTile(
    IconData icon,
    String title,
    bool value,
    Function(bool) onChanged,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: ListTile(
        leading: Icon(icon, color: const Color(0xff4CAF50)),
        title: Text(title),
        trailing: Switch(
          value: value,
          onChanged: onChanged,
          activeColor: const Color(0xff4CAF50),
        ),
      ),
    );
  }
}
