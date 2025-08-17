import 'package:flutter/material.dart';
import 'package:gateofgames/global/app_colors.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

class NoInternetScreen extends StatelessWidget {
  final VoidCallback onRetry;
  const NoInternetScreen({super.key, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 8.w),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.wifi_off, color: Colors.red[700], size: 80),
              SizedBox(height: 3.h),
              Text(
                'لا يوجد اتصال بالإنترنت',
                style: TextStyle(fontFamily: 'Janna', fontWeight: FontWeight.bold, fontSize: 22.sp, color: Colors.red[700]),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 2.h),
              Text(
                'يرجى التحقق من اتصالك بالإنترنت ثم اضغط على زر إعادة المحاولة.',
                style: TextStyle(fontFamily: 'Janna', fontSize: 16.sp, color: Colors.grey[700]),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 4.h),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  elevation: 4,
                ),
                icon: Icon(Icons.refresh, color: Colors.white, size: 24),
                label: Text(
                  'إعادة المحاولة',
                  style: TextStyle(fontFamily: 'Janna', fontWeight: FontWeight.bold, fontSize: 18.sp, color: Colors.white),
                ),
                onPressed: onRetry,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
