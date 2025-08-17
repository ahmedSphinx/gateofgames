import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:gateofgames/global/user_data.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';
import '../../global/app_colors.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

import '../../global/constarcts.dart';

class ReportChatScreen extends StatefulWidget {
  const ReportChatScreen({super.key});

  @override
  State<ReportChatScreen> createState() => _ReportChatScreenState();
}

class _ReportChatScreenState extends State<ReportChatScreen> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  String? userPhone;

  @override
  void initState() {
    super.initState();
    userPhone = FirebaseAuth.instance.currentUser?.phoneNumber;
    FirebaseFirestore.instance.collection('reports').doc(userPhone).get().then((doc) {
      if (!doc.exists) {
        FirebaseFirestore.instance
            .collection('reports')
            .doc(userPhone)
            .set({'userPhone': userPhone, 'userName': UserData.data?['name'] ?? 'مستخدم غير معروف', 'lastSeen': FieldValue.serverTimestamp(), 'lastMessage': 'مفيش'})
            .catchError((error) {
              Constarcts.myLoggingF('Error creating report document: $error');
            });
      }
    });
    FirebaseFirestore.instance.collection('reports').doc(userPhone).update({'userPhone': userPhone, 'userName': UserData.data?['name'] ?? 'مستخدم غير معروف', 'lastSeen': FieldValue.serverTimestamp()}).catchError((
      error,
    ) {
      Constarcts.myLoggingF('Error updating user phone in reports: $error');
    });
  }

  CollectionReference<Map<String, dynamic>> get _messagesCollection {
    return FirebaseFirestore.instance.collection('reports').doc(userPhone).collection('reports');
  }

  Future<void> _markMsgSeen(String msgid) async {
    if (userPhone == null) return;
    final query = await _messagesCollection.doc(msgid).get();
    if (query.exists) {
      await query.reference.update({'status': 'seen'});
    }
  }

  void _sendMessage() async {
    if (_controller.text.trim().isEmpty || userPhone == null) return;
    await _messagesCollection.add({'userPhone': userPhone, 'message': _controller.text.trim(), 'sender': 'user', 'timestamp': FieldValue.serverTimestamp(), 'status': 'sent', 'type': 'text'});
    FirebaseFirestore.instance.collection('reports').doc(userPhone).update({'lastMessage': _controller.text.trim(), 'lastSeen': FieldValue.serverTimestamp()}).catchError((error) {
      Constarcts.myLoggingF('Error updating user phone in reports: $error');
    });
    _controller.clear();
    if (mounted) {
      setState(() {});
      _scrollController.animateTo(0, duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
    }
  }

  void _sendImageMessage() async {
    if (userPhone == null) return;
    try {
      final picker = ImagePicker();
      final picked = await picker.pickImage(source: ImageSource.gallery);
      if (picked != null) {
        String imageUrl = '';
        if (kIsWeb) {
          // Web: use putData
          final bytes = await picked.readAsBytes();
          final ref = FirebaseStorage.instance.ref().child('reports/$userPhone/${DateTime.now().millisecondsSinceEpoch}.jpg');
          await ref.putData(bytes);
          imageUrl = await ref.getDownloadURL();
        } else {
          // Mobile: use putFile
          final file = File(picked.path);
          final ref = FirebaseStorage.instance.ref().child('reports/$userPhone/${DateTime.now().millisecondsSinceEpoch}.jpg');
          await ref.putFile(file);
          imageUrl = await ref.getDownloadURL();
        }
        await _messagesCollection.add({'userPhone': userPhone, 'imageUrl': imageUrl, 'sender': 'user', 'timestamp': FieldValue.serverTimestamp(), 'status': 'sent', 'type': 'image'});
        if (mounted) {
          setState(() {});
          _scrollController.animateTo(0, duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('فشل إرسال الصورة: $e')));
      }
    }
  }

  Widget _buildMessageBubble(Map<String, dynamic> msg, bool isMe, bool isImage, String? msgId) {
    return Row(
      mainAxisAlignment: isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        if (!isMe)
          CircleAvatar(
            radius: 2.2.h,
            backgroundColor: AppColors.primary.withOpacity(0.7),
            child: Icon(Icons.support_agent, color: Colors.white, size: 2.2.h),
          ),
        if (!isMe) SizedBox(width: 1.w),
        Flexible(
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeInOut,
            decoration: BoxDecoration(
              color: isMe ? AppColors.primary.withOpacity(0.18) : Colors.white,
              borderRadius: BorderRadius.only(topLeft: Radius.circular(2.h), topRight: Radius.circular(2.h), bottomLeft: Radius.circular(isMe ? 2.h : 0), bottomRight: Radius.circular(isMe ? 0 : 2.h)),
              boxShadow: [BoxShadow(color: AppColors.primary.withOpacity(0.08), blurRadius: 8, offset: Offset(0, 2))],
              border: Border.all(color: isMe ? AppColors.primary.withOpacity(0.12) : Colors.grey[200]!, width: 1),
            ),
            padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.5.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (isImage)
                  GestureDetector(
                    onTap: () {
                      showDialog(
                        context: context,
                        builder: (context) => MediaQuery(
                          data: MediaQuery.of(context).copyWith(textScaleFactor: .9),
                          child: Dialog(
                            backgroundColor: Colors.transparent,
                            child: InteractiveViewer(
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(16),
                                child: Image.network(
                                  msg['imageUrl'],
                                  fit: BoxFit.contain,
                                  loadingBuilder: (context, child, loadingProgress) {
                                    if (loadingProgress == null) return child;
                                    return Container(
                                      height: 300,
                                      width: 300,
                                      color: Colors.grey[200],
                                      child: const Center(child: CircularProgressIndicator()),
                                    );
                                  },
                                  errorBuilder: (context, error, stackTrace) => Container(
                                    height: 300,
                                    width: 300,
                                    color: Colors.grey[200],
                                    child: const Icon(Icons.error, color: Colors.red),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.network(
                        msg['imageUrl'],
                        width: 180,
                        height: 180,
                        fit: BoxFit.cover,
                        loadingBuilder: (context, child, loadingProgress) {
                          if (loadingProgress == null) return child;
                          return Container(
                            width: 180,
                            height: 180,
                            color: Colors.grey[200],
                            child: const Center(child: CircularProgressIndicator()),
                          );
                        },
                        errorBuilder: (context, error, stackTrace) => Container(
                          width: 180,
                          height: 180,
                          color: Colors.grey[200],
                          child: Icon(Icons.error, color: Colors.red, size: 40),
                        ),
                      ),
                    ),
                  ),
                if (!isImage)
                  Text(
                    msg['message'] ?? '',
                    style: TextStyle(fontSize: 1.8.h, fontFamily: 'JannaR', fontWeight: FontWeight.w500),
                  ),
                SizedBox(height: 0.7.h),
                if (isMe)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(msg['status'] == 'seen' ? Icons.done_all : Icons.done, size: 1.7.h, color: msg['status'] == 'seen' ? Colors.green : Colors.grey),
                      SizedBox(width: 1.w),
                      Text(
                        msg['status'] == 'seen' ? 'تمت القراءة' : 'تم الإرسال',
                        style: TextStyle(fontSize: 1.3.h, color: Colors.grey[600]),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ),
        if (isMe) SizedBox(width: 1.w),
        if (isMe)
          CircleAvatar(
            radius: 2.2.h,
            backgroundColor: AppColors.primary,
            child: UserData.data?['profile'] != null && UserData.data!['profile'].toString().isNotEmpty
                ? ClipOval(
                    child: Image.network(
                      UserData.data!['profile'],
                      width: 4.2.h,
                      height: 4.2.h,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => Icon(Icons.person, color: Colors.white, size: 2.2.h),
                      loadingBuilder: (context, child, loadingProgress) {
                        if (loadingProgress == null) return child;
                        return CircularProgressIndicator(strokeWidth: 1.5, color: Colors.white);
                      },
                    ),
                  )
                : Icon(Icons.person, color: Colors.white, size: 2.2.h),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Scaffold(
        appBar: AppBar(
          title: Row(
            children: [
              CircleAvatar(
                backgroundColor: Colors.white,
                radius: 2.5.h,
                child: Icon(Icons.support_agent, color: AppColors.primary, size: 3.2.h),
              ),
              SizedBox(width: 2.w),
              Text(
                'الدعم الفني',
                style: TextStyle(fontFamily: 'JannaR', fontSize: 2.2.h, fontWeight: FontWeight.bold),
              ),
              Spacer(),
              Icon(Icons.verified, color: Colors.green, size: 2.2.h),
            ],
          ),
          backgroundColor: AppColors.primary,
          elevation: 6,
          shadowColor: AppColors.primary.withOpacity(0.3),
          shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(bottom: Radius.circular(24))),
        ),
        body: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(colors: [AppColors.primary.withOpacity(0.10), Colors.white], begin: Alignment.topCenter, end: Alignment.bottomCenter),
          ),
          child: Column(
            children: [
              Padding(
                padding: EdgeInsets.symmetric(vertical: 1.2.h, horizontal: 2.w),
                child: Row(
                  children: [
                    Icon(Icons.info_outline, color: AppColors.primary, size: 2.2.h),
                    SizedBox(width: 1.w),
                    Expanded(
                      child: Text(
                        'يمكنك التواصل مع الدعم الفني لأي مشكلة أو استفسار. سيتم الرد عليك في أقرب وقت.',
                        style: TextStyle(fontFamily: 'JannaR', fontSize: 1.6.h, color: Colors.black54),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              Divider(height: 1),
              Expanded(
                child: StreamBuilder<QuerySnapshot>(
                  stream: _messagesCollection.orderBy('timestamp', descending: true).snapshots(),
                  builder: (context, snapshot) {
                    if (!snapshot.hasData) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    final messages = snapshot.data!.docs;
                    if (messages.isEmpty) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.chat_bubble_outline, color: AppColors.primary, size: 5.h),
                            SizedBox(height: 1.5.h),
                            Text(
                              'لا توجد رسائل بعد. ابدأ المحادثة!',
                              style: TextStyle(fontSize: 2.h, color: Colors.grey[600], fontFamily: 'JannaR'),
                            ),
                          ],
                        ),
                      );
                    }
                    return ListView.builder(
                      controller: _scrollController,
                      reverse: true,
                      itemCount: messages.length,
                      itemBuilder: (context, i) {
                        final msg = messages[i].data() as Map<String, dynamic>;
                        final isMe = msg['sender'] == 'user';
                        final msgId = messages[i].id;
                        if (!isMe) _markMsgSeen(msgId);
                        final isImage = msg['type'] == 'image' && msg['imageUrl'] != null;
                        return Padding(
                          padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 0.7.h),
                          child: _buildMessageBubble(msg, isMe, isImage, msgId),
                        );
                      },
                    );
                  },
                ),
              ),
              Divider(height: 1),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 1.h),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(2.h),
                    boxShadow: [BoxShadow(color: AppColors.primary.withOpacity(0.08), blurRadius: 8, offset: Offset(0, 2))],
                  ),
                  child: Row(
                    children: [
                      IconButton(
                        icon: Icon(Icons.image, color: AppColors.primary, size: 3.2.h),
                        onPressed: _sendImageMessage,
                        tooltip: 'إرسال صورة',
                      ),
                      Expanded(
                        child: TextField(
                          controller: _controller,
                          style: TextStyle(fontSize: 1.8.h, fontFamily: 'JannaR'),
                          decoration: InputDecoration(
                            hintText: 'اكتب رسالتك هنا...',
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 1.2.h),
                          ),
                          onChanged: (_) => setState(() {}),
                        ),
                      ),
                      if (_controller.text.isNotEmpty)
                        IconButton(
                          icon: Icon(Icons.clear, color: Colors.grey, size: 2.5.h),
                          onPressed: () => setState(() => _controller.clear()),
                        ),
                      SizedBox(width: 1.w),
                      Container(
                        decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(1.5.h)),
                        child: IconButton(
                          icon: Icon(Icons.send, color: Colors.white, size: 3.2.h),
                          onPressed: _sendMessage,
                        ),
                      ),
                    ],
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
