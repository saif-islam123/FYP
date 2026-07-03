import 'dart:convert';
import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'package:easy_localization/easy_localization.dart';

import 'community_screen.dart';

class CreatePostScreen extends StatefulWidget {
  const CreatePostScreen({super.key});

  @override
  State<CreatePostScreen> createState() => _CreatePostScreenState();
}

class _CreatePostScreenState extends State<CreatePostScreen> {
  final TextEditingController titleController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();
  File? imageFile;
  bool loading = false;

  final String imgbbApi = "63d0f00d96d415f90050ef37ab8a0330";

  /// PICK IMAGE
  Future pickImage() async {
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (picked != null) {
      setState(() {
        imageFile = File(picked.path);
      });
    }
  }

  /// UPLOAD IMAGE TO IMGBB
  Future<String> uploadImage(File image) async {
    final bytes = await image.readAsBytes();
    String base64Image = base64Encode(bytes);

    final response = await http.post(
      Uri.parse("https://api.imgbb.com/1/upload?key=$imgbbApi"),
      body: {"image": base64Image},
    );

    final data = jsonDecode(response.body);
    return data["data"]["url"];
  }

  /// CREATE POST
  Future createPost() async {
    if (imageFile == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("please_select_image".tr())));
      return;
    }

    setState(() {
      loading = true;
    });

    final uid = FirebaseAuth.instance.currentUser!.uid;
    final userDoc =
        await FirebaseFirestore.instance.collection('users').doc(uid).get();
    final userData = userDoc.data()!;

    String imageUrl = await uploadImage(imageFile!);

    await FirebaseFirestore.instance.collection('posts').add({
      "uid": uid,
      "userName": userData["name"],
      "userImage": userData["profileImage"],
      "postImage": imageUrl,
      "title": titleController.text,
      "description": descriptionController.text,
      "likes": [],
      "createdAt": FieldValue.serverTimestamp(),
    });

    setState(() {
      loading = false;
    });

    // Navigate back to CommunityScreen
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const CommunityScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF5F6FA),

      /// APP BAR WITHOUT POP BUTTON
      appBar: AppBar(
        title: Text(
          "create_post".tr(),
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.green,
        automaticallyImplyLeading: false,
        centerTitle: true,
      ),

      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              /// IMAGE TITLE
              Text(
                "crop_image".tr(),
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),

              /// IMAGE PICKER
              GestureDetector(
                onTap: pickImage,
                child: Container(
                  height: 200,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade200,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child:
                      imageFile == null
                          ? Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.add_a_photo, size: 40),
                              const SizedBox(height: 8),
                              Text(
                                "tap_to_select_image".tr(),
                                style: TextStyle(color: Colors.grey[600]),
                              ),
                            ],
                          )
                          : ClipRRect(
                            borderRadius: BorderRadius.circular(20),
                            child: Image.file(imageFile!, fit: BoxFit.cover),
                          ),
                ),
              ),

              const SizedBox(height: 20),

              /// POST TITLE
              Text(
                "post_title".tr(),
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),

              TextField(
                controller: titleController,
                decoration: InputDecoration(
                  hintText: "enter_title_hint".tr(),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              /// POST DESCRIPTION
              Text(
                "description".tr(),
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),

              TextField(
                controller: descriptionController,
                maxLines: 4,
                decoration: InputDecoration(
                  hintText: "write_description_hint".tr(),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
              ),

              const SizedBox(height: 30),

              /// POST BUTTON
              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                  onPressed: createPost,
                  child:
                      loading
                          ? const CircularProgressIndicator(color: Colors.white)
                          : Text(
                            "post_update".tr(),
                            style: const TextStyle(
                              fontSize: 18,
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
    );
  }
}
