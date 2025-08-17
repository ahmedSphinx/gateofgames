import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:gateofgames/global/constarcts.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';
import '../../global/app_colors.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

class AdminReportChatScreen extends StatefulWidget {
  final String userPhone;
  final String userName;
  const AdminReportChatScreen({super.key, required this.userPhone, required this.userName});

  @override
  State<AdminReportChatScreen> createState() => _AdminReportChatScreenState();
}

class _AdminReportChatScreenState extends State<AdminReportChatScreen> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  CollectionReference<Map<String, dynamic>> get _messagesCollection {
    return FirebaseFirestore.instance.collection('reports').doc(widget.userPhone).collection('reports');
  }

  Future<void> _markMsgSeen(String msgid) async {
    final query = await _messagesCollection.doc(msgid).get();
    if (query.exists) {
      await query.reference.update({'status': 'seen'});
    }
  }

  void _sendMessage() async {
    if (_controller.text.trim().isEmpty) return;
    await _messagesCollection.add({'userPhone': widget.userPhone, 'message': _controller.text.trim(), 'sender': 'admin', 'timestamp': FieldValue.serverTimestamp(), 'status': 'sent'});
    FirebaseFirestore.instance.collection('reports').doc(widget.userPhone).update({'lastMessage': _controller.text.trim(), 'lastSeen': FieldValue.serverTimestamp(), 'status': 'seen'}).catchError((error) {
      Constarcts.myLoggingF('Error updating report: $error');
    });
    _controller.clear();
    if (mounted) {
      setState(() {});
      _scrollController.animateTo(0, duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
    }
  }

  void _sendImageMessage() async {
    try {
      final picker = ImagePicker();
      final picked = await picker.pickImage(source: ImageSource.gallery);
      if (picked != null) {
        String imageUrl = '';
        if (kIsWeb) {
          final bytes = await picked.readAsBytes();
          final ref = FirebaseStorage.instance.ref().child('reports/${widget.userPhone}/${DateTime.now().millisecondsSinceEpoch}.jpg');
          await ref.putData(bytes);
          imageUrl = await ref.getDownloadURL();
        } else {
          final file = File(picked.path);
          final ref = FirebaseStorage.instance.ref().child('reports/${widget.userPhone}/${DateTime.now().millisecondsSinceEpoch}.jpg');
          await ref.putFile(file);
          imageUrl = await ref.getDownloadURL();
        }
        await _messagesCollection.add({'userPhone': widget.userPhone, 'imageUrl': imageUrl, 'sender': 'admin', 'timestamp': FieldValue.serverTimestamp(), 'status': 'sent', 'type': 'image'});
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

  late ScreenType screenType;
  late double baseFontSize;

  @override
  Widget build(BuildContext context) {
    return MediaQuery(
      data: MediaQuery.of(context).copyWith(textScaleFactor: .9),
      child: ResponsiveSizer(
        builder: (context, orientation, sType) {
          screenType = sType;
          baseFontSize = screenType.name == 'mobile' ? 18.sp : 1.8.h;
          return MediaQuery(
            data: MediaQuery.of(context).copyWith(textScaleFactor: .9),
            child: Directionality(
              textDirection: TextDirection.ltr,
              child: Scaffold(
                appBar: AppBar(
                  backgroundColor: AppColors.primary,
                  title: Row(
                    children: [
                      CircleAvatar(
                        backgroundColor: Colors.white,
                        radius: screenType.name == 'mobile' ? 24 : 2.5.h,
                        child: Icon(Icons.support_agent, color: AppColors.primary, size: screenType.name == 'mobile' ? 32 : 3.2.h),
                      ),
                      SizedBox(width: 2.w),
                      Text(
                        widget.userName,
                        style: TextStyle(fontFamily: 'JannaR', fontSize: screenType.name == 'mobile' ? 22.sp : 2.2.h, fontWeight: FontWeight.bold),
                      ),
                      Spacer(),
                      Icon(Icons.verified, color: Colors.green, size: screenType.name == 'mobile' ? 20.sp : 2.2.h),
                    ],
                  ),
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
                            Icon(Icons.info_outline, color: AppColors.primary, size: screenType.name == 'mobile' ? 20.sp : 2.2.h),
                            SizedBox(width: 1.w),
                            Expanded(
                              child: Text(
                                'مراجعة محادثة المستخدم مع الدعم الفني. يمكنك الرد على الرسائل أو إرسال صور.',
                                style: TextStyle(fontFamily: 'JannaR', fontSize: screenType.name == 'mobile' ? 16.sp : 1.6.h, color: Colors.black54),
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
                                    Icon(Icons.chat_bubble_outline, color: AppColors.primary, size: screenType.name == 'mobile' ? 40.sp : 5.h),
                                    SizedBox(height: 1.5.h),
                                    Text(
                                      'لا توجد رسائل بعد.',
                                      style: TextStyle(fontSize: screenType.name == 'mobile' ? 18.sp : 2.h, color: Colors.grey[600], fontFamily: 'JannaR'),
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
                                final isMe = msg['sender'] == 'admin';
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
                                icon: Icon(Icons.image, color: AppColors.primary, size: screenType.name == 'mobile' ? 28.sp : 3.2.h),
                                onPressed: _sendImageMessage,
                                tooltip: 'إرسال صورة',
                              ),
                              Expanded(
                                child: TextField(
                                  controller: _controller,
                                  style: TextStyle(fontSize: screenType.name == 'mobile' ? 18.sp : 1.8.h, fontFamily: 'JannaR'),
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
                                  icon: Icon(Icons.clear, color: Colors.grey, size: screenType.name == 'mobile' ? 18.sp : 2.5.h),
                                  onPressed: () => setState(() => _controller.clear()),
                                ),
                              SizedBox(width: 1.w),
                              Container(
                                decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(1.5.h)),
                                child: IconButton(
                                  icon: Icon(Icons.send, color: Colors.white, size: screenType.name == 'mobile' ? 28.sp : 3.2.h),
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
            ),
          );
        },
      ),
    );
  }

  Widget _buildMessageBubble(Map<String, dynamic> msg, bool isMe, bool isImage, String? msgId) {
    final double bubbleFontSize = screenType.name == 'mobile' ? 17.sp : 1.8.h;
    final double statusFontSize = screenType.name == 'mobile' ? 13.sp : 1.3.h;
    final double iconSize = screenType.name == 'mobile' ? 18.sp : 1.7.h;
    return Row(
      mainAxisAlignment: isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        if (!isMe)
          CircleAvatar(
            radius: screenType.name == 'mobile' ? 20 : 2.2.h,
            backgroundColor: AppColors.primary.withOpacity(0.7),
            child: Icon(Icons.person, color: Colors.white, size: screenType.name == 'mobile' ? 18.sp : 2.2.h),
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
                    style: TextStyle(fontSize: bubbleFontSize, fontFamily: 'JannaR', fontWeight: FontWeight.w500),
                  ),
                SizedBox(height: 0.7.h),
                if (isMe)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(msg['status'] == 'seen' ? Icons.done_all : Icons.done, size: iconSize, color: msg['status'] == 'seen' ? Colors.green : Colors.grey),
                      SizedBox(width: 1.w),
                      Text(
                        msg['status'] == 'seen' ? 'تمت القراءة' : 'تم الإرسال',
                        style: TextStyle(fontSize: statusFontSize, color: Colors.grey[600]),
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
            radius: screenType.name == 'mobile' ? 20 : 2.2.h,
            backgroundColor: AppColors.primary,
            child: Icon(Icons.support_agent, color: Colors.white, size: screenType.name == 'mobile' ? 18.sp : 2.2.h),
          ),
      ],
    );
  }
}
