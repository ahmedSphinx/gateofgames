import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:gateofgames/screens/admin_screens/admin_report_chat_screen.dart';
import '../../global/app_colors.dart';

class ManageReportsPage extends StatefulWidget {
  const ManageReportsPage({super.key});

  @override
  State<ManageReportsPage> createState() => _ManageReportsPageState();
}

class _ManageReportsPageState extends State<ManageReportsPage> {
  @override
  Widget build(BuildContext context) {
    return MediaQuery(
      data: MediaQuery.of(context).copyWith(textScaleFactor: .9),
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: AppColors.primary,
          title: Text(
            'البلاغات',
            style: TextStyle(fontFamily: 'JannaR', fontWeight: FontWeight.bold, fontSize: 2.2.h, color: Colors.white),
          ),
          centerTitle: true,
          elevation: 4,
          shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(bottom: Radius.circular(18))),
        ),
        body: StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance.collection('reports').orderBy('lastSeen', descending: true).snapshots(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              return Center(
                child: Text(
                  'حدث خطأ أثناء تحميل البلاغات',
                  style: TextStyle(fontFamily: 'JannaR', color: Colors.red),
                ),
              );
            }
            final docs = snapshot.data?.docs ?? [];
            if (docs.isEmpty) {
              return Center(
                child: Text(
                  'لا توجد بلاغات حالياً',
                  style: TextStyle(fontFamily: 'JannaR', color: Colors.grey),
                ),
              );
            }
            return ListView.separated(
              padding: EdgeInsets.all(2.w),
              itemCount: docs.length,
              separatorBuilder: (_, __) => Divider(height: 1.5.h),
              itemBuilder: (context, i) {
                final data = docs[i].data() as Map<String, dynamic>?;
                final userName = data?['userName'] ?? 'مستخدم غير معروف';
                final userPhone = data?['userPhone'] ?? '-';
                final lastMessage = data?['lastMessage'] ?? '';
                final status = data?['status'] ?? 'جديد';
                final lastSeen = (data?['lastSeen'] as Timestamp?)?.toDate();
                return ListTile(
                  leading: CircleAvatar(
                    backgroundColor: AppColors.primary.withOpacity(0.15),
                    child: Icon(Icons.support_agent, color: AppColors.primary),
                  ),
                  title: Text(
                    userName,
                    style: TextStyle(fontFamily: 'JannaR', fontWeight: FontWeight.bold, fontSize: 1.8.h),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'الهاتف: $userPhone',
                        style: TextStyle(fontFamily: 'JannaR', fontSize: 1.5.h),
                      ),
                      if (lastMessage.isNotEmpty)
                        Text(
                          'آخر رسالة: $lastMessage',
                          style: TextStyle(fontFamily: 'JannaR', fontSize: 1.5.h, color: Colors.black54),
                        ),
                    ],
                  ),
                  trailing: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 1.5.w, vertical: 0.5.h),
                        decoration: BoxDecoration(color: status == 'seen' ? Colors.green[100] : Colors.orange[100], borderRadius: BorderRadius.circular(1.h)),
                        child: Text(
                          status == 'seen' ? 'تمت القراءة' : 'جديد',
                          style: TextStyle(fontFamily: 'JannaR', color: status == 'seen' ? Colors.green : Colors.orange, fontSize: 1.3.h),
                        ),
                      ),
                      if (lastSeen != null)
                        Padding(
                          padding: EdgeInsets.only(top: 0.5.h),
                          child: Text(
                            '${lastSeen.hour.toString().padLeft(2, '0')}:${lastSeen.minute.toString().padLeft(2, '0')}'
                            '\n${lastSeen.day}/${lastSeen.month}',
                            style: TextStyle(fontSize: 1.1.h, color: Colors.grey[600]),
                            textAlign: TextAlign.center,
                          ),
                        ),
                    ],
                  ),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => AdminReportChatScreen(userPhone: userPhone, userName: userName),
                      ),
                    );
                  },
                );
              },
            );
          },
        ),
      ),
    );
  }
}
