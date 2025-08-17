import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:gateofgames/global/app_colors.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:syncfusion_flutter_calendar/calendar.dart';
import 'user_online_log_page.dart';

class ManagerSessionsCalendarPage extends StatefulWidget {
  final String managerPhone;
  final String managerName;
  const ManagerSessionsCalendarPage({super.key, required this.managerPhone, required this.managerName});

  @override
  State<ManagerSessionsCalendarPage> createState() => _ManagerSessionsCalendarPageState();
}

class _ManagerSessionsCalendarPageState extends State<ManagerSessionsCalendarPage> {
  CalendarView _calendarView = CalendarView.schedule;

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
            'جلسات المدير: ${widget.managerName}',
            style: TextStyle(fontFamily: 'JannaR', fontWeight: FontWeight.bold, fontSize: 18.sp, color: Colors.white),
          ),
          centerTitle: true,
        ),
        body: StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance.collection('onlineLog').where('phone', isEqualTo: widget.managerPhone).orderBy('start', descending: true).snapshots(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              return Center(
                child: Text(
                  'خطأ في تحميل السجلات',
                  style: TextStyle(fontFamily: 'JannaR', color: Colors.red),
                ),
              );
            }
            final docs = snapshot.data?.docs ?? [];
            if (docs.isEmpty) {
              return Center(
                child: Text(
                  'لا توجد جلسات لهذا المدير',
                  style: TextStyle(fontFamily: 'JannaR', color: Colors.grey),
                ),
              );
            }
            final List<Appointment> appointments = [];
            for (var doc in docs) {
              final data = doc.data() as Map<String, dynamic>?;
              final start = (data != null ? data['start'] as Timestamp? : null)?.toDate();
              final end = (data != null ? data['end'] as Timestamp? : null)?.toDate();
              if (start != null && end != null) {
                appointments.add(
                  Appointment(
                    startTime: start,
                    endTime: end,
                    // subject: 'جلسة مدير',
                    color: Colors.deepPurple.shade200,
                    subject: 'المدة: ${formatDuration((data != null && data.containsKey('duration')) ? data['duration'] ?? 0 : 0)}',
                  ),
                );
              }
            }
            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      DropdownButton<CalendarView>(
                        value: _calendarView,
                        items: CalendarView.values
                            .where((v) => v != CalendarView.timelineDay && v != CalendarView.timelineWeek && v != CalendarView.timelineMonth)
                            .map(
                              (view) => DropdownMenuItem(
                                value: view,
                                child: Text(_getViewName(view), style: const TextStyle(fontFamily: 'JannaR')),
                              ),
                            )
                            .toList(),
                        onChanged: (view) {
                          if (view != null) {
                            setState(() {
                              _calendarView = view;
                            });
                          }
                        },
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: SfCalendar(
                    view: _calendarView,
                    dataSource: OnlineLogDataSource(appointments),
                    scheduleViewSettings: ScheduleViewSettings(appointmentItemHeight: 70, hideEmptyScheduleWeek: true, weekHeaderSettings: WeekHeaderSettings(height: 40)),
                    monthViewSettings: MonthViewSettings(
                      appointmentDisplayMode: MonthAppointmentDisplayMode.appointment,
                      agendaItemHeight: 50,
                      agendaStyle: AgendaStyle(
                        backgroundColor: Colors.deepPurple.shade50,
                        appointmentTextStyle: TextStyle(fontFamily: 'JannaR', fontSize: 14, color: Colors.black87),
                      ),
                    ),
                    todayHighlightColor: AppColors.primary,
                    headerStyle: CalendarHeaderStyle(
                      textStyle: TextStyle(fontFamily: 'JannaR', fontWeight: FontWeight.bold, fontSize: 18, color: AppColors.primary),
                    ),
                    appointmentTextStyle: TextStyle(fontFamily: 'JannaR', fontSize: 15, color: Colors.black),
                    timeSlotViewSettings: TimeSlotViewSettings(
                      timeTextStyle: TextStyle(fontFamily: 'JannaR', fontSize: 13, color: Colors.deepPurple),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
