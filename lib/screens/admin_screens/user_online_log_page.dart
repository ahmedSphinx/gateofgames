import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:gateofgames/global/app_colors.dart';
import 'package:gateofgames/screens/admin_screens/manager_sessions_calendar_page.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:syncfusion_flutter_calendar/calendar.dart';

class UserOnlineLogPage extends StatefulWidget {
  const UserOnlineLogPage({super.key});

  @override
  State<UserOnlineLogPage> createState() => _UserOnlineLogPageState();
}

class _UserOnlineLogPageState extends State<UserOnlineLogPage> {
  final CalendarView _calendarView = CalendarView.schedule;

  String _getViewName(CalendarView view) {
    switch (view) {
      case CalendarView.day:
        return 'يوم';
      case CalendarView.week:
        return 'أسبوع';
      case CalendarView.month:
        return 'شهر';
      case CalendarView.schedule:
        return 'جدول';
      default:
        return view.toString();
    }
  }

  @override
  Widget build(BuildContext context) {
    return MediaQuery(
      data: MediaQuery.of(context).copyWith(textScaleFactor: .9),
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: AppColors.primary,
          title: Text(
            'قائمة المديرين',
            style: TextStyle(fontFamily: 'JannaR', fontWeight: FontWeight.bold, fontSize: 20.sp, color: Colors.white),
          ),
          centerTitle: true,
          elevation: 6,
          shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(bottom: Radius.circular(24))),
        ),
        body: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(colors: [AppColors.primary.withOpacity(0.08), Colors.white], begin: Alignment.topCenter, end: Alignment.bottomCenter),
          ),
          child: StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance.collection('onlineLog').orderBy('start', descending: true).snapshots(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snapshot.hasError) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.error_outline, color: Colors.red, size: 5.h),
                      SizedBox(height: 2.h),
                      Text(
                        'خطأ في تحميل السجلات',
                        style: TextStyle(fontFamily: 'JannaR', color: Colors.red, fontSize: 2.h),
                      ),
                    ],
                  ),
                );
              }
              final docs = snapshot.data?.docs ?? [];
              if (docs.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.info_outline, color: Colors.grey, size: 5.h),
                      SizedBox(height: 2.h),
                      Text(
                        'لا توجد سجلات متاحة',
                        style: TextStyle(fontFamily: 'JannaR', color: Colors.grey, fontSize: 2.h),
                      ),
                    ],
                  ),
                );
              }
              // Build unique manager list
              final Map<String, String> managers = {};
              for (var doc in docs) {
                final data = doc.data() as Map<String, dynamic>?;
                final phone = (data != null && data.containsKey('phone')) ? data['phone'] ?? '' : '';
                final name = (data != null && data.containsKey('user')) ? data['user'] ?? 'غير معروف' : 'غير معروف';
                if (phone.isNotEmpty) {
                  managers[phone] = name;
                }
              }
              return ListView.separated(
                padding: EdgeInsets.symmetric(vertical: 2.h, horizontal: 3.w),
                itemCount: managers.length,
                separatorBuilder: (context, idx) => SizedBox(height: 2.h),
                itemBuilder: (context, idx) {
                  final phone = managers.keys.elementAt(idx);
                  final name = managers[phone]!;
                  return Card(
                    elevation: 4,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(2.h)),
                    color: Colors.deepPurple.shade50,
                    child: ListTile(
                      leading: Icon(Icons.person, color: AppColors.primary, size: 3.2.h),
                      title: Text(
                        name,
                        style: TextStyle(fontFamily: 'JannaR', fontWeight: FontWeight.bold, fontSize: 2.h),
                      ),
                      subtitle: Text(
                        phone,
                        style: TextStyle(fontFamily: 'JannaR', fontSize: 1.7.h, color: Colors.deepPurple),
                      ),
                      trailing: Icon(Icons.arrow_forward_ios, color: AppColors.primary),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => ManagerSessionsCalendarPage(managerPhone: phone, managerName: name),
                          ),
                        );
                      },
                    ),
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }
}

class OnlineLogDataSource extends CalendarDataSource {
  OnlineLogDataSource(List<Appointment> source) {
    appointments = source;
  }
}

String formatDuration(dynamic duration) {
  if (duration is int || duration is double) {
    final d = Duration(seconds: duration is int ? duration : (duration as double).toInt());
    final hours = d.inHours;
    final minutes = d.inMinutes.remainder(60);
    final seconds = d.inSeconds.remainder(60);
    if (hours > 0) {
      return '$hours ساعة، $minutes دقيقة، $seconds ثانية';
    } else if (minutes > 0) {
      return '$minutes دقيقة، $seconds ثانية';
    } else {
      return '$seconds ثانية';
    }
  }
  return '-';
}
