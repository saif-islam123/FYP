import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

// ─────────────────────────────────────────────
//  HOW TO OPEN (call from any parent widget):
//
//  showModalBottomSheet(
//    context: context,
//    isScrollControlled: true,
//    backgroundColor: Colors.transparent,
//    builder: (_) => CommentSection(postId: post.id),
//  );
// ─────────────────────────────────────────────

class CommentSection extends StatefulWidget {
  final String postId;
  const CommentSection({super.key, required this.postId});

  @override
  State<CommentSection> createState() => _CommentSectionState();
}

class _CommentSectionState extends State<CommentSection>
    with SingleTickerProviderStateMixin {
  // ── controllers ──────────────────────────────
  final TextEditingController _ctrl = TextEditingController();
  final FocusNode _focus = FocusNode();
  final ScrollController _scroll = ScrollController();

  // ── state ────────────────────────────────────
  String? _replyToId;
  String? _replyToName;
  String _myPhoto = '';
  bool _sending = false;

  static const String _defaultPhoto =
      'https://cdn-icons-png.flaticon.com/512/9131/9131529.png';

  // ── design tokens ────────────────────────────
  static const Color _green = Color(0xFF2E7D32);
  static const Color _greenLight = Color(0xFFE8F5E9);
  static const Color _surface = Color(0xFFF9FAFB);
  static const Color _border = Color(0xFFE5E7EB);
  static const Color _textPrimary = Color(0xFF111827);
  static const Color _textSecondary = Color(0xFF6B7280);

  @override
  void initState() {
    super.initState();
    _loadMe();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    _focus.dispose();
    _scroll.dispose();
    super.dispose();
  }

  // ─────────────────────────────────────────────
  //  DATA HELPERS
  // ─────────────────────────────────────────────

  Future<Map<String, dynamic>> _getUser(String uid) async {
    final doc =
        await FirebaseFirestore.instance.collection('users').doc(uid).get();
    return doc.data() ?? {};
  }

  Future<void> _loadMe() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    final data = await _getUser(user.uid);
    if (mounted) {
      setState(() => _myPhoto = data['photoUrl'] ?? _defaultPhoto);
    }
  }

  String _timeAgo(Timestamp ts) {
    final diff = DateTime.now().difference(ts.toDate());
    if (diff.inSeconds < 60) return 'comments.just_now'.tr();
    if (diff.inMinutes < 60) {
      return 'comments.minutes_ago'.tr(
        namedArgs: {'count': '${diff.inMinutes}'},
      );
    }
    if (diff.inHours < 24) {
      return 'comments.hours_ago'.tr(namedArgs: {'count': '${diff.inHours}'});
    }
    if (diff.inDays < 7) {
      return 'comments.days_ago'.tr(namedArgs: {'count': '${diff.inDays}'});
    }
    return 'comments.weeks_ago'.tr(
      namedArgs: {'count': '${(diff.inDays / 7).floor()}'},
    );
  }

  // ─────────────────────────────────────────────
  //  ACTIONS
  // ─────────────────────────────────────────────

  Future<void> _send() async {
    final text = _ctrl.text.trim();
    if (text.isEmpty) return;
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    setState(() => _sending = true);
    try {
      final userData = await _getUser(user.uid);
      final payload = {
        'uid': user.uid,
        'name': userData['name'] ?? 'Farmer',
        'photoUrl': userData['photoUrl'] ?? _defaultPhoto,
        'createdAt': Timestamp.now(),
      };

      final commentsRef = FirebaseFirestore.instance
          .collection('posts')
          .doc(widget.postId)
          .collection('comments');

      if (_replyToId != null) {
        await commentsRef.doc(_replyToId).collection('replies').add({
          ...payload,
          'text': text,
        });
      } else {
        await commentsRef.add({...payload, 'comment': text});
      }

      _ctrl.clear();
      setState(() {
        _replyToId = null;
        _replyToName = null;
        _sending = false;
      });
    } catch (_) {
      setState(() => _sending = false);
    }
  }

  void _startReply(String commentId, String name) {
    setState(() {
      _replyToId = commentId;
      _replyToName = name;
    });
    FocusScope.of(context).requestFocus(_focus);
  }

  void _cancelReply() => setState(() {
    _replyToId = null;
    _replyToName = null;
  });

  Future<void> _deleteComment(String id) async {
    await FirebaseFirestore.instance
        .collection('posts')
        .doc(widget.postId)
        .collection('comments')
        .doc(id)
        .delete();
  }

  Future<void> _deleteReply(String commentId, String replyId) async {
    await FirebaseFirestore.instance
        .collection('posts')
        .doc(widget.postId)
        .collection('comments')
        .doc(commentId)
        .collection('replies')
        .doc(replyId)
        .delete();
  }

  void _showDeleteSheet(VoidCallback onDelete, String label) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder:
          (_) => SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 8),
                Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                const SizedBox(height: 16),
                ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.red[50],
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.delete_outline_rounded,
                      color: Colors.red,
                    ),
                  ),
                  title: Text(
                    label, // already translated before calling
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text('comments.delete_undone'.tr()),
                  onTap: () {
                    Navigator.pop(context);
                    onDelete();
                  },
                ),
                const SizedBox(height: 8),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: SizedBox(
                    width: double.infinity,
                    child: TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text(
                        'comments.cancel'.tr(),
                        style: const TextStyle(color: _textSecondary),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
              ],
            ),
          ),
    );
  }

  // ─────────────────────────────────────────────
  //  BUILD
  // ─────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final me = FirebaseAuth.instance.currentUser;

    return DraggableScrollableSheet(
      initialChildSize: 0.50,
      minChildSize: 0.35,
      maxChildSize: 0.92,
      snap: true,
      snapSizes: const [0.50, 0.75, 0.92],
      builder: (context, scrollController) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            boxShadow: [
              BoxShadow(
                color: Color(0x18000000),
                blurRadius: 24,
                offset: Offset(0, -4),
              ),
            ],
          ),
          child: Column(
            children: [
              // ── handle + header ──────────────────
              _Header(),

              // ── comment list ─────────────────────
              Expanded(
                child: StreamBuilder<QuerySnapshot>(
                  stream:
                      FirebaseFirestore.instance
                          .collection('posts')
                          .doc(widget.postId)
                          .collection('comments')
                          .orderBy('createdAt', descending: true)
                          .snapshots(),
                  builder: (context, snap) {
                    if (!snap.hasData) {
                      return const Center(
                        child: CircularProgressIndicator(
                          color: _green,
                          strokeWidth: 2,
                        ),
                      );
                    }
                    final docs = snap.data!.docs;
                    if (docs.isEmpty) return _EmptyState();

                    return ListView.separated(
                      controller: scrollController,
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                      itemCount: docs.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 4),
                      itemBuilder: (_, i) {
                        final doc = docs[i];
                        final d = doc.data() as Map<String, dynamic>;
                        final isMe = d['uid'] == me?.uid;

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // ── top-level comment ──────────
                            _CommentBubble(
                              avatar: d['photoUrl'] ?? _defaultPhoto,
                              name: d['name'] ?? 'Farmer',
                              text: d['comment'] ?? '',
                              time:
                                  d['createdAt'] != null
                                      ? _timeAgo(d['createdAt'])
                                      : '',
                              isMe: isMe,
                              onReply: () => _startReply(doc.id, d['name']),
                              onDelete:
                                  isMe
                                      ? () => _showDeleteSheet(
                                        () => _deleteComment(doc.id),
                                        'comments.delete_comment'.tr(),
                                      )
                                      : null,
                            ),

                            // ── replies ────────────────────
                            StreamBuilder<QuerySnapshot>(
                              stream:
                                  FirebaseFirestore.instance
                                      .collection('posts')
                                      .doc(widget.postId)
                                      .collection('comments')
                                      .doc(doc.id)
                                      .collection('replies')
                                      .orderBy('createdAt')
                                      .snapshots(),
                              builder: (_, rSnap) {
                                if (!rSnap.hasData ||
                                    rSnap.data!.docs.isEmpty) {
                                  return const SizedBox.shrink();
                                }
                                return Padding(
                                  padding: const EdgeInsets.only(
                                    left: 44,
                                    top: 4,
                                  ),
                                  child: Column(
                                    children:
                                        rSnap.data!.docs.map((r) {
                                          final rd =
                                              r.data() as Map<String, dynamic>;
                                          final rMe = rd['uid'] == me?.uid;
                                          return Padding(
                                            padding: const EdgeInsets.only(
                                              bottom: 4,
                                            ),
                                            child: _ReplyBubble(
                                              avatar:
                                                  rd['photoUrl'] ??
                                                  _defaultPhoto,
                                              name: rd['name'] ?? 'Farmer',
                                              text: rd['text'] ?? '',
                                              time:
                                                  rd['createdAt'] != null
                                                      ? _timeAgo(
                                                        rd['createdAt'],
                                                      )
                                                      : '',
                                              isMe: rMe,
                                              onDelete:
                                                  rMe
                                                      ? () => _showDeleteSheet(
                                                        () => _deleteReply(
                                                          doc.id,
                                                          r.id,
                                                        ),
                                                        'comments.delete_reply'
                                                            .tr(),
                                                      )
                                                      : null,
                                            ),
                                          );
                                        }).toList(),
                                  ),
                                );
                              },
                            ),
                          ],
                        );
                      },
                    );
                  },
                ),
              ),

              // ── reply banner ─────────────────────
              if (_replyToName != null)
                _ReplyBanner(name: _replyToName!, onCancel: _cancelReply),

              // ── divider ──────────────────────────
              Container(height: 1, color: _border),

              // ── input bar ────────────────────────
              _InputBar(
                controller: _ctrl,
                focusNode: _focus,
                avatarUrl: _myPhoto.isNotEmpty ? _myPhoto : _defaultPhoto,
                sending: _sending,
                onSend: _send,
              ),
            ],
          ),
        );
      },
    );
  }
}

// ─────────────────────────────────────────────
//  HEADER
// ─────────────────────────────────────────────

class _Header extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const SizedBox(height: 10),
        Container(
          width: 36,
          height: 4,
          decoration: BoxDecoration(
            color: const Color(0xFFD1D5DB),
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        const SizedBox(height: 14),
        Text(
          'comments.title'.tr(),
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: Color(0xFF111827),
            letterSpacing: -0.3,
          ),
        ),
        const SizedBox(height: 14),
        Container(height: 1, color: const Color(0xFFE5E7EB)),
      ],
    );
  }
}

// ─────────────────────────────────────────────
//  EMPTY STATE
// ─────────────────────────────────────────────

class _EmptyState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: const BoxDecoration(
              color: Color(0xFFE8F5E9),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.chat_bubble_outline_rounded,
              size: 36,
              color: Color(0xFF2E7D32),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            'comments.empty_title'.tr(),
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 15,
              color: Color(0xFF374151),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'comments.empty_subtitle'.tr(),
            style: const TextStyle(fontSize: 13, color: Color(0xFF9CA3AF)),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  COMMENT BUBBLE
// ─────────────────────────────────────────────

class _CommentBubble extends StatelessWidget {
  final String avatar, name, text, time;
  final bool isMe;
  final VoidCallback onReply;
  final VoidCallback? onDelete;

  const _CommentBubble({
    required this.avatar,
    required this.name,
    required this.text,
    required this.time,
    required this.isMe,
    required this.onReply,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF9FAFB),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _Avatar(url: avatar, radius: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      name,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                        color: Color(0xFF111827),
                      ),
                    ),
                    if (isMe) ...[
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 1,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE8F5E9),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          'comments.you'.tr(),
                          style: const TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF2E7D32),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  text,
                  style: const TextStyle(
                    fontSize: 13,
                    color: Color(0xFF374151),
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Text(
                      time,
                      style: const TextStyle(
                        fontSize: 11,
                        color: Color(0xFF9CA3AF),
                      ),
                    ),
                    const SizedBox(width: 12),
                    GestureDetector(
                      onTap: onReply,
                      child: Row(
                        children: [
                          const Icon(
                            Icons.reply_rounded,
                            size: 14,
                            color: Color(0xFF2E7D32),
                          ),
                          const SizedBox(width: 3),
                          Text(
                            'comments.reply'.tr(),
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF2E7D32),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (onDelete != null)
            GestureDetector(
              onTap: onDelete,
              child: Padding(
                padding: const EdgeInsets.only(left: 4),
                child: Icon(
                  Icons.more_horiz_rounded,
                  size: 20,
                  color: Colors.grey[400],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  REPLY BUBBLE
// ─────────────────────────────────────────────

class _ReplyBubble extends StatelessWidget {
  final String avatar, name, text, time;
  final bool isMe;
  final VoidCallback? onDelete;

  const _ReplyBubble({
    required this.avatar,
    required this.name,
    required this.text,
    required this.time,
    required this.isMe,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 16,
          child: Column(
            children: [
              Container(width: 1.5, height: 14, color: const Color(0xFFD1D5DB)),
              Container(width: 10, height: 1.5, color: const Color(0xFFD1D5DB)),
            ],
          ),
        ),
        const SizedBox(width: 6),
        _Avatar(url: avatar, radius: 13),
        const SizedBox(width: 8),
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFFEEF2FF),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                    color: Color(0xFF111827),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  text,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF374151),
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  time,
                  style: const TextStyle(
                    fontSize: 10,
                    color: Color(0xFF9CA3AF),
                  ),
                ),
              ],
            ),
          ),
        ),
        if (onDelete != null)
          GestureDetector(
            onTap: onDelete,
            child: Padding(
              padding: const EdgeInsets.only(left: 4, top: 4),
              child: Icon(
                Icons.more_horiz_rounded,
                size: 18,
                color: Colors.grey[400],
              ),
            ),
          ),
      ],
    );
  }
}

// ─────────────────────────────────────────────
//  REPLY BANNER
// ─────────────────────────────────────────────

class _ReplyBanner extends StatelessWidget {
  final String name;
  final VoidCallback onCancel;

  const _ReplyBanner({required this.name, required this.onCancel});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFFE8F5E9),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          const Icon(Icons.reply_rounded, size: 16, color: Color(0xFF2E7D32)),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              'comments.reply_to'.tr(namedArgs: {'name': name}),
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Color(0xFF2E7D32),
              ),
            ),
          ),
          GestureDetector(
            onTap: onCancel,
            child: const Icon(
              Icons.close_rounded,
              size: 16,
              color: Color(0xFF6B7280),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  INPUT BAR
// ─────────────────────────────────────────────

class _InputBar extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final String avatarUrl;
  final bool sending;
  final VoidCallback onSend;

  const _InputBar({
    required this.controller,
    required this.focusNode,
    required this.avatarUrl,
    required this.sending,
    required this.onSend,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.only(
          left: 12,
          right: 12,
          top: 10,
          bottom: MediaQuery.of(context).viewInsets.bottom > 0 ? 8 : 10,
        ),
        child: Row(
          children: [
            _Avatar(url: avatarUrl, radius: 16),
            const SizedBox(width: 10),
            Expanded(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  color: const Color(0xFFF3F4F6),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: const Color(0xFFE5E7EB)),
                ),
                child: TextField(
                  controller: controller,
                  focusNode: focusNode,
                  minLines: 1,
                  maxLines: 4,
                  style: const TextStyle(
                    fontSize: 14,
                    color: Color(0xFF111827),
                  ),
                  decoration: InputDecoration(
                    hintText: 'comments.hint'.tr(),
                    hintStyle: const TextStyle(
                      color: Color(0xFF9CA3AF),
                      fontSize: 14,
                    ),
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(vertical: 10),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            GestureDetector(
              onTap: sending ? null : onSend,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color:
                      sending
                          ? const Color(0xFF9CA3AF)
                          : const Color(0xFF2E7D32),
                  shape: BoxShape.circle,
                ),
                child:
                    sending
                        ? const Padding(
                          padding: EdgeInsets.all(10),
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                        : const Icon(
                          Icons.send_rounded,
                          color: Colors.white,
                          size: 18,
                        ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  SHARED AVATAR
// ─────────────────────────────────────────────

class _Avatar extends StatelessWidget {
  final String url;
  final double radius;
  const _Avatar({required this.url, required this.radius});

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      radius: radius,
      backgroundColor: const Color(0xFFE5E7EB),
      backgroundImage: NetworkImage(url),
    );
  }
}
