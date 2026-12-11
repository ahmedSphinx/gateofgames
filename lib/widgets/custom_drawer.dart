import 'package:cached_network_image/cached_network_image.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:gateofgames/global/app_colors.dart';
import 'package:gateofgames/screens/user_screens/favorites_list_screen.dart';
import 'package:gateofgames/screens/user_screens/user_profile_preview_screen.dart';
import 'package:in_app_review/in_app_review.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

import '../global/constants.dart';
import '../global/app_data.dart';
import '../main.dart';
import '../screens/user_screens/daily_gifts_screen.dart';
import '../screens/user_screens/my_ads/user_ads_preview.dart';
import '../screens/user_screens/report_chat_screen.dart';
import 'theme_screen.dart';

class CustomDrawer extends StatefulWidget {
  const CustomDrawer({super.key});

  @override
  State<CustomDrawer> createState() => _CustomDrawerState();
}

class _CustomDrawerState extends State<CustomDrawer> {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return ResponsiveSizer(
      builder: (context, orientation, screenType) {
        final drawerWidth = MediaQuery.of(context).size.width * ((screenType == ScreenType.mobile && orientation == Orientation.portrait) ? 0.75 : 0.5);
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(1.0)),
          child: SizedBox(
            width: drawerWidth,
            child: Drawer(
              backgroundColor: colorScheme.background,
              child: Column(
                children: [
                  Expanded(
                    child: ListView(
                      //  shrinkWrap: true,
                      padding: EdgeInsets.zero,
                      children: [
                        // --- Profile Header ---
                        Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(colors: [AppColors.primary, AppColors.secColor], begin: Alignment.topLeft, end: Alignment.bottomRight),
                          ),
                          child: SafeArea(
                            child: SingleChildScrollView(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.end,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.all(18.0),
                                    child: CircleAvatar(
                                      radius: 10.w,
                                      backgroundColor: isDark ? colorScheme.surface : Colors.grey,
                                      child: (UserData.data?['profile'] != null && (UserData.data?['profile'] as String).isNotEmpty)
                                          ? ClipOval(
                                              child: CachedNetworkImage(
                                                imageUrl: UserData.data!['profile'],
                                                width: 18.w,
                                                height: 18.w,
                                                fit: BoxFit.cover,
                                                placeholder: (context, url) => Center(child: CircularProgressIndicator()),
                                                errorWidget: (context, url, error) => Icon(Icons.person, color: AppColors.primary, size: 8.w),
                                              ),
                                            )
                                          : Icon(Icons.person, color: AppColors.primary, size: 8.w),
                                    ),
                                  ),
                                  SizedBox(height: 2.h, width: 50.w),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 8.0),
                                    child: Text(
                                      UserData.data?['name'] ?? 'اسم المستخدم ${UserData.data?['role'] == 'admin' ? ' ادمن' : ' عميل'}',
                                      textDirection: TextDirection.rtl,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(color: Colors.white, fontSize: 6.2.w, fontFamily: 'JannaR', fontWeight: FontWeight.bold),
                                    ),
                                  ),
                                  SizedBox(height: 0.5.h),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 8.0),
                                    child: Text(
                                      UserData.data?['phone'] ?? '',
                                      textDirection: TextDirection.ltr,
                                      style: TextStyle(color: Colors.white, fontSize: 3.5.w, fontFamily: 'JannaR'),
                                    ),
                                  ),
                                  SizedBox(height: 0.5.h),
                                ],
                              ),
                            ),
                          ),
                        ),

                        // --- Drawer Items Grouped ---
                        drawerTile(
                          icon: Icons.edit_outlined,
                          iconColor: AppColors.primary,
                          label: 'تعديل الملف الشخصي',
                          tooltip: 'تعديل الملف الشخصي',
                          onTap: () {
                            showEditProfileSheet(context, setState);
                          },
                        ),
                        Divider(color: colorScheme.outline.withOpacity(0.3), height: 2),
                        drawerTile(
                          icon: Icons.favorite_outlined,
                          iconColor: AppColors.red,
                          label: 'المفضلات',
                          tooltip: 'المفضلات',
                          onTap: () {
                            Navigator.of(context).pop();
                            Navigator.of(context).push(MaterialPageRoute(builder: (_) => FavoritesListScreen(isNeedAppBar: true)));
                          },
                        ),
                        Divider(color: colorScheme.outline.withOpacity(0.3), height: 2),
                        Builder(
                          builder: (context) {
                            if (UserData.data != null) {
                              if (UserData.data!['needTutorial']) {
                                Constarcts.createTutorial().then((_) => Constarcts.showTutorial(context));
                              }
                            }
                            /*   RateService._alreadyAskedWithin(Duration(days: 1)).then((alreadyAsked) {
                            Constarcts.myLoggingF('${RateService._askedKey} $alreadyAsked');
                          }); */
                            return SizedBox(
                              child: drawerTile(
                                key: Constarcts.keyBottomdailyGifts,
                                icon: Icons.card_giftcard_outlined,
                                iconColor: AppColors.orangeBold,
                                label: 'المكافئه اليوميه',
                                tooltip: 'المكافئه اليوميه',
                                onTap: () {
                                  Navigator.of(context).pop();
                                  Navigator.of(context).push(MaterialPageRoute(builder: (_) => DailyGiftsScreen()));
                                },
                              ),
                            );
                          },
                        ),
                        Divider(color: colorScheme.outline.withOpacity(0.3), height: 2),
                        drawerTile(
                          icon: Icons.campaign,
                          iconColor: AppColors.secColor.withOpacity(.8),
                          label: 'إعلاناتي',
                          tooltip: "إعلاناتي",
                          onTap: () {
                            Navigator.of(context).pop();
                            Navigator.of(context).push(MaterialPageRoute(builder: (_) => UserAdsPreview()));
                          },
                        ),
                        Divider(color: colorScheme.outline.withOpacity(0.3), height: 2),
                        drawerTile(
                          icon: Icons.nights_stay,
                          iconColor: colorScheme.onPrimary,
                          label: 'الوضع الداكن',
                          tooltip: 'الوضع الداكن',
                          onTap: () async {
                            Navigator.of(context).pop();
                            showModalBottomSheet(
                              context: context,
                              backgroundColor: Colors.transparent,
                              isScrollControlled: true,
                              shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
                              builder: (context) {
                                return Material(
                                  borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
                                  child: ThemeToggleScreen(),
                                );
                              },
                            );
                          },
                        ),
                        Divider(color: colorScheme.outline.withOpacity(0.3), height: 2),
                        drawerTile(
                          icon: Icons.star_border,
                          iconColor: AppColors.coins,
                          label: 'تقييم التطبيق',
                          tooltip: 'تقييم التطبيق',
                          onTap: () {
                            Navigator.of(context).pop();
                            RateService.requestAfterFirstFrame(iosAppStoreId: '');
                          },
                        ),
                        Divider(color: colorScheme.outline.withOpacity(0.3), height: 2),

                        drawerTile(
                          icon: Icons.support_agent,
                          iconColor: AppColors.primary,
                          label: 'الدعم الفني',
                          tooltip: 'الدعم الفني',
                          onTap: () {
                            Navigator.of(context).pop();
                            Navigator.of(context).push(MaterialPageRoute(builder: (_) => ReportChatScreen()));
                          },
                        ),
                        Divider(color: colorScheme.outline.withOpacity(0.3), height: 2),
                        drawerTile(
                          icon: Icons.info_outline,
                          iconColor: AppColors.boldGrey,
                          label: 'سياسة الخصوصيه',
                          tooltip: 'سياسة الخصوصيه',
                          onTap: () {
                            Navigator.of(context).pop();
                            launchUrl(Uri.parse('https://ahmedsphinx.github.io/privacy-policy/privacy-policy.html'), mode: LaunchMode.externalApplication);
                          },
                        ),

                        /* 
        
        
         */
                        Divider(color: colorScheme.outline.withOpacity(0.3), height: 2),
                        drawerTile(
                          icon: Icons.logout_outlined,
                          iconColor: Colors.red,
                          label: 'تسجيل الخروج',
                          tooltip: 'تسجيل الخروج',
                          onTap: () async {
                            final confirm = await showDialog<bool>(
                              context: context,
                              builder: (context) => MediaQuery(
                                data: MediaQuery.of(context).copyWith(textScaleFactor: .9),
                                child: AlertDialog(
                                  backgroundColor: colorScheme.background,
                                  title: Text(
                                    'هل تريد تسجيل الخروج؟',
                                    style: TextStyle(fontFamily: 'JannaR', fontWeight: FontWeight.bold, color: colorScheme.onBackground),
                                  ),
                                  content: Text(
                                    'هل أنت متأكد أنك تريد تسجيل الخروج؟',
                                    style: TextStyle(fontFamily: 'JannaR', color: colorScheme.onBackground),
                                  ),
                                  actions: [
                                    TextButton(
                                      onPressed: () => Navigator.of(context).pop(false),
                                      child: Text(
                                        'إلغاء',
                                        style: TextStyle(fontFamily: 'JannaR', color: colorScheme.primary),
                                      ),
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
                        ),
                      ],
                    ),
                  ),
                  Divider(color: colorScheme.outline.withOpacity(0.3), height: 2),
                  if (UserData.data != null && UserData.data!['appVersion'] != null)
                    drawerTile(icon: Icons.info_outline, iconColor: Colors.grey, label: 'نسخه رقم ${UserData.data!['appVersion'].toString() ?? '-0.0.0-'}', tooltip: 'نسخه التطبيق', onTap: () {}),
                ],
              ),
            ),
          ),
        );
      },
    );
  } /* 
  
 
   */

  drawerTile({required IconData icon, required Color iconColor, required String label, required VoidCallback onTap, String? tooltip, Key? key}) {
    return Semantics(
      label: label,
      button: true,
      child: Tooltip(
        message: tooltip ?? label,
        child: ListTile(
          contentPadding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 0.05.h),
          leading: Icon(icon, color: iconColor, size: 6.w),
          title: Text(
            label,
            key: key,
            style: TextStyle(fontFamily: 'JannaR', fontSize: 3.8.w, fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.onBackground.withOpacity(0.7)),
          ),
          onTap: onTap,
        ),
      ),
    );
  }
}

class RateService {
  static const _askedKey = 'rate_asked_at';

  static Future<bool> _alreadyAskedWithin(Duration d) async {
    final prefs = await SharedPreferences.getInstance();
    final ts = prefs.getInt(_askedKey);
    if (ts == null) return false;
    final last = DateTime.fromMillisecondsSinceEpoch(ts);
    return DateTime.now().difference(last) < d;
  }

  static Future<void> _markAsked() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_askedKey, DateTime.now().millisecondsSinceEpoch);
  }

  static Future<void> requestReviewSafely({String? iosAppStoreId}) async {
    final inAppReview = InAppReview.instance;

    // لا تطلب كثير
    if (await _alreadyAskedWithin(const Duration(days: 2))) return;

    // في debug افتح المتجر فقط
    if (kDebugMode) {
      await inAppReview.openStoreListing(appStoreId: iosAppStoreId);
      await _markAsked();
      return;
    }

    try {
      final available = await inAppReview.isAvailable();
      if (available) {
        await inAppReview.requestReview();
      } else {
        await inAppReview.openStoreListing(appStoreId: iosAppStoreId);
      }
      await _markAsked();
    } catch (_) {
      await inAppReview.openStoreListing(appStoreId: iosAppStoreId);
      await _markAsked();
    }
  }

  // استدعِ بعد أول frame
  static void requestAfterFirstFrame({String? iosAppStoreId}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      requestReviewSafely(iosAppStoreId: iosAppStoreId);
    });
  }
}
