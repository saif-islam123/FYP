import 'dart:convert';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:intl_phone_field/intl_phone_field.dart';
import 'package:smartcrop_care/screens/login_screen.dart';

class MultiStepSignup extends StatefulWidget {
  const MultiStepSignup({super.key});

  @override
  State<MultiStepSignup> createState() => _MultiStepSignupState();
}

class _MultiStepSignupState extends State<MultiStepSignup> {
  int currentStep = 1;

  File? profileImage;
  String? gender;
  String? profession;

  bool _isSigningUp = false;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

  final picker = ImagePicker();

  final TextEditingController nameController = TextEditingController();
  final TextEditingController dobController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController =
      TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController locationController = TextEditingController();

  final String imageBBApiKey = "945fe7ad4a38e69c9a69a295b9451504";

  @override
  void dispose() {
    nameController.dispose();
    dobController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    phoneController.dispose();
    locationController.dispose();
    super.dispose();
  }

  // ================= IMAGE PICKER =================

  Future<void> pickImage() async {
    if (_isSigningUp) return;

    final pickedFile = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 70,
    );

    if (pickedFile != null) {
      setState(() {
        profileImage = File(pickedFile.path);
      });
    }
  }

  // ================= DATE PICKER =================

  Future<void> pickDOB() async {
    if (_isSigningUp) return;

    FocusScope.of(context).unfocus();

    DateTime? selectedDate = await showDatePicker(
      context: context,
      firstDate: DateTime(1950),
      lastDate: DateTime.now(),
      initialDate: DateTime(2000),
      builder: (context, child) {
        return Theme(data: ThemeData.dark(), child: child!);
      },
    );

    if (selectedDate != null) {
      setState(() {
        dobController.text =
            "${selectedDate.day}-${selectedDate.month}-${selectedDate.year}";
      });
    }
  }

  // ================= STEP NAVIGATION =================

  void nextStep() {
    if (_isSigningUp) return;

    if (nameController.text.trim().isEmpty) {
      showError("please_enter_full_name".tr());
      return;
    }

    if (profession == null) {
      showError("please_select_profession".tr());
      return;
    }

    if (gender == null) {
      showError("please_select_gender".tr());
      return;
    }

    setState(() {
      currentStep = 2;
    });
  }

  void previousStep() {
    if (_isSigningUp) return;

    if (currentStep > 1) {
      setState(() {
        currentStep--;
      });
    } else {
      Navigator.pop(context);
    }
  }

  // ================= IMAGE UPLOAD =================

  Future<String> uploadToImageBB(File file) async {
    try {
      final bytes = await file.readAsBytes();
      final base64Image = base64Encode(bytes);

      final response = await http.post(
        Uri.parse("https://api.imgbb.com/1/upload"),
        body: {"key": imageBBApiKey, "image": base64Image},
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        return data["data"]["display_url"] ?? "";
      }

      return "";
    } catch (e) {
      return "";
    }
  }

  // ================= EMAIL CHECK =================

  Future<bool> emailExists(String email) async {
    final result =
        await FirebaseFirestore.instance
            .collection("users")
            .where("email", isEqualTo: email.trim())
            .get();

    return result.docs.isNotEmpty;
  }

  // ================= VALIDATION =================

  bool validateInputs() {
    if (nameController.text.trim().isEmpty) {
      showError("please_enter_full_name".tr());
      return false;
    }

    if (profession == null) {
      showError("please_select_profession".tr());
      return false;
    }

    if (gender == null) {
      showError("please_select_gender".tr());
      return false;
    }

    if (emailController.text.trim().isEmpty) {
      showError("please_enter_email".tr());
      return false;
    }

    if (!emailController.text.contains("@")) {
      showError("please_enter_valid_email".tr());
      return false;
    }

    if (passwordController.text.trim().isEmpty) {
      showError("please_enter_password".tr());
      return false;
    }

    if (passwordController.text.length < 6) {
      showError("password_must_be_6".tr());
      return false;
    }

    if (confirmPasswordController.text.trim().isEmpty) {
      showError("please_confirm_password".tr());
      return false;
    }

    if (passwordController.text.trim() !=
        confirmPasswordController.text.trim()) {
      showError("password_not_match".tr());
      return false;
    }

    if (phoneController.text.trim().isEmpty) {
      showError("please_enter_phone".tr());
      return false;
    }

    if (locationController.text.trim().isEmpty) {
      showError("please_enter_location".tr());
      return false;
    }

    return true;
  }

  // ================= SIGNUP =================

  Future<void> signUpUser() async {
    if (_isSigningUp) return;

    if (!validateInputs()) return;

    setState(() {
      _isSigningUp = true;
    });

    try {
      bool alreadyExists = await emailExists(emailController.text.trim());

      if (alreadyExists) {
        showError("email_already_registered".tr());

        setState(() {
          _isSigningUp = false;
        });

        return;
      }

      UserCredential userCredential = await FirebaseAuth.instance
          .createUserWithEmailAndPassword(
            email: emailController.text.trim(),
            password: passwordController.text.trim(),
          );

      String imageUrl = "";

      if (profileImage != null) {
        imageUrl = await uploadToImageBB(profileImage!);
      }

      await FirebaseFirestore.instance
          .collection("users")
          .doc(userCredential.user!.uid)
          .set({
            "uid": userCredential.user!.uid,
            "name": nameController.text.trim(),
            "email": emailController.text.trim(),
            "profession": profession,
            "gender": gender,
            "dob": dobController.text.trim(),
            "phone": phoneController.text.trim(),
            "location": locationController.text.trim(),
            "profileImage": imageUrl,
            "createdAt": FieldValue.serverTimestamp(),
          });

      showSuccess("account_created_successfully".tr());

      if (mounted) {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => const SmartCropCareLogin()),
          (route) => false,
        );
      }
    } on FirebaseAuthException catch (e) {
      if (e.code == "email-already-in-use") {
        showError("email_already_in_use".tr());
      } else if (e.code == "weak-password") {
        showError("weak_password".tr());
      } else {
        showError("signup_failed".tr());
      }
    } catch (e) {
      showError("something_went_wrong".tr());
    }

    if (mounted) {
      setState(() {
        _isSigningUp = false;
      });
    }
  }

  // ================= SNACKBAR =================

  void showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(backgroundColor: Colors.red, content: Text(message)),
    );
  }

  void showSuccess(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(backgroundColor: Colors.green, content: Text(message)),
    );
  }

  // ================= INPUT DECORATION =================

  InputDecoration modernInputDecoration(
    String hint,
    IconData icon, {
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: Colors.black54, fontSize: 14),
      prefixIcon: Icon(icon, color: Colors.green),
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: Colors.white.withOpacity(0.90),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: Colors.green.shade700, width: 1.5),
      ),
    );
  }

  // ================= MAIN UI =================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset("images/new_reduce.jpg", fit: BoxFit.cover),

          Container(color: Colors.black.withOpacity(0.35)),

          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 25,
                  vertical: 20,
                ),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  child: currentStep == 1 ? personalInfoStep() : accountStep(),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ================= STEP 1 =================

  Widget personalInfoStep() {
    return Column(
      key: const ValueKey(1),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Center(
          child: Text(
            "personal_information".tr(),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),

        const SizedBox(height: 25),

        Center(
          child: GestureDetector(
            onTap: _isSigningUp ? null : pickImage,
            child: CircleAvatar(
              radius: 50,
              backgroundColor: Colors.white24,
              backgroundImage:
                  profileImage != null ? FileImage(profileImage!) : null,
              child:
                  profileImage == null
                      ? const Icon(
                        Icons.person,
                        color: Colors.white70,
                        size: 50,
                      )
                      : null,
            ),
          ),
        ),

        const SizedBox(height: 25),

        labeledTextField("full_name".tr(), nameController, Icons.person),

        const SizedBox(height: 16),

        Text(
          "profession".tr(),
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 12,
          ),
        ),

        Row(
          children: [
            Radio<String>(
              value: "Farmer",
              groupValue: profession,
              activeColor: Colors.white,
              onChanged:
                  _isSigningUp
                      ? null
                      : (value) {
                        setState(() {
                          profession = value;
                        });
                      },
            ),

            Text("farmer".tr(), style: const TextStyle(color: Colors.white)),

            const SizedBox(width: 20),

            Radio<String>(
              value: "Agent",
              groupValue: profession,
              activeColor: Colors.white,
              onChanged:
                  _isSigningUp
                      ? null
                      : (value) {
                        setState(() {
                          profession = value;
                        });
                      },
            ),

            Text("agent".tr(), style: const TextStyle(color: Colors.white)),
          ],
        ),

        const SizedBox(height: 16),

        Text(
          "gender".tr(),
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 12,
          ),
        ),

        Row(
          children: [
            Radio<String>(
              value: "Male",
              groupValue: gender,
              activeColor: Colors.white,
              onChanged:
                  _isSigningUp
                      ? null
                      : (value) {
                        setState(() {
                          gender = value;
                        });
                      },
            ),

            Text("male".tr(), style: const TextStyle(color: Colors.white)),

            const SizedBox(width: 20),

            Radio<String>(
              value: "Female",
              groupValue: gender,
              activeColor: Colors.white,
              onChanged:
                  _isSigningUp
                      ? null
                      : (value) {
                        setState(() {
                          gender = value;
                        });
                      },
            ),

            Text("female".tr(), style: const TextStyle(color: Colors.white)),
          ],
        ),

        const SizedBox(height: 16),

        labeledTextField(
          "date_of_birth_optional".tr(),
          dobController,
          Icons.calendar_month,
          readOnly: true,
          onTap: pickDOB,
        ),

        const SizedBox(height: 25),

        stepButtons(nextStep),
      ],
    );
  }

  // ================= STEP 2 =================

  Widget accountStep() {
    return Column(
      key: const ValueKey(2),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Center(
          child: Text(
            "create_account".tr(),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),

        const SizedBox(height: 25),

        labeledTextField(
          "email_address".tr(),
          emailController,
          Icons.email_outlined,
        ),

        const SizedBox(height: 16),

        labeledTextField(
          "password".tr(),
          passwordController,
          Icons.lock,
          isPassword: true,
        ),

        const SizedBox(height: 16),

        labeledTextField(
          "confirm_password".tr(),
          confirmPasswordController,
          Icons.lock_outline,
          isPassword: true,
          isConfirmPassword: true,
        ),

        const SizedBox(height: 16),

        Text(
          "phone_number".tr(),
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 12,
          ),
        ),

        const SizedBox(height: 6),

        IntlPhoneField(
          controller: phoneController,
          initialCountryCode: "PK",
          enabled: !_isSigningUp,
          style: const TextStyle(color: Colors.black87),
          decoration: modernInputDecoration(
            "enter_phone_number".tr(),
            Icons.phone,
          ),
        ),

        const SizedBox(height: 16),

        labeledTextField(
          "location".tr(),
          locationController,
          Icons.location_on,
        ),

        const SizedBox(height: 25),

        stepButtons(signUpUser, isFinal: true),
      ],
    );
  }

  // ================= TEXT FIELD =================

  Widget labeledTextField(
    String label,
    TextEditingController controller,
    IconData icon, {
    bool isPassword = false,
    bool isConfirmPassword = false,
    bool readOnly = false,
    VoidCallback? onTap,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 12,
          ),
        ),

        const SizedBox(height: 6),

        TextField(
          controller: controller,
          obscureText:
              isPassword
                  ? (isConfirmPassword
                      ? _obscureConfirmPassword
                      : _obscurePassword)
                  : false,
          readOnly: readOnly,
          onTap: onTap,
          enabled: !_isSigningUp,
          style: const TextStyle(color: Colors.black87),
          decoration: modernInputDecoration(
            label,
            icon,
            suffixIcon:
                isPassword
                    ? IconButton(
                      onPressed: () {
                        setState(() {
                          if (isConfirmPassword) {
                            _obscureConfirmPassword = !_obscureConfirmPassword;
                          } else {
                            _obscurePassword = !_obscurePassword;
                          }
                        });
                      },
                      icon: Icon(
                        (isConfirmPassword
                                ? _obscureConfirmPassword
                                : _obscurePassword)
                            ? Icons.visibility_off
                            : Icons.visibility,
                      ),
                    )
                    : null,
          ),
        ),
      ],
    );
  }

  // ================= BUTTONS =================

  Widget stepButtons(VoidCallback next, {bool isFinal = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        TextButton(
          onPressed: _isSigningUp ? null : previousStep,
          child: Text(
            "back".tr(),
            style: const TextStyle(color: Colors.white, fontSize: 16),
          ),
        ),

        ElevatedButton(
          onPressed: _isSigningUp ? null : next,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.green.shade600,
            padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          child:
              _isSigningUp
                  ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  )
                  : Text(
                    isFinal ? "sign_up".tr() : "next".tr(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
        ),
      ],
    );
  }
}
// import 'dart:convert';
// import 'dart:io';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:flutter/material.dart';
// import 'package:image_picker/image_picker.dart';
// import 'package:http/http.dart' as http;
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:smartcrop_care/view/login_screen.dart';

// class MultiStepSignup extends StatefulWidget {
//   const MultiStepSignup({super.key});

//   @override
//   State<MultiStepSignup> createState() => _MultiStepSignupState();
// }

// class _MultiStepSignupState extends State<MultiStepSignup> {
//   int currentStep = 1;
//   File? profileImage;
//   String? gender;
//   String? profession;
//   final picker = ImagePicker();
//   bool _isSigningUp = false;

//   final TextEditingController nameController = TextEditingController();
//   final TextEditingController dobController = TextEditingController();
//   final TextEditingController emailController = TextEditingController();
//   final TextEditingController passwordController = TextEditingController();
//   final TextEditingController confirmPasswordController =
//       TextEditingController();

//   final String imageBBApiKey = "945fe7ad4a38e69c9a69a295b9451504";

//   Future<void> pickImage() async {
//     if (_isSigningUp) return;

//     final pickedFile = await picker.pickImage(source: ImageSource.gallery);
//     if (pickedFile != null) {
//       setState(() => profileImage = File(pickedFile.path));
//     }
//   }

//   Future<void> pickDOB() async {
//     if (_isSigningUp) return;

//     FocusScope.of(context).unfocus();

//     DateTime? selected = await showDatePicker(
//       context: context,
//       firstDate: DateTime(1950),
//       lastDate: DateTime.now(),
//       initialDate: DateTime(2000),
//       builder: (context, child) => Theme(data: ThemeData.dark(), child: child!),
//     );

//     if (selected != null) {
//       dobController.text = "${selected.day}-${selected.month}-${selected.year}";
//     }
//   }

//   void nextStep() {
//     if (_isSigningUp) return;

//     if (currentStep == 1) {
//       if (nameController.text.isEmpty || gender == null) {
//         showError("Please fill all required fields.");
//         return;
//       }
//       setState(() => currentStep = 2);
//     } else if (currentStep == 2) {
//       if (profession == null) {
//         showError("Please select your profession.");
//         return;
//       }
//       setState(() => currentStep = 3);
//     }
//   }

//   void previousStep() {
//     if (_isSigningUp) return;

//     if (currentStep > 1) {
//       setState(() => currentStep--);
//     } else {
//       Navigator.pop(context);
//     }
//   }

//   Future<String> uploadToImageBB(File file) async {
//     try {
//       final bytes = await file.readAsBytes();
//       final base64Image = base64Encode(bytes);

//       final response = await http.post(
//         Uri.parse("https://api.imgbb.com/1/upload"),
//         body: {"key": imageBBApiKey, "image": base64Image},
//       );

//       if (response.statusCode == 200) {
//         final resp = jsonDecode(response.body);
//         return resp["data"]["display_url"] ?? "";
//       } else {
//         return "";
//       }
//     } catch (e) {
//       return "";
//     }
//   }

//   Future<bool> emailExists(String email) async {
//     final result =
//         await FirebaseFirestore.instance
//             .collection("users")
//             .where("email", isEqualTo: email.trim())
//             .get();

//     return result.docs.isNotEmpty;
//   }

//   Future<void> signUpUser() async {
//     if (_isSigningUp) return;
//     if (!_validateInputs()) return;

//     setState(() => _isSigningUp = true);

//     try {
//       if (await emailExists(emailController.text.trim())) {
//         showError("Email already registered. Please login.");
//         setState(() => _isSigningUp = false);
//         return;
//       }

//       final userCredential = await FirebaseAuth.instance
//           .createUserWithEmailAndPassword(
//             email: emailController.text.trim(),
//             password: passwordController.text.trim(),
//           );

//       String imageUrl = "";
//       if (profileImage != null) {
//         imageUrl = await uploadToImageBB(profileImage!);
//       }

//       await FirebaseFirestore.instance
//           .collection("users")
//           .doc(userCredential.user!.uid)
//           .set({
//             "uid": userCredential.user!.uid,
//             "name": nameController.text.trim(),
//             "email": emailController.text.trim(),
//             "gender": gender,
//             "dob": dobController.text.trim(),
//             "profession": profession,
//             "profileImage": imageUrl,
//             "createdAt": FieldValue.serverTimestamp(),
//           });

//       showSuccess("Account created successfully.");

//       if (mounted) {
//         Navigator.pushAndRemoveUntil(
//           context,
//           MaterialPageRoute(builder: (_) => const SmartCropCareLogin()),
//           (route) => false,
//         );
//       }
//     } on FirebaseAuthException catch (e) {
//       if (e.code == "email-already-in-use") {
//         showError("Email already in use.");
//       } else if (e.code == "weak-password") {
//         showError("Weak password, use 6+ characters.");
//       } else {
//         showError(e.message ?? "Signup failed.");
//       }
//       setState(() => _isSigningUp = false);
//     } catch (e) {
//       showError("Something went wrong: $e");
//       setState(() => _isSigningUp = false);
//     }
//   }

//   bool _validateInputs() {
//     if (nameController.text.isEmpty || gender == null) {
//       showError("Enter name & gender.");
//       return false;
//     }
//     if (profession == null) {
//       showError("Select profession.");
//       return false;
//     }
//     if (emailController.text.isEmpty ||
//         passwordController.text.isEmpty ||
//         confirmPasswordController.text.isEmpty) {
//       showError("Fill all account fields.");
//       return false;
//     }
//     if (passwordController.text != confirmPasswordController.text) {
//       showError("Passwords do not match.");
//       return false;
//     }
//     if (passwordController.text.length < 6) {
//       showError("Password must be at least 6 characters.");
//       return false;
//     }
//     return true;
//   }

//   void showError(String msg) {
//     ScaffoldMessenger.of(
//       context,
//     ).showSnackBar(SnackBar(content: Text(msg), backgroundColor: Colors.red));
//   }

//   void showSuccess(String msg) {
//     ScaffoldMessenger.of(
//       context,
//     ).showSnackBar(SnackBar(content: Text(msg), backgroundColor: Colors.green));
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: Stack(
//         fit: StackFit.expand,
//         children: [
//           Image.asset("images/new_reduce.jpg", fit: BoxFit.cover),
//           Container(color: Colors.black.withOpacity(0.4)),

//           SafeArea(
//             child: Center(
//               child: SingleChildScrollView(
//                 padding: const EdgeInsets.all(25),
//                 child: AnimatedSwitcher(
//                   duration: const Duration(milliseconds: 300),
//                   child: getStepUI(),
//                 ),
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget getStepUI() {
//     if (currentStep == 1) return personalInfoStep();
//     if (currentStep == 2) return professionStep();
//     return accountStep();
//   }

//   // ---------------- STEP 1 ----------------
//   Widget personalInfoStep() {
//     return Column(
//       key: const ValueKey(1),
//       crossAxisAlignment: CrossAxisAlignment.start,
//       mainAxisSize: MainAxisSize.min,
//       children: [
//         const Center(
//           child: Text(
//             "Personal Information",
//             style: TextStyle(
//               color: Colors.white,
//               fontSize: 28,
//               fontWeight: FontWeight.bold,
//             ),
//           ),
//         ),
//         const SizedBox(height: 25),

//         Center(
//           child: GestureDetector(
//             onTap: _isSigningUp ? null : pickImage,
//             child: CircleAvatar(
//               radius: 50,
//               backgroundColor: Colors.white.withOpacity(0.2),
//               backgroundImage:
//                   profileImage != null ? FileImage(profileImage!) : null,
//               child:
//                   profileImage == null
//                       ? const Icon(
//                         Icons.person,
//                         size: 50,
//                         color: Colors.white70,
//                       )
//                       : null,
//             ),
//           ),
//         ),

//         const SizedBox(height: 30),

//         labeledField("Full Name", nameController, Icons.person),
//         const SizedBox(height: 20),

//         const Text(
//           "Gender",
//           style: TextStyle(
//             color: Colors.white,
//             fontSize: 16,
//             fontWeight: FontWeight.bold,
//           ),
//         ),
//         const SizedBox(height: 10),
//         Row(
//           children: [
//             Radio<String>(
//               value: "Male",
//               groupValue: gender,
//               activeColor: Colors.white,
//               onChanged:
//                   _isSigningUp ? null : (v) => setState(() => gender = v),
//             ),
//             const Text("Male", style: TextStyle(color: Colors.white)),
//             const SizedBox(width: 20),
//             Radio<String>(
//               value: "Female",
//               groupValue: gender,
//               activeColor: Colors.white,
//               onChanged:
//                   _isSigningUp ? null : (v) => setState(() => gender = v),
//             ),
//             const Text("Female", style: TextStyle(color: Colors.white)),
//           ],
//         ),

//         const SizedBox(height: 20),

//         labeledField(
//           "Date of Birth (Optional)",
//           dobController,
//           Icons.calendar_month,
//           readOnly: true,
//           onTap: _isSigningUp ? null : pickDOB,
//         ),

//         const SizedBox(height: 40),

//         stepButtons(nextStep),
//       ],
//     );
//   }

//   Widget professionStep() {
//     return Column(
//       key: const ValueKey(2),
//       crossAxisAlignment: CrossAxisAlignment.start,
//       mainAxisSize: MainAxisSize.min,
//       children: [
//         const Center(
//           child: Text(
//             "What is your Profession?",
//             style: TextStyle(
//               color: Colors.white,
//               fontSize: 25,
//               fontWeight: FontWeight.bold,
//             ),
//           ),
//         ),
//         const SizedBox(height: 30),

//         Container(
//           width: double.infinity,
//           margin: const EdgeInsets.only(bottom: 15),
//           child: Card(
//             color:
//                 profession == "Farmer"
//                     ? Colors.green.withOpacity(0.3)
//                     : Colors.white.withOpacity(0.1),
//             shape: RoundedRectangleBorder(
//               borderRadius: BorderRadius.circular(12),
//               side: BorderSide(
//                 color:
//                     profession == "Farmer" ? Colors.green : Colors.transparent,
//                 width: 2,
//               ),
//             ),
//             child: RadioListTile<String>(
//               activeColor: Colors.white,
//               title: const Text(
//                 "Farmer",
//                 style: TextStyle(color: Colors.white, fontSize: 18),
//               ),
//               value: "Farmer",
//               groupValue: profession,
//               onChanged:
//                   _isSigningUp ? null : (v) => setState(() => profession = v),
//             ),
//           ),
//         ),

//         Container(
//           width: double.infinity,
//           margin: const EdgeInsets.only(bottom: 15),
//           child: Card(
//             color:
//                 profession == "Agent"
//                     ? Colors.green.withOpacity(0.3)
//                     : Colors.white.withOpacity(0.1),
//             shape: RoundedRectangleBorder(
//               borderRadius: BorderRadius.circular(12),
//               side: BorderSide(
//                 color:
//                     profession == "Agent" ? Colors.green : Colors.transparent,
//                 width: 2,
//               ),
//             ),
//             child: RadioListTile<String>(
//               activeColor: Colors.white,
//               title: const Text(
//                 "Agent",
//                 style: TextStyle(color: Colors.white, fontSize: 18),
//               ),
//               value: "Agent",
//               groupValue: profession,
//               onChanged:
//                   _isSigningUp ? null : (v) => setState(() => profession = v),
//             ),
//           ),
//         ),

//         const SizedBox(height: 40),
//         stepButtons(nextStep),
//       ],
//     );
//   }

//   Widget accountStep() {
//     return Column(
//       key: const ValueKey(3),
//       crossAxisAlignment: CrossAxisAlignment.start,
//       mainAxisSize: MainAxisSize.min,
//       children: [
//         const Center(
//           child: Text(
//             "Create Account",
//             style: TextStyle(
//               color: Colors.white,
//               fontSize: 28,
//               fontWeight: FontWeight.bold,
//             ),
//           ),
//         ),
//         const SizedBox(height: 30),

//         labeledField("Email Address", emailController, Icons.email),
//         const SizedBox(height: 20),
//         labeledField(
//           "Password",
//           passwordController,
//           Icons.lock,
//           isPassword: true,
//         ),
//         const SizedBox(height: 20),
//         labeledField(
//           "Confirm Password",
//           confirmPasswordController,
//           Icons.lock_person,
//           isPassword: true,
//         ),

//         const SizedBox(height: 40),
//         stepButtons(signUpUser, isFinal: true),
//       ],
//     );
//   }

//   Widget labeledField(
//     String label,
//     TextEditingController controller,
//     IconData icon, {
//     bool isPassword = false,
//     bool readOnly = false,
//     VoidCallback? onTap,
//   }) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text(
//           label,
//           style: const TextStyle(
//             color: Colors.white,
//             fontSize: 16,
//             fontWeight: FontWeight.bold,
//           ),
//         ),
//         const SizedBox(height: 8),
//         TextField(
//           controller: controller,
//           obscureText: isPassword,
//           readOnly: readOnly,
//           onTap: onTap,
//           enabled: !_isSigningUp,
//           style: const TextStyle(color: Colors.white),
//           decoration: InputDecoration(
//             prefixIcon: Icon(icon, color: Colors.white),
//             hintText: label,
//             hintStyle: const TextStyle(color: Colors.white70),
//             filled: true,
//             fillColor: Colors.white.withOpacity(0.2),
//             border: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(12),
//               borderSide: BorderSide.none,
//             ),
//             contentPadding: const EdgeInsets.symmetric(
//               horizontal: 16,
//               vertical: 14,
//             ),
//           ),
//         ),
//       ],
//     );
//   }

//   Widget stepButtons(VoidCallback next, {bool isFinal = false}) {
//     return Row(
//       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//       children: [
//         TextButton(
//           onPressed: _isSigningUp ? null : previousStep,
//           child: const Text(
//             "Back",
//             style: TextStyle(color: Colors.white, fontSize: 16),
//           ),
//         ),
//         ElevatedButton(
//           onPressed: _isSigningUp ? null : next,
//           style: ElevatedButton.styleFrom(
//             backgroundColor: const Color(0xFF4CAF50),
//             padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 16),
//             shape: RoundedRectangleBorder(
//               borderRadius: BorderRadius.circular(12),
//             ),
//           ),
//           child: Text(
//             isFinal ? "Sign Up" : "Next",
//             style: const TextStyle(
//               fontSize: 16,
//               fontWeight: FontWeight.bold,
//               color: Colors.white,
//             ),
//           ),
//         ),
//       ],
//     );
//   }
// }
