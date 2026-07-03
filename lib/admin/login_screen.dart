import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:smartcrop_care/admin/admin_dashboard.dart';
import 'package:smartcrop_care/admin/signup_screen.dart';

class AdminLoginScreen extends StatefulWidget {
  const AdminLoginScreen({super.key});

  @override
  State<AdminLoginScreen> createState() => _AdminLoginScreenState();
}

class _AdminLoginScreenState extends State<AdminLoginScreen> {
  final TextEditingController emailController = TextEditingController();

  final TextEditingController passwordController = TextEditingController();

  bool _obscurePassword = true;
  bool _isLoading = false;

  Future<void> loginAdmin() async {
    if (_isLoading) return;

    final email = emailController.text.trim();
    final password = passwordController.text.trim();

    if (email.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please enter email and password"),
          backgroundColor: Colors.red,
        ),
      );

      return;
    }

    setState(() => _isLoading = true);

    try {
      /// LOGIN ADMIN

      UserCredential userCredential = await FirebaseAuth.instance
          .signInWithEmailAndPassword(email: email, password: password);

      /// CHECK ADMIN EXISTS

      final adminDoc =
          await FirebaseFirestore.instance
              .collection("admins")
              .doc(userCredential.user!.uid)
              .get();

      if (!adminDoc.exists) {
        await FirebaseAuth.instance.signOut();

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("Access Denied! Not an admin account."),
              backgroundColor: Colors.red,
            ),
          );
        }

        return;
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Admin Login Successful"),
            backgroundColor: Colors.green,
          ),
        );

        /// NAVIGATE TO ADMIN DASHBOARD

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const AdminDashboardScreen()),
        );
      }
    } on FirebaseAuthException catch (e) {
      String message = "Login Failed";

      switch (e.code) {
        case 'user-not-found':
          message = "Admin not found";
          break;

        case 'wrong-password':
          message = "Wrong password";
          break;

        case 'invalid-email':
          message = "Invalid email";
          break;

        case 'invalid-credential':
          message = "Invalid email or password";
          break;

        default:
          message = e.message ?? "Login Error";
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(message), backgroundColor: Colors.red),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error: $e"), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  InputDecoration modernInputDecoration(String hint, IconData icon) {
    return InputDecoration(
      hintText: hint,

      hintStyle: const TextStyle(fontSize: 14, color: Colors.black54),

      prefixIcon: Icon(icon, color: Colors.green[700]),

      filled: true,

      fillColor: Colors.white.withOpacity(0.9),

      contentPadding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),

      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),

        borderSide: BorderSide.none,
      ),

      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),

        borderSide: BorderSide(color: Colors.green.shade700, width: 1.5),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,

        children: [
          /// BACKGROUND IMAGE
          Image.asset("images/new_reduce.jpg", fit: BoxFit.cover),

          /// DARK OVERLAY
          Container(color: Colors.black.withOpacity(0.4)),

          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 25),

                child: Column(
                  children: [
                    /// LOGO
                    Container(
                      height: 90,
                      width: 90,

                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFFA8E6CF), Color(0xFF56C596)],
                        ),

                        borderRadius: BorderRadius.circular(24),
                      ),

                      child: const Icon(
                        Icons.admin_panel_settings,
                        color: Colors.white,
                        size: 45,
                      ),
                    ),

                    const SizedBox(height: 25),

                    /// TITLE
                    const Text(
                      "Admin Login",

                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 30,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 8),

                    const Text(
                      "Login to Smart Crop Care Admin Panel",

                      style: TextStyle(color: Colors.white70),
                    ),

                    const SizedBox(height: 35),

                    /// EMAIL LABEL
                    const Align(
                      alignment: Alignment.centerLeft,

                      child: Text(
                        "Admin Email",

                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),

                    const SizedBox(height: 8),

                    /// EMAIL FIELD
                    TextField(
                      controller: emailController,

                      keyboardType: TextInputType.emailAddress,

                      decoration: modernInputDecoration(
                        "Enter admin email",
                        Icons.email_outlined,
                      ),
                    ),

                    const SizedBox(height: 20),

                    /// PASSWORD LABEL
                    const Align(
                      alignment: Alignment.centerLeft,

                      child: Text(
                        "Password",

                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),

                    const SizedBox(height: 8),

                    /// PASSWORD FIELD
                    TextField(
                      controller: passwordController,

                      obscureText: _obscurePassword,

                      decoration: modernInputDecoration(
                        "Enter password",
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

                    const SizedBox(height: 30),

                    /// LOGIN BUTTON
                    ElevatedButton(
                      onPressed: _isLoading ? null : loginAdmin,

                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green.shade600,

                        minimumSize: const Size(double.infinity, 55),

                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),

                        elevation: 5,
                      ),

                      child:
                          _isLoading
                              ? const SizedBox(
                                height: 22,
                                width: 22,

                                child: CircularProgressIndicator(
                                  strokeWidth: 2,

                                  color: Colors.white,
                                ),
                              )
                              : const Text(
                                "Admin Login",

                                style: TextStyle(
                                  color: Colors.white,

                                  fontSize: 17,

                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                    ),

                    const SizedBox(height: 20),

                    /// SIGNUP
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,

                      children: [
                        const Text(
                          "Admin not registered?",

                          style: TextStyle(color: Colors.white70),
                        ),

                        TextButton(
                          onPressed: () {
                            Navigator.push(
                              context,

                              MaterialPageRoute(
                                builder: (context) => const AdminSignupScreen(),
                              ),
                            );
                          },

                          child: const Text(
                            "Sign Up",

                            style: TextStyle(
                              color: Colors.white,

                              fontWeight: FontWeight.bold,
                            ),
                          ),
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
