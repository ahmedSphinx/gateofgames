import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:gateofgames/global/app_data.dart';
import 'package:gateofgames/main.dart';
import 'package:gateofgames/screens/login_screens/login_screen.dart';

class BannedUserScreen extends StatelessWidget {
  const BannedUserScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      backgroundColor: colorScheme.background,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Card(
            elevation: 10,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
            clipBehavior: Clip.antiAlias,
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: isDark ? [colorScheme.surfaceVariant.withOpacity(0.7), colorScheme.background] : [colorScheme.primary.withOpacity(0.08), colorScheme.surface],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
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
                        boxShadow: [BoxShadow(color: colorScheme.error.withOpacity(0.18), blurRadius: 32, spreadRadius: 2)],
                      ),
                      child: Icon(Icons.block_rounded, color: colorScheme.error, size: 90),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    'انت معاقب 🖕',
                    style: TextStyle(color: colorScheme.error, fontWeight: FontWeight.bold, fontSize: 32, fontFamily: 'JannaR', letterSpacing: 1.2),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'تم حظرك من استخدام التطبيق بسبب انتهاكك لسياسات الاستخدام. يرجى التواصل مع الإدارة لمزيد من التفاصيل أو إذا كنت تعتقد أن هذا الحظر تم عن طريق الخطأ.',
                    style: TextStyle(color: colorScheme.onSurface.withOpacity(0.85), fontSize: 16, fontFamily: 'JannaR', height: 1.6),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 28),
                  Divider(color: colorScheme.outline.withOpacity(0.25), thickness: 1, height: 1),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: colorScheme.primary,

                        padding: const EdgeInsets.symmetric(horizontal: 0, vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        elevation: 2,
                      ),
                      icon: const Icon(Icons.logout_rounded),
                      label: const Text('تسجيل الخروج', style: TextStyle(fontSize: 18)),
                      onPressed: () async {
                        await FirebaseAuth.instance.signOut();
                        Navigator.of(context).pushAndRemoveUntil(MaterialPageRoute(builder: (_) => const LoginScreen()), (route) => false);
                      },
                    ),
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: colorScheme.secondary,

                        padding: const EdgeInsets.symmetric(horizontal: 0, vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        elevation: 0,
                      ),
                      icon: const Icon(Icons.refresh_rounded),
                      label: const Text('حاول مرة أخرى', style: TextStyle(fontSize: 18)),
                      onPressed: () async {
                        final user = FirebaseAuth.instance.currentUser;
                        if (user != null) {
                          try {
                            await UserData.fetchUser(user.phoneNumber!);
                            final isBanned = UserData.data?['isBanned'] == true;
                            if (!isBanned) {
                              Navigator.of(context).pushAndRemoveUntil(MaterialPageRoute(builder: (_) => MyApp()), (route) => false);
                            } else {
                              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('ما زلت محظوراً.')));
                            }
                          } catch (e) {
                            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('تعذر التحقق من الحالة.')));
                          }
                        }
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
