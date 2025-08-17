import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:gateofgames/global/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

class CountdownTimerWidget extends StatefulWidget {
  static String formatDate(dynamic timestamp, {handm = true}) {
    DateTime? dt;
    if (timestamp is Timestamp) {
      dt = timestamp.toDate();
    } else if (timestamp is String) {
      dt = DateTime.tryParse(timestamp);
    } else if (timestamp is DateTime) {
      dt = timestamp;
    }
    if (dt != null) {
      if (handm) {
        return '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}_${dt.year.toString().padLeft(2, '0')}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';
      } else {
        return '${dt.year.toString().padLeft(2, '0')}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';
      }
    }
    return timestamp.toString();
  }

  final DateTime expiryDate;
  final Color expiryDateColor;
  final String type;
  final Function? fun;
  const CountdownTimerWidget({super.key, required this.expiryDate, required this.expiryDateColor, required this.type, this.fun});

  @override
  State<CountdownTimerWidget> createState() => _CountdownTimerWidgetState();
}

class _CountdownTimerWidgetState extends State<CountdownTimerWidget> {
  late Duration remaining;
  late final Ticker _ticker;

  @override
  void initState() {
    super.initState();
    remaining = widget.expiryDate.difference(DateTime.now());
    _ticker = Ticker(_onTick)..start();
  }

  void _onTick(Duration elapsed) {
    final newRemaining = widget.expiryDate.difference(DateTime.now());
    if (mounted) {
      setState(() {
        remaining = newRemaining;
      });
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MediaQuery(
      data: MediaQuery.of(context).copyWith(textScaleFactor: .9),
      child: Builder(
        builder: (builder) {
          if (remaining.isNegative) {
            if (widget.type == 'ad') {
              widget.fun?.call();
              return Tooltip(
                message: 'تاريخ الانتهاء: ${CountdownTimerWidget.formatDate(widget.expiryDate, handm: false)}',
                child: Text(
                  'انتهى الاعلان',
                  style: TextStyle(fontSize: 15, color: Colors.red, fontFamily: 'JannaR', fontWeight: FontWeight.bold),
                ),
              );
            }
            return Tooltip(
              message: 'تاريخ الانتهاء: ${CountdownTimerWidget.formatDate(widget.expiryDate, handm: false)}',
              child: Text(
                'انتهى العرض',
                style: TextStyle(fontSize: 15, color: Colors.red, fontFamily: 'JannaR', fontWeight: FontWeight.bold),
              ),
            );
          }
          final days = remaining.inDays;
          final hours = remaining.inHours % 24;
          final minutes = remaining.inMinutes % 60;
          final seconds = remaining.inSeconds % 60;
          if (widget.type == 'ad') {
            return Tooltip(
              message: 'تاريخ الانتهاء: ${CountdownTimerWidget.formatDate(widget.expiryDate, handm: false)}',
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(color: widget.expiryDateColor.withOpacity(0.12), borderRadius: BorderRadius.circular(8)),
                child: Center(
                  child: Text(
                    'متبقي ${days > 0 ? '$days يوم ' : ''}${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')} علي نيهاية الاعلان',
                    key: const Key('productDescription'),
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 15, color: widget.expiryDateColor, fontFamily: 'JannaR', fontWeight: FontWeight.bold, letterSpacing: 0.5),
                  ),
                ),
              ),
            );
          }
          return Tooltip(
            message: 'تاريخ الانتهاء: ${CountdownTimerWidget.formatDate(widget.expiryDate, handm: false)}',
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(color: widget.expiryDateColor.withOpacity(0.12), borderRadius: BorderRadius.circular(8)),
              child: Text(
                'حتى ${days > 0 ? '$days يوم ' : ''}${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}',
                key: const Key('productDescription'),
                style: TextStyle(fontSize: 15, color: widget.expiryDateColor, fontFamily: 'JannaR', fontWeight: FontWeight.bold, letterSpacing: 0.5),
              ),
            ),
          );
        },
      ),
    );
  }
}
