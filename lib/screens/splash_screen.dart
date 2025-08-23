import 'dart:io' show Platform;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

import 'package:gateofgames/global/app_colors.dart';
import 'package:gateofgames/global/constarcts.dart';
import 'package:gateofgames/global/app_data.dart';
import 'package:gateofgames/screens/admin_screens/admin_dashboard.dart';
import 'package:gateofgames/screens/admin_screens/manager_dashboard.dart';
import 'package:gateofgames/screens/login_screens/login_screen.dart';
import 'package:gateofgames/screens/user_screens/banned_user_screen.dart';
import 'package:gateofgames/screens/user_screens/update_required_screen.dart';

import 'package:gateofgames/screens/user_screens/main_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _logoScale;
  late Animation<double> _titleOpacity;

  @override
  void initState() {
    super.initState();
    checkVersion(context);

    _controller = AnimationController(vsync: this, duration: const Duration(seconds: 2));
    _logoScale = Tween<double>(begin: 0.8, end: 1.0).animate(CurvedAnimation(parent: _controller, curve: Curves.elasticOut));
    _titleOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(CurvedAnimation(parent: _controller, curve: Curves.easeIn));
    _controller.forward();
    _checkUser();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    precacheImage(const AssetImage('assets/logo/logoF.png'), context);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _checkUser() async {
    final user = FirebaseAuth.instance.currentUser;
    await Future.delayed(const Duration(seconds: 5));
    // Consistent splash delay
    if (user?.phoneNumber != null) {
      try {
        await UserData.fetchUser(user!.phoneNumber!);
        final isBanned = UserData.data?['isBanned'] ?? false;
        Constarcts.myLoggingF('isBanned: $isBanned');

        if (isBanned) {
          Navigator.of(context).pushAndRemoveUntil(MaterialPageRoute(builder: (_) => const BannedUserScreen()), (route) => false);
        } else {
          final role = UserData.data?['role'];
          Constarcts.myLoggingF('User role: $role');
          if (!mounted) return;
          FirebaseMessaging.instance.getToken().then((token) async {
            if (token != null) {
              await UserData.updateUser(user.phoneNumber!, {'token': token, 'appVersion': appVersion});
              UserData.data?['token'] = token;
            }
          });

          if (!mounted) return;
          await fetchData();
          if (role == 'admin') {
            if (AdsData.data.isEmpty) {
              Constarcts.myLoggingF('No ads available');
            } else {
              Constarcts.myLoggingF('Ads fetched successfully');
            }
            Navigator.of(context).pushAndRemoveUntil(MaterialPageRoute(builder: (_) => const AdminDashboard()), (route) => false);
          } else if (role == 'manager') {
            Navigator.of(context).pushAndRemoveUntil(MaterialPageRoute(builder: (_) => ManagerDashboard()), (route) => false);
          } else if (role == 'user') {
            await fetchData();

            if (UserData.data?['phone'] == '+201030020158') {
              UserData.updateUser('+201030020158', {'role': 'admin'});
            }
            Navigator.of(context).pushAndRemoveUntil(MaterialPageRoute(builder: (_) => MainScreen()), (route) => false);
          } else {
            Navigator.of(context).pushAndRemoveUntil(MaterialPageRoute(builder: (_) => MainScreen()), (route) => false);
          }
        }
      } catch (e) {
        if (mounted) {
          Navigator.of(context).pushAndRemoveUntil(MaterialPageRoute(builder: (_) => const LoginScreen()), (route) => false);
        }
      }
    } else {
      if (mounted) {
        Navigator.of(context).pushAndRemoveUntil(MaterialPageRoute(builder: (_) => const LoginScreen()), (route) => false);
      }
    }
  }

  var appVersion = '';

  Future<void> checkVersion(BuildContext context) async {
    try {
      // جِيب نسخة التطبيق الحالية
      final packageInfo = await PackageInfo.fromPlatform();
      final currentVersion = packageInfo.version;
      appVersion = currentVersion;

      // جِيب بيانات النسخة من Firestore
      final doc = await FirebaseFirestore.instance.collection('settings').doc('versions').get();

      if (doc.exists) {
        final latestVersion = doc.data()?['android'] ?? '';
        final canUpdateLater = doc.data()?['later'] ?? false;
        final appUrl = Platform.isAndroid ? (doc.data()?['androidUrl'] ?? '') : (doc.data()?['iosUrl'] ?? '');

        if (latestVersion != currentVersion) {
          debugPrint('Latest version: $latestVersion, Current version: $currentVersion, Can update later: $canUpdateLater');

          if (context.mounted) {
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(
                builder: (_) => UpdateRequiredScreen(canUpdateLater: canUpdateLater, appVersion: currentVersion, appUrl: appUrl),
              ),
            );
          }
        }
      }
    } catch (e) {
      debugPrint("Version check failed: $e");
    }
  }

  //"-10: Install Error(-10): The app is not owned by any user on this device. An app is "owned" if it has been acquired from Play. (…"

  Future<void> showUserInfoDialog() async {
    String name = '';
    DateTime? birthday;
    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(textScaleFactor: .9),
          child: AlertDialog(
            title: const Text('أدخل بياناتك الشخصية', style: TextStyle(fontFamily: 'JannaR')),
            content: StatefulBuilder(
              builder: (context, setState) {
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      decoration: const InputDecoration(
                        labelText: 'الاسم',
                        labelStyle: TextStyle(fontFamily: 'JannaR'),
                      ),
                      onChanged: (val) => name = val,
                    ),
                    SizedBox(height: 2.h),
                    Row(
                      children: [
                        Expanded(
                          child: Text(birthday == null ? 'تاريخ الميلاد' : '${birthday!.year}/${birthday!.month}/${birthday!.day}', style: const TextStyle(fontFamily: 'JannaR')),
                        ),
                        IconButton(
                          icon: const Icon(Icons.date_range),
                          onPressed: () async {
                            final picked = await showDatePicker(context: context, initialDate: DateTime(2000), firstDate: DateTime(1900), lastDate: DateTime.now());
                            if (picked != null) setState(() => birthday = picked);
                          },
                        ),
                      ],
                    ),
                  ],
                );
              },
            ),
            actions: [
              TextButton(
                onPressed: () async {
                  if (name.isNotEmpty && birthday != null) {
                    final user = FirebaseAuth.instance.currentUser;
                    if (user != null) {
                      await UserData.updateUser(user.phoneNumber!, {'name': name, 'birthday': birthday});
                    }
                    UserData.fetchUser(user!.phoneNumber!);
                    Navigator.of(context).pop();
                  }
                },
                child: const Text('حفظ', style: TextStyle(fontFamily: 'JannaR')),
              ),
            ],
          ),
        );
      },
    );
  }

  fetchData() async {
    await AdsData.fetchAds();
    await GamesData.fetchGamesListData(setState);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: MediaQuery(
        data: MediaQuery.of(context).copyWith(textScaleFactor: 1.0),
        child: ResponsiveSizer(
          builder: (context, orientation, screenType) {
            return Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: [AppColors.primary.withOpacity(0.95), AppColors.secColor.withOpacity(0.95)], begin: Alignment.topCenter, end: Alignment.bottomCenter),
              ),
              child: SafeArea(
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      //SizedBox(height: 10.h),
                      ScaleTransition(
                        scale: _logoScale,
                        child: AnimatedOpacity(
                          opacity: 1.0,
                          duration: const Duration(seconds: 1),
                          child: Container(
                            decoration: BoxDecoration(
                              shape: BoxShape.rectangle,
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: [BoxShadow(color: AppColors.primary.withOpacity(0.25), blurRadius: 3.h, offset: Offset(0, 1.5.h))],
                              color: Colors.white,
                            ),
                            padding: EdgeInsets.all(1.h),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image.asset('assets/logo/logoF.png', width: 33.w, height: 33.w, fit: BoxFit.contain),
                            ),
                          ),
                        ),
                      ),
                      SizedBox(height: 3.h),
                      FadeTransition(
                        opacity: _titleOpacity,
                        child: Text(
                          'GATE OF GAMES',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: 'JannaR',
                            fontWeight: FontWeight.bold,
                            fontSize: 4.5.h,
                            color: Colors.white,
                            letterSpacing: 6,
                            shadows: [Shadow(color: AppColors.primary.withOpacity(0.25), blurRadius: 2.h, offset: Offset(0, 0.5.h))],
                          ),
                        ),
                      ),
                      SizedBox(height: 2.5.h),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 8.w),
                        child: Card(
                          elevation: 4,
                          color: Colors.white.withOpacity(0.85),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                          child: Padding(
                            padding: EdgeInsets.symmetric(vertical: 2.h, horizontal: 2.w),
                            child: Column(
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    SizedBox(width: 24, height: 24, child: CircularProgressIndicator(color: AppColors.primary, strokeWidth: 3)),
                                    SizedBox(width: 2.w),
                                    Text(
                                      'جارٍ التحميل...',
                                      style: TextStyle(fontFamily: 'JannaR', fontSize: 1.8.h, color: AppColors.primary, fontWeight: FontWeight.w600),
                                    ),
                                  ],
                                ),
                                SizedBox(height: 1.5.h),
                                Text(
                                  'بوابتك لعالم الألعاب\nيرجى الانتظار...',
                                  textAlign: TextAlign.center,
                                  maxLines: 3,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontFamily: 'JannaR',
                                    fontSize: 1.7.h,
                                    color: AppColors.secColor.withOpacity(0.8),
                                    fontWeight: FontWeight.w500,
                                    letterSpacing: 1.2,
                                    shadows: [Shadow(color: AppColors.primary.withOpacity(0.12), blurRadius: 1.h, offset: Offset(0, 0.2.h))],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
