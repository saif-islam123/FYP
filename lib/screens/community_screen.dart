import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:smartcrop_care/screens/coment_screen.dart';
import 'package:smartcrop_care/screens/post_creat_screen.dart';

class CommunityScreen extends StatelessWidget {
  const CommunityScreen({super.key});

  void toggleLike(String postId, List likes) async {
    final uid = FirebaseAuth.instance.currentUser!.uid;

    if (likes.contains(uid)) {
      await FirebaseFirestore.instance.collection("posts").doc(postId).update({
        "likes": FieldValue.arrayRemove([uid]),
      });
    } else {
      await FirebaseFirestore.instance.collection("posts").doc(postId).update({
        "likes": FieldValue.arrayUnion([uid]),
      });
    }
  }

  void deletePost(BuildContext context, String postId) async {
    await FirebaseFirestore.instance.collection("posts").doc(postId).delete();

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text("post_deleted".tr())));
  }

  void openComments(BuildContext context, String postId) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => CommentSection(postId: postId),
    );
  }

  String formatDate(Timestamp timestamp, Locale locale) {
    final date = timestamp.toDate();

    if (locale.languageCode == 'ur') {
      // Urdu date format
      final months = [
        'جنوری',
        'فروری',
        'مارچ',
        'اپریل',
        'مئی',
        'جون',
        'جولائی',
        'اگست',
        'ستمبر',
        'اکتوبر',
        'نومبر',
        'دسمبر',
      ];
      final day = date.day;
      final month = months[date.month - 1];
      final year = date.year;
      int hour = date.hour;
      final minute = date.minute.toString().padLeft(2, '0');
      String ampm;

      if (hour == 0) {
        hour = 12;
        ampm = 'رات';
      } else if (hour < 12) {
        ampm = 'صبح';
      } else if (hour == 12) {
        ampm = 'دوپہر';
      } else {
        hour = hour - 12;
        ampm = 'شام';
      }

      return '$day $month $year • $hour:$minute $ampm';
    } else {
      // English date format
      return DateFormat('dd MMM yyyy • hh:mm a').format(date);
    }
  }

  void showPostOptions(BuildContext context, String postId) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(15),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 40,
                  height: 5,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                const SizedBox(height: 15),

                ListTile(
                  leading: const Icon(Icons.delete, color: Colors.red),
                  title: Text("delete_post".tr()),
                  onTap: () {
                    Navigator.pop(context);
                    deletePost(context, postId);
                  },
                ),

                ListTile(
                  leading: const Icon(Icons.close),
                  title: Text("cancel".tr()),
                  onTap: () => Navigator.pop(context),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  /// REAL COMMENT COUNT STREAM
  Stream<int> getCommentCount(String postId) {
    return FirebaseFirestore.instance
        .collection("posts")
        .doc(postId)
        .collection("comments")
        .snapshots()
        .map((snapshot) => snapshot.docs.length);
  }

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    final currentLocale = context.locale;

    return Scaffold(
      backgroundColor: Colors.grey[100],

      appBar: AppBar(
        backgroundColor: Colors.green,
        elevation: 0,
        title: Text(
          "community".tr(),
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w400,
          ),
        ),
        centerTitle: true,
        automaticallyImplyLeading: false, // This removes the back button
      ),

      body: Column(
        children: [
          /// CREATE POST
          Container(
            padding: const EdgeInsets.all(12),
            margin: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(15),
            ),
            child: Row(
              children: [
                const CircleAvatar(
                  backgroundColor: Colors.green,
                  child: Icon(Icons.person, color: Colors.white),
                ),
                const SizedBox(width: 10),

                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const CreatePostScreen(),
                        ),
                      );
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 15,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.grey[200],
                        borderRadius: BorderRadius.circular(25),
                      ),
                      child: Text("share_crop_update".tr()),
                    ),
                  ),
                ),
              ],
            ),
          ),

          /// POSTS LIST
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream:
                  FirebaseFirestore.instance
                      .collection("posts")
                      .orderBy("createdAt", descending: true)
                      .snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final posts = snapshot.data!.docs;

                if (posts.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.post_add, size: 64, color: Colors.grey[400]),
                        const SizedBox(height: 16),
                        Text(
                          "no_posts_yet".tr(),
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.grey[600],
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          "be_first_to_share".tr(),
                          style: TextStyle(color: Colors.grey[500]),
                        ),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  itemCount: posts.length,
                  itemBuilder: (context, index) {
                    final data = posts[index];
                    final likes = data["likes"] ?? [];

                    return Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      color: Colors.white,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          /// HEADER
                          ListTile(
                            leading: CircleAvatar(
                              radius: 22,
                              backgroundImage: NetworkImage(data["userImage"]),
                            ),
                            title: Text(
                              data["userName"],
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            subtitle: Text(
                              formatDate(data["createdAt"], currentLocale),
                            ),
                            trailing:
                                data["uid"] == uid
                                    ? IconButton(
                                      icon: const Icon(Icons.more_vert),
                                      onPressed:
                                          () =>
                                              showPostOptions(context, data.id),
                                    )
                                    : null,
                          ),

                          /// DESCRIPTION (User content - stays as is)
                          if (data["description"] != null &&
                              data["description"] != "")
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 15,
                              ),
                              child: Text(data["description"]),
                            ),

                          const SizedBox(height: 10),

                          /// IMAGE
                          if (data["postImage"] != null &&
                              data["postImage"] != "")
                            Image.network(
                              data["postImage"],
                              height: 240,
                              width: double.infinity,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) {
                                return Container(
                                  height: 240,
                                  color: Colors.grey[300],
                                  child: const Center(child: Icon(Icons.error)),
                                );
                              },
                            ),

                          const SizedBox(height: 10),

                          /// LIKE + COMMENT COUNT (REAL)
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 15),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: [
                                    Icon(
                                      Icons.favorite,
                                      size: 16,
                                      color: Colors.grey[600],
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      "${likes.length} ${"likes".tr()}",
                                      style: TextStyle(
                                        fontWeight: FontWeight.w500,
                                        color: Colors.grey[700],
                                      ),
                                    ),
                                  ],
                                ),

                                /// REAL COMMENT COUNT
                                StreamBuilder<int>(
                                  stream: getCommentCount(data.id),
                                  builder: (context, snapshot) {
                                    final count = snapshot.data ?? 0;

                                    return Row(
                                      children: [
                                        Icon(
                                          Icons.comment_outlined,
                                          size: 16,
                                          color: Colors.grey[600],
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          "$count ${"comments".tr()}",
                                          style: TextStyle(
                                            color: Colors.grey[700],
                                          ),
                                        ),
                                      ],
                                    );
                                  },
                                ),
                              ],
                            ),
                          ),

                          const Divider(height: 20, indent: 15, endIndent: 15),

                          /// ACTIONS
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              TextButton.icon(
                                onPressed: () => toggleLike(data.id, likes),
                                icon: Icon(
                                  likes.contains(uid)
                                      ? Icons.favorite
                                      : Icons.favorite_border,
                                  color: Colors.green,
                                  size: 20,
                                ),
                                label: Text(
                                  "like".tr(),
                                  style: TextStyle(color: Colors.grey[700]),
                                ),
                              ),

                              TextButton.icon(
                                onPressed: () => openComments(context, data.id),
                                icon: Icon(
                                  Icons.comment_outlined,
                                  color: Colors.green,
                                  size: 20,
                                ),
                                label: Text(
                                  "comment".tr(),
                                  style: TextStyle(color: Colors.grey[700]),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
