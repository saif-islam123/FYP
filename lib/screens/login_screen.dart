// login_screen.dart
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';

import 'package:smartcrop_care/screens/bottom_nav.dart';
import 'package:smartcrop_care/screens/forget_password.dart';
import 'package:smartcrop_care/screens/signup_screen.dart';

class SmartCropCareLogin extends StatefulWidget {
  const SmartCropCareLogin({super.key});

  @override
  State<SmartCropCareLogin> createState() => _SmartCropCareLoginState();
}

class _SmartCropCareLoginState extends State<SmartCropCareLogin> {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  bool _obscurePassword = true;
  bool _isLoggingIn = false;

  Future<void> _signIn() async {
    if (_isLoggingIn) return;

    final email = emailController.text.trim();
    final password = passwordController.text.trim();

    if (email.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("fill_fields".tr()),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => _isLoggingIn = true);

    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const BottomNavBar()),
        );
      }
    } on FirebaseAuthException catch (e) {
      String msg = switch (e.code) {
        'user-not-found' => "email_not_registered".tr(),
        'wrong-password' => "wrong_password".tr(),
        'invalid-email' => "invalid_email".tr(),
        'user-disabled' => "user_disabled".tr(),
        _ => "login_failed".tr(),
      };

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(msg), backgroundColor: Colors.red));
    } finally {
      if (mounted) setState(() => _isLoggingIn = false);
    }
  }

  InputDecoration modernInputDecoration(String hint, IconData icon) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(fontSize: 14, color: Colors.black54),
      prefixIcon: Icon(icon, color: Colors.green, size: 20),
      filled: true,
      fillColor: Colors.white.withOpacity(0.9),
      contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.green, width: 1.5),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset('images/new_reduce.jpg', fit: BoxFit.cover),
          Container(color: Colors.black.withOpacity(0.35)),

          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 25),
                child: Column(
                  children: [
                    const SizedBox(height: 20),

                    /// Title
                    Text(
                      "welcome_back".tr(),
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),

                    const SizedBox(height: 6),

                    Text(
                      "login_subtitle".tr(),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 14,
                        color: Colors.white70,
                      ),
                    ),

                    const SizedBox(height: 30),

                    /// Email
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "email".tr(),
                          style: const TextStyle(color: Colors.white),
                        ),
                        const SizedBox(height: 6),
                        TextField(
                          controller: emailController,
                          keyboardType: TextInputType.emailAddress,
                          decoration: modernInputDecoration(
                            "enter_email".tr(),
                            Icons.email_outlined,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),

                    /// Password
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "password".tr(),
                          style: const TextStyle(color: Colors.white),
                        ),
                        const SizedBox(height: 6),
                        TextField(
                          controller: passwordController,
                          obscureText: _obscurePassword,
                          decoration: modernInputDecoration(
                            "enter_password".tr(),
                            Icons.lock_outline,
                          ).copyWith(
                            suffixIcon: IconButton(
                              icon: Icon(
                                _obscurePassword
                                    ? Icons.visibility_off
                                    : Icons.visibility,
                                color: Colors.green,
                              ),
                              onPressed: () {
                                setState(() {
                                  _obscurePassword = !_obscurePassword;
                                });
                              },
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 10),

                    /// Forgot Password
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => ForgotPassword()),
                          );
                        },
                        child: Text(
                          "forgot_password".tr(),
                          style: const TextStyle(color: Colors.white),
                        ),
                      ),
                    ),

                    const SizedBox(height: 16),

                    /// Sign In Button
                    ElevatedButton(
                      onPressed: _isLoggingIn ? null : _signIn,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        minimumSize: const Size(double.infinity, 45),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child:
                          _isLoggingIn
                              ? const CircularProgressIndicator(
                                color: Colors.white,
                              )
                              : Text("sign_in".tr()),
                    ),

                    const SizedBox(height: 20),

                    /// Sign Up
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          "no_account".tr(),
                          style: const TextStyle(color: Colors.white70),
                        ),
                        TextButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const MultiStepSignup(),
                              ),
                            );
                          },
                          child: Text("sign_up".tr()),
                        ),
                      ],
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
}
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: Stack(
//         fit: StackFit.expand,
//         children: [
//           Image.asset('images/new_reduce.jpg', fit: BoxFit.cover),
//           Container(color: Colors.black.withOpacity(0.5)),

//           /// 🔙 BACK BUTTON
//           Positioned(
//             top: 40,
//             left: 15,
//             child: IconButton(
//               icon: const Icon(Icons.arrow_back, color: Colors.white, size: 28),
//               onPressed: () => Navigator.pop(context),
//             ),
//           ),

//           Center(
//             child: SingleChildScrollView(
//               padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 40),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   const Center(
//                     child: Text(
//                       "Welcome",
//                       style: TextStyle(
//                         color: Colors.white,
//                         fontSize: 32,
//                         fontWeight: FontWeight.bold,
//                       ),
//                     ),
//                   ),
//                   const SizedBox(height: 8),
//                   const Center(
//                     child: Text(
//                       "Manage your crops smartly with SmartCrop Care",
//                       style: TextStyle(color: Colors.white70),
//                       textAlign: TextAlign.center,
//                     ),
//                   ),

//                   const SizedBox(height: 50),

//                   const Text(
//                     "Email",
//                     style: TextStyle(
//                       color: Colors.white,
//                       fontWeight: FontWeight.bold,
//                       fontSize: 15,
//                     ),
//                   ),
//                   const SizedBox(height: 8),
//                   TextField(
//                     controller: emailController,
//                     style: const TextStyle(color: Colors.white),
//                     decoration: InputDecoration(
//                       hintText: "Enter your Email",
//                       hintStyle: const TextStyle(color: Colors.white70),
//                       prefixIcon: const Icon(
//                         Icons.email_outlined,
//                         color: Colors.white,
//                       ),
//                       filled: true,
//                       fillColor: Colors.green.shade700.withOpacity(
//                         0.2,
//                       ), // subtle green fill
//                       border: OutlineInputBorder(
//                         borderRadius: BorderRadius.circular(15),
//                         borderSide: BorderSide(
//                           color: Colors.green.shade400,
//                           width: 1.5,
//                         ),
//                       ),
//                       enabledBorder: OutlineInputBorder(
//                         borderRadius: BorderRadius.circular(15),
//                         borderSide: BorderSide(
//                           color: Colors.green.shade400,
//                           width: 1.2,
//                         ),
//                       ),
//                       focusedBorder: OutlineInputBorder(
//                         borderRadius: BorderRadius.circular(15),
//                         borderSide: BorderSide(
//                           color: Colors.green.shade800,
//                           width: 2,
//                         ), // darker green on focus
//                       ),
//                     ),
//                   ),

//                   const SizedBox(height: 20),

//                   const Text(
//                     "Password",
//                     style: TextStyle(
//                       color: Colors.white,
//                       fontWeight: FontWeight.bold,
//                       fontSize: 15,
//                     ),
//                   ),
//                   const SizedBox(height: 8),
//                   TextField(
//                     controller: passwordController,
//                     obscureText: _obscurePassword,
//                     style: const TextStyle(color: Colors.white),
//                     decoration: InputDecoration(
//                       hintText: "Enter your Password",
//                       hintStyle: const TextStyle(color: Colors.white70),
//                       prefixIcon: const Icon(
//                         Icons.lock_outline,
//                         color: Colors.white,
//                       ),
//                       suffixIcon: IconButton(
//                         icon: Icon(
//                           _obscurePassword
//                               ? Icons.visibility_off
//                               : Icons.visibility,
//                           color: Colors.white70,
//                         ),
//                         onPressed:
//                             () => setState(
//                               () => _obscurePassword = !_obscurePassword,
//                             ),
//                       ),
//                       filled: true,
//                       fillColor: Colors.green.shade700.withOpacity(0.2),
//                       border: OutlineInputBorder(
//                         borderRadius: BorderRadius.circular(15),
//                         borderSide: BorderSide(
//                           color: Colors.green.shade400,
//                           width: 1.5,
//                         ),
//                       ),
//                       enabledBorder: OutlineInputBorder(
//                         borderRadius: BorderRadius.circular(15),
//                         borderSide: BorderSide(
//                           color: Colors.green.shade400,
//                           width: 1.2,
//                         ),
//                       ),
//                       focusedBorder: OutlineInputBorder(
//                         borderRadius: BorderRadius.circular(15),
//                         borderSide: BorderSide(
//                           color: Colors.green.shade800,
//                           width: 2,
//                         ),
//                       ),
//                     ),
//                   ),
//                   const SizedBox(height: 10),
//                   Align(
//                     alignment: Alignment.centerRight,
//                     child: TextButton(
//                       onPressed: () {
//                         Navigator.push(
//                           context,
//                           MaterialPageRoute(
//                             builder: (context) => ForgotPassword(),
//                           ),
//                         );
//                       },
//                       child: const Text(
//                         "Forgot Password?",
//                         style: TextStyle(color: Colors.white70),
//                       ),
//                     ),
//                   ),

//                   const SizedBox(height: 15),

//                   ElevatedButton(
//                     onPressed: _isLoggingIn ? null : _signIn,
//                     style: ElevatedButton.styleFrom(
//                       backgroundColor: const Color(0xFF4CAF50),
//                       minimumSize: const Size(double.infinity, 55),
//                       shape: RoundedRectangleBorder(
//                         borderRadius: BorderRadius.circular(10),
//                       ),
//                     ),
//                     child:
//                         _isLoggingIn
//                             ? const SizedBox(
//                               height: 20,
//                               width: 20,
//                               child: CircularProgressIndicator(
//                                 strokeWidth: 2,
//                                 valueColor: AlwaysStoppedAnimation(
//                                   Colors.white,
//                                 ),
//                               ),
//                             )
//                             : const Text(
//                               "Sign In",
//                               style: TextStyle(
//                                 fontSize: 18,
//                                 fontWeight: FontWeight.bold,
//                                 color: Colors.white,
//                               ),
//                             ),
//                   ),

//                   const SizedBox(height: 20),

//                   Center(
//                     child: Row(
//                       mainAxisAlignment: MainAxisAlignment.center,
//                       children: [
//                         const Text(
//                           "Don't have an account?",
//                           style: TextStyle(color: Colors.white70),
//                         ),
//                         TextButton(
//                           onPressed:
//                               _isLoggingIn
//                                   ? null
//                                   : () {
//                                     Navigator.push(
//                                       context,
//                                       MaterialPageRoute(
//                                         builder:
//                                             (context) =>
//                                                 const MultiStepSignup(),
//                                       ),
//                                     );
//                                   },
//                           child: const Text(
//                             "Sign Up",
//                             style: TextStyle(
//                               color: Colors.white,
//                               fontWeight: FontWeight.bold,
//                             ),
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
