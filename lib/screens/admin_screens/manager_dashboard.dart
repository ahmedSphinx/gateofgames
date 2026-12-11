import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:gateofgames/global/app_colors.dart';
import 'package:gateofgames/global/app_data.dart';
import 'package:gateofgames/main.dart';
import 'package:gateofgames/screens/admin_screens/admin_special_requests_screen.dart';
import 'package:gateofgames/screens/admin_screens/manage_games_screen.dart';
import 'package:gateofgames/screens/admin_screens/manage_products_screen.dart';
import 'package:gateofgames/screens/admin_screens/manage_reports_page.dart';
import 'package:gateofgames/screens/admin_screens/manage_services_page.dart';
import 'package:gateofgames/screens/admin_screens/review_orders_page.dart';
import 'package:gateofgames/screens/user_screens/main_screen.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'dart:async';

class ManagerDashboard extends StatefulWidget {
  const ManagerDashboard({super.key});

  @override
  State<ManagerDashboard> createState() => _ManagerDashboardState();
}

class _ManagerDashboardState extends State<ManagerDashboard> with WidgetsBindingObserver {
  DateTime? sessionStart;
  Duration sessionDuration = Duration.zero;
  Timer? _sessionTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    sessionStart = DateTime.now();
    _sessionTimer = Timer.periodic(Duration(seconds: 1), (timer) {
      if (sessionStart != null) {
        setState(() {
          sessionDuration = DateTime.now().difference(sessionStart!);
        });
      }
    });
    UserData.updateUser(UserData.data?['phone'] ?? '', {'lastSeen': FieldValue.serverTimestamp(), 'isOnline': true});
  }

  Future<void> _logSessionDuration() async {
    final phone = UserData.data?['phone'] ?? '';
    if (sessionStart != null && phone.isNotEmpty) {
      final sessionEnd = DateTime.now();
      final duration = sessionEnd.difference(sessionStart!);
      await FirebaseFirestore.instance.collection('onlineLog').add({
        'phone': phone, // Use 'user' for consistency with other screens
        'user': UserData.data!['name'] ?? '',
        'start': sessionStart,
        'end': sessionEnd,
        'duration': duration.inSeconds, // Use 'duration' for consistency
        'timestamp': FieldValue.serverTimestamp(),
        'type': 'manager',
      });
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _sessionTimer?.cancel();
    if (sessionStart != null) {
      _logSessionDuration(); // Only log if sessionStart is set
      sessionStart = null;
    }
    UserData.updateUser(UserData.data?['phone'] ?? '', {'isOnline': false});
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final phone = UserData.data?['phone'] ?? '';
    if (state == AppLifecycleState.resumed) {
      UserData.updateUser(phone, {'isOnline': true, 'lastSeen': FieldValue.serverTimestamp()});
      sessionStart = DateTime.now(); // restart session on resume
    } else if (state == AppLifecycleState.paused || state == AppLifecycleState.inactive || state == AppLifecycleState.detached) {
      UserData.updateUser(phone, {'isOnline': false, 'lastSeen': FieldValue.serverTimestamp()});
      if (sessionStart != null) {
        _logSessionDuration(); // Only log if sessionStart is set
        sessionStart = null; // Prevent duplicate logs
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        elevation: 6,
        centerTitle: true,
        title: Text(
          'لوحة المدير',
          style: TextStyle(fontFamily: 'JannaR', fontWeight: FontWeight.bold, fontSize: 22.sp, color: Colors.white),
        ),
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(bottom: Radius.circular(24))),
        actions: [
          IconButton(
            key: const Key('logoutButtonAdmin'),
            onPressed: () async {
              // Handle logout logic
              final confirm = await showDialog<bool>(
                context: context,
                builder: (context) => AlertDialog(
                  title: Text(
                    'هل تريد تسجيل الخروج؟',
                    style: TextStyle(fontFamily: 'JannaR', fontWeight: FontWeight.bold),
                  ),
                  content: Text('هل أنت متأكد أنك تريد تسجيل الخروج؟', style: TextStyle(fontFamily: 'JannaR')),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(false),
                      child: Text('إلغاء', style: TextStyle(fontFamily: 'JannaR')),
                    ),
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(true),
                      child: Text(
                        'تسجيل الخروج',
                        style: TextStyle(fontFamily: 'JannaR', color: Colors.red),
                      ),
                    ),
                  ],
                ),
              );
              if (confirm == true) {
                FirebaseAuth.instance
                    .signOut()
                    .then((_) {
                      UserData.updateUser(UserData.data!['phone']!, {'token': ''});
                      Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (context) => const MyApp()), (route) => false);
                    })
                    .catchError((error) {
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('خطأ في تسجيل الخروج: $error')));
                    });
              }
            },
            icon: Icon(Icons.logout, size: 30, color: Colors.red[400]!),
          ),
        ],
      ),
      body: ResponsiveSizer(
        builder: (context, orientation, screenType) {
          return Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [AppColors.primary.withOpacity(0.10), Colors.white], begin: Alignment.topCenter, end: Alignment.bottomCenter),
            ),
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  SizedBox(height: 3.h),
                  Center(
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(4.w),
                        onTap: () {
                          Navigator.push(context, MaterialPageRoute(builder: (context) => const MainScreen()));
                        },
                        child: Ink(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(colors: [AppColors.primary, Colors.deepPurple]),
                            borderRadius: BorderRadius.circular(4.w),
                            boxShadow: [BoxShadow(color: AppColors.primary.withOpacity(0.12), blurRadius: 2.h, offset: Offset(0, 1.h))],
                          ),
                          child: Padding(
                            padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.2.h),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.home, color: Colors.white, size: 3.5.h),
                                SizedBox(width: 2.w),
                                Text(
                                  'الصفحة الرئيسية',
                                  style: TextStyle(fontFamily: 'JannaR', fontSize: 2.2.h, fontWeight: FontWeight.bold, color: Colors.white, letterSpacing: 1.2),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: 3.h),
                  GridView.count(
                    shrinkWrap: true,
                    crossAxisCount: 2,
                    crossAxisSpacing: 3.w,
                    mainAxisSpacing: 3.w,
                    childAspectRatio: 2.2,
                    physics: const NeverScrollableScrollPhysics(),
                    children: [
                      _dashboardButton('مراجعة الطلبات', Icons.verified, AppColors.primary, () => Navigator.push(context, MaterialPageRoute(builder: (context) => const ReviewOrdersPage()))),
                      _dashboardButton('الطلبات الخاصه', Icons.verified, Colors.lime, () => Navigator.push(context, MaterialPageRoute(builder: (context) => const AdminSpecialRequestsScreen()))),
                      _dashboardButton('إدارة الألعاب', Icons.videogame_asset, AppColors.lightGreen, () => Navigator.push(context, MaterialPageRoute(builder: (context) => const ManageGamesPage()))),
                      _dashboardButton('إدارة المنتجات', Icons.shopping_bag, AppColors.offWhite1, () => Navigator.push(context, MaterialPageRoute(builder: (context) => const ManageProductsPage()))),
                      _dashboardButton('إدارة الخدمات', Icons.miscellaneous_services, Colors.yellow[800]!, () => Navigator.push(context, MaterialPageRoute(builder: (context) => const ManageServicesPage()))),
                      _dashboardButton('البلاغات', Icons.report, AppColors.red, () => Navigator.push(context, MaterialPageRoute(builder: (context) => const ManageReportsPage()))),
                    ],
                  ),
                  SizedBox(height: 3.h),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 4.w),
                    child: Card(
                      elevation: 4,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(2.h)),
                      color: Colors.deepPurple.shade50,
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: 2.h, horizontal: 2.w),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Icon(Icons.info_outline, color: AppColors.primary, size: 3.2.h),
                            SizedBox(height: 1.h),
                            Text(
                              'مرحباً بك في لوحة المدير! يمكنك إدارة الطلبات، المنتجات، الألعاب، الخدمات، والبلاغات من هنا.',
                              style: TextStyle(fontFamily: 'JannaR', fontSize: 1.7.h, color: Colors.black87),
                              textAlign: TextAlign.center,
                            ),
                            SizedBox(height: 1.h),
                            Text(
                              'مدة الجلسة الحالية: ${_formatDuration(sessionDuration)}',
                              style: TextStyle(fontFamily: 'JannaR', fontSize: 1.6.h, color: Colors.deepPurple),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: 3.h),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _dashboardButton(String label, IconData icon, Color color, VoidCallback onTap) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(3.5.w),
        onTap: onTap,
        child: Ink(
          decoration: BoxDecoration(
            gradient: LinearGradient(colors: [color, color.withOpacity(0.7)]),
            borderRadius: BorderRadius.circular(3.5.w),
            boxShadow: [BoxShadow(color: color.withOpacity(0.15), blurRadius: 1.5.h, offset: Offset(0, 0.7.h))],
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 2.5.w, vertical: 2.2.h),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, color: Colors.white, size: 3.h),
                SizedBox(width: 1.5.w),
                Text(
                  label,
                  style: TextStyle(fontFamily: 'JannaR', fontSize: 2.2.h, fontWeight: FontWeight.bold, color: Colors.white),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _formatDuration(Duration d) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final minutes = twoDigits(d.inMinutes.remainder(60));
    final seconds = twoDigits(d.inSeconds.remainder(60));
    return '${d.inHours > 0 ? '${twoDigits(d.inHours)}:' : ''}$minutes:$seconds';
  }
}
