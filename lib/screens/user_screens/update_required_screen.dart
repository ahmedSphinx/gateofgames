// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:in_app_update/in_app_update.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:gateofgames/global/app_data.dart';
import 'package:gateofgames/global/constants.dart';

class UpdateRequiredScreen extends StatefulWidget {
  final String appVersion;
  const UpdateRequiredScreen({Key? key, required this.appVersion}) : super(key: key);
  @override
  State<UpdateRequiredScreen> createState() => _UpdateRequiredScreenState();
}

class _UpdateRequiredScreenState extends State<UpdateRequiredScreen> {
  bool canUpdateLater = false;

  check() async {
    final doc = await FirebaseFirestore.instance.collection('settings').doc('versions').get();

    if (doc.exists) {
      canUpdateLater = doc.data()?['later'] ?? false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return WillPopScope(
      onWillPop: () async => false, // Prevent back navigation
      child: Scaffold(
        body: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: isDark ? [colorScheme.surfaceVariant.withOpacity(0.7), colorScheme.background] : [colorScheme.primary.withOpacity(0.08), colorScheme.surface],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Card(
                elevation: 12,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
                clipBehavior: Clip.antiAlias,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 36),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TweenAnimationBuilder<double>(
                        tween: Tween(begin: 0.8, end: 1.0),
                        duration: const Duration(milliseconds: 700),
                        curve: Curves.elasticOut,
                        builder: (context, scale, child) => Transform.scale(scale: scale, child: child),
                        child: Container(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            boxShadow: [BoxShadow(color: colorScheme.primary.withOpacity(0.18), blurRadius: 32, spreadRadius: 2)],
                          ),
                          child: Icon(Icons.system_update_rounded, color: colorScheme.primary, size: 80),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        'تحديث مطلوب',
                        style: TextStyle(color: colorScheme.primary, fontWeight: FontWeight.bold, fontSize: 30, fontFamily: 'JannaR', letterSpacing: 1.2),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 14),
                      Text(
                        'يرجى تحديث التطبيق لأحدث إصدار للاستمرار في استخدام جميع الميزات.',
                        style: TextStyle(color: colorScheme.onSurface.withOpacity(0.85), fontSize: 17, fontFamily: 'JannaR', height: 1.6),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 28),
                      Divider(color: colorScheme.outline.withOpacity(0.25), thickness: 1, height: 1),
                      const SizedBox(height: 24),
                      if (canUpdateLater)
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: colorScheme.secondary,
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                              elevation: 2,
                            ),
                            onPressed: () async {
                              final user = FirebaseAuth.instance.currentUser;
                              if (user != null) {
                                await UserData.updateUser(user.phoneNumber!, {'appVersion': widget.appVersion});
                              }
                              // Return to splash screen to continue app flow
                              Navigator.of(context).pushReplacementNamed('/');
                            },
                            child: const Text('تحديث لاحقاً', style: TextStyle(fontSize: 18)),
                          ),
                        ),
if (canUpdateLater) const SizedBox(height: 14),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: colorScheme.primary,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                            elevation: 0,
                          ),
                          icon: const Icon(Icons.open_in_new_rounded),
                          onPressed: () async {
                            try {
                              final result = await InAppUpdate.checkForUpdate();
                              Constarcts.myLoggingINS(result);
                              if (result.updateAvailability == UpdateAvailability.updateAvailable) {
                                await InAppUpdate.performImmediateUpdate();
                              } else {
                                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('لا يوجد تحديث متاح حالياً.')));
                              }
                            } on PlatformException {
                              debugPrint("In-app update failed");
                            }
                          },
                          label: const Text('تحديث الان', style: TextStyle(fontSize: 18)),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
