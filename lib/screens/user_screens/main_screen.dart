import 'dart:ui';

import 'package:curved_labeled_navigation_bar/curved_navigation_bar.dart';
import 'package:curved_labeled_navigation_bar/curved_navigation_bar_item.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/services.dart';
import 'package:gateofgames/global/app_colors.dart';
import 'package:gateofgames/global/constarcts.dart';
import 'package:gateofgames/global/user_data.dart';
import 'package:gateofgames/main.dart';
import 'package:gateofgames/screens/user_screens/cart_list_screen.dart';
import 'package:gateofgames/screens/games_screens/games_list_screen.dart';
import 'package:gateofgames/screens/user_screens/confirem_special_Order.dart';
import 'package:gateofgames/screens/user_screens/daily_gifts_screen.dart';
import 'package:gateofgames/screens/user_screens/favorites_list_screen.dart';
import 'package:gateofgames/screens/services_Screens/services_list_screen.dart';
import 'package:flutter/material.dart';
import 'package:gateofgames/screens/user_screens/my_ads/user_ads_preview.dart';
import 'package:gateofgames/widgets/interstitial_ad_widget.dart';
import 'package:gateofgames/widgets/theme_screen.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:tutorial_coach_mark/tutorial_coach_mark.dart';

import 'package:gateofgames/screens/user_screens/user_profile_preview_screen.dart';
import 'package:gateofgames/screens/user_screens/report_chat_screen.dart';
import 'package:url_launcher/url_launcher.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> with WidgetsBindingObserver {
  final GlobalKey<CurvedNavigationBarState> _bottomNavigationKey = GlobalKey();

  int _currentIndex = 0;

  PageController? controller;
  @override
  void initState() {
    super.initState();
    InterstitialAdWidget.interstitialAd.loadAd(
      onAdClosed: () {
        Constarcts.myLoggingF('onAdClosed');
      },
      onAdFailed: () {
        Constarcts.myLoggingF('onAdFailed');
      },
    );
    controller = PageController(initialPage: _currentIndex);
    // Use onPageChanged instead of controller listener for better performance
    // Remove controller!.addListener
    if (!mounted) return;

    Future.delayed(const Duration(seconds: 5)).then((value) {
      if (UserData.data?['hasSpecialOrder'] ?? false) {
        if (UserData.data?['specialOrderStatus'] != 'paid') {
          return Navigator.of(context).pushAndRemoveUntil(MaterialPageRoute(builder: (_) => ConfirmSpecialOrderScreen(orderId: UserData.data?['specialOrderId'])), (route) => false);
        }
      }
      if (UserData.data!['needTutorial']) {
        createTutorial().then((_) => showTutorial());
      } else {
        InterstitialAdWidget.interstitialAd.showAd();
      }
    });
  }

  var children = [GamesListScreen(), ServicesListScreen(), FavoritesListScreen(isNeedAppBar: false), UserProfileReviewScreen()];
  // var children = [Container(), Container(), Container(), Container()];

  void _onTabTapped(int index) {
    HapticFeedback.lightImpact(); // Add haptic feedback for better UX
    setState(() {
      _currentIndex = index;
    });
    controller?.jumpToPage(index);
    if (UserData.data!['needTutorial'] ?? true) {
      createTutorial().then((_) => showTutorial());
    }
  }

  final GlobalKey<ScaffoldState> _scaffoldkey = GlobalKey();

  @override
  void dispose() {
    // WidgetsBinding.instance.removeObserver(this);    // UserData.updateUser(UserData.data?['phone'] ?? '', {'isOnline': false});

    controller!.dispose();
    super.dispose();
  }

  /*   @override  void didChangeAppLifecycleState(AppLifecycleState state) {    final phone = UserData.data?['phone'] ?? '';    if (state == AppLifecycleState.resumed) {      UserData.updateUser(phone, {'isOnline': true, 'lastSeen': FieldValue.serverTimestamp()});    } else if (state == AppLifecycleState.paused || state == AppLifecycleState.inactive || state == AppLifecycleState.detached) {      UserData.updateUser(phone, {'isOnline': false, 'lastSeen': FieldValue.serverTimestamp()});    }  } */

  @override
  Widget build(BuildContext context) {
    // Constarcts.myLoggingF(tutorialCoachMarkTargetsDone.toString());
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final colorScheme = theme.colorScheme;

    return MediaQuery(
      data: MediaQuery.of(context).copyWith(textScaleFactor: 1.0),
      child: ResponsiveSizer(
        builder: (context, orientation, screenType) {
          return DefaultTextStyle(
            style: TextStyle(fontFamily: 'JannaR', fontSize: 16.sp, color: colorScheme.onBackground),
            child: Scaffold(
              key: _scaffoldkey,
              backgroundColor: colorScheme.background,

              appBar: PreferredSize(
                preferredSize: Size.fromHeight(9.h),
                child: MediaQuery(
                  data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(1.0)),
                  child: AppBar(
                    automaticallyImplyLeading: false,
                    flexibleSpace: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(colors: [const Color(0xFF4980FF), const Color(0xFF512DA8)], begin: Alignment.topLeft, end: Alignment.bottomRight),
                      ),
                    ),
                    backgroundColor: Colors.transparent,
                    elevation: 6,
                    title: Row(
                      children: [
                        StatefulBuilder(
                          builder: (BuildContext context, setState) {
                            return Semantics(
                              label: 'فتح القائمة الجانبية',
                              button: true,
                              child: IconButton(
                                icon: Icon(Icons.format_align_right, size: 8.w, color: Colors.white, semanticLabel: 'فتح القائمة الجانبية'),
                                tooltip: 'القائمة',
                                onPressed: () {
                                  _scaffoldkey.currentState!.openDrawer();
                                },
                              ),
                            );
                          },
                        ),
                        SizedBox(width: 3.w),
                        Text(
                          _currentIndex == 0 ? 'الألعاب' : (_currentIndex == 1 ? 'الخدمات' : (_currentIndex == 2 ? 'المفضلات' : 'الملف الشخصي')),
                          style: TextStyle(color: Colors.white, fontSize: 5.w, fontFamily: 'JannaR'),
                        ),
                        const Spacer(),
                        Semantics(
                          label: 'سلة المشتريات',
                          button: true,
                          child: IconButton(
                            icon: Icon(Icons.shopping_cart, size: 6.w, color: Colors.white, semanticLabel: 'سلة المشتريات'),
                            tooltip: 'سلة المشتريات',
                            onPressed: () {
                              Navigator.of(context).push(MaterialPageRoute(builder: (_) => CartListScreen(isNeedAppBar: true)));
                            },
                          ),
                        ),
                        /*    Semantics(
                          label: 'سلة المشتريات',
                          button: true,
                          child: IconButton(
                            icon: Icon(Icons.remove, size: 6.w, color: Colors.white, semanticLabel: 'سلة المشتريات'),
                            tooltip: 'سلة المشتريات',
                            onPressed: () {
                              // tutorialCoachMarkTargetsDone.clear();
                              tutorialCoachMarkTargetsDone.remove(Constarcts.keyBottomCoins);
                              setState(() {});

                              // Navigator.of(context).push(MaterialPageRoute(builder: (_) => CartListScreen(isNeedAppBar: true)));
                            },
                          ),
                        ),

                        Semantics(
                          label: 'سلة المشتريات',
                          button: true,
                          child: IconButton(
                            icon: Icon(Icons.remove_circle, size: 6.w, color: Colors.red, semanticLabel: 'سلة المشتريات'),
                            tooltip: 'سلة المشتريات',
                            onPressed: () {
                              tutorialCoachMarkTargetsDone.clear();
                              //  tutorialCoachMarkTargetsDone.remove(Constarcts.keyBottomCoins);
                              setState(() {});

                              // Navigator.of(context).push(MaterialPageRoute(builder: (_) => CartListScreen(isNeedAppBar: true)));
                            },
                          ),
                        ),
                     */
                      ],
                    ),
                  ),
                ),
              ),
              body: MediaQuery(
                data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(1.0)),
                child: PageView(
                  physics: const NeverScrollableScrollPhysics(),
                  controller: controller,
                  onPageChanged: (index) {
                    setState(() {
                      _currentIndex = index;
                    });
                  },
                  children: children,
                ),
              ),
              drawer: MediaQuery(
                data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(1.0)),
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
                                gradient: LinearGradient(colors: [AppColors.primary, Colors.deepPurple.shade700], begin: Alignment.topLeft, end: Alignment.bottomRight),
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
                                      SizedBox(height: 2.h),
                                      Padding(
                                        padding: const EdgeInsets.symmetric(horizontal: 8.0),
                                        child: Row(
                                          children: [
                                            Text(
                                              UserData.data?['name'] ?? 'اسم المستخدم',
                                              style: TextStyle(color: Colors.white, fontSize: 6.2.w, fontFamily: 'JannaR', fontWeight: FontWeight.bold),
                                            ),
                                            Text(
                                              UserData.data?['role'] == 'admin' ? ' ادمن' : ' عميل',
                                              style: TextStyle(color: Colors.white, fontSize: 6.2.w, fontFamily: 'JannaR', fontWeight: FontWeight.bold),
                                            ),
                                          ],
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
                            Builder(
                              builder: (context) {
                                if (UserData.data!['needTutorial']) {
                                  createTutorial().then((_) => showTutorial());
                                }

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
                              iconColor: AppColors.primary,
                              label: 'سياسة الخصوصيه',
                              tooltip: 'سياسة الخصوصيه',
                              onTap: () {
                                Navigator.of(context).pop();
                                launchUrl(Uri.parse('https://ahmedsphinx.github.io/privacy-policy/privacy-policy.html'), mode: LaunchMode.externalApplication);
                              },
                            ),
                            Divider(color: colorScheme.outline.withOpacity(0.3), height: 2),
                            drawerTile(
                              icon: Icons.logout_outlined,
                              iconColor: Colors.red,
                              label: 'تسجيل الخروج',
                              tooltip: 'تسجيل الخروج',
                              onTap: () async {
                                final confirm = await showDialog<bool>(
                                  context: context,
                                  builder: (context) => AlertDialog(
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
                      drawerTile(icon: Icons.info_outline, iconColor: Colors.grey, label: 'نسخه رقم ${UserData.data!['appVersion'] ?? '0.0.0'}', tooltip: 'نسخه التطبيق', onTap: () {}),
                    ],
                  ),
                ),
              ),
              bottomNavigationBar: MediaQuery(
                data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(1.0)),
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(colors: [AppColors.primary, Colors.deepPurple.shade700], begin: Alignment.topLeft, end: Alignment.bottomRight),
                    boxShadow: [BoxShadow(color: Colors.deepPurple.withOpacity(0.18), blurRadius: 16, offset: const Offset(0, -4))],
                    borderRadius: BorderRadius.only(topLeft: Radius.circular(7.w), topRight: Radius.circular(7.w)),
                  ),
                  child: Stack(
                    children: [
                      SizedBox(
                        height: 50,
                        child: Row(
                          children: [
                            Expanded(
                              child: Center(child: SizedBox(key: Constarcts.keyBottomNavigationGAMES, height: 150, width: 40)),
                            ),
                            Expanded(
                              child: Center(child: SizedBox(key: Constarcts.keyBottomNavigationSERVICES, height: 50, width: 40)),
                            ),
                            Expanded(
                              child: Center(child: SizedBox(key: Constarcts.keyBottomNavigationFAVORITES, height: 50, width: 40)),
                            ),
                            Expanded(
                              child: Center(child: SizedBox(key: Constarcts.keyBottomNavigationPROFILE, height: 50, width: 40)),
                            ),
                          ],
                        ),
                      ),
                      CurvedNavigationBar(
                        onTap: _onTabTapped,
                        key: _bottomNavigationKey,
                        index: _currentIndex,
                        color: Colors.transparent,
                        backgroundColor: Colors.transparent,
                        buttonBackgroundColor: isDark ? colorScheme.background : Colors.white,
                        height: 10.h,
                        items: [
                          CurvedNavigationBarItem(
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              curve: Curves.easeInOut,
                              child: Icon(Icons.videogame_asset, size: _currentIndex == 0 ? 8.w : 6.5.w, color: _currentIndex == 0 ? AppColors.primary : Colors.grey.withOpacity(0.7), semanticLabel: 'الألعاب'),
                            ),
                            label: 'الألعاب',
                            labelStyle: TextStyle(fontFamily: 'JannaR', color: _currentIndex == 0 ? Colors.white : Colors.white.withOpacity(0.7), fontWeight: FontWeight.bold, fontSize: 3.4.w),
                          ),
                          CurvedNavigationBarItem(
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              curve: Curves.easeInOut,
                              child: Icon(Icons.miscellaneous_services, size: _currentIndex == 1 ? 8.w : 6.5.w, color: _currentIndex == 1 ? AppColors.primary : Colors.grey.withOpacity(0.7), semanticLabel: 'الخدمات'),
                            ),
                            label: 'الخدمات',
                            labelStyle: TextStyle(fontFamily: 'JannaR', color: _currentIndex == 1 ? Colors.white : Colors.white.withOpacity(0.7), fontWeight: FontWeight.bold, fontSize: 3.4.w),
                          ),
                          CurvedNavigationBarItem(
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              curve: Curves.easeInOut,
                              child: Icon(Icons.favorite, size: _currentIndex == 2 ? 8.w : 6.5.w, color: _currentIndex == 2 ? AppColors.red : Colors.grey.withOpacity(0.7), semanticLabel: 'المفضلة'),
                            ),
                            label: 'المفضلة',
                            labelStyle: TextStyle(fontFamily: 'JannaR', color: _currentIndex == 2 ? Colors.white : Colors.white.withOpacity(0.7), fontWeight: FontWeight.bold, fontSize: 3.4.w),
                          ),
                          CurvedNavigationBarItem(
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              curve: Curves.easeInOut,
                              child: CircleAvatar(
                                radius: 4.w,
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
                            label: 'الملف الشخصي',
                            labelStyle: TextStyle(fontFamily: 'JannaR', color: _currentIndex == 3 ? Colors.white : Colors.white.withOpacity(0.7), fontWeight: FontWeight.bold, fontSize: 3.4.w),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  // --- Reusable Drawer ListTile Widget ---
  drawerTile({required IconData icon, required Color iconColor, required String label, required VoidCallback onTap, String? tooltip, Key? key}) {
    return Semantics(
      label: label,
      button: true,
      child: Tooltip(
        message: tooltip ?? label,
        child: ListTile(
          leading: Icon(icon, color: iconColor, size: 6.w),
          title: Text(
            label,
            key: key,
            style: TextStyle(fontFamily: 'JannaR', fontSize: 3.8.w, color: Theme.of(context).colorScheme.onBackground),
          ),
          onTap: onTap,
        ),
      ),
    );
  }

  final Set tutorialCoachMarkTargetsDone = <Key>{};
  TutorialCoachMark? tutorialCoachMark;

  Future<void> createTutorial() async {
    // _scaffoldkey.currentState!.closeDrawer();
    final targets = _createTargets();
    Constarcts.myLoggingF('targets: ${targets.length}');
    if (targets.isNotEmpty) {
      tutorialCoachMark = TutorialCoachMark(
        targets: targets,
        colorShadow: Colors.blue,
        textSkip: "تخطي",
        paddingFocus: 10,
        opacityShadow: 0.5,
        imageFilter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
        onFinish: () {
          /*   tutorialCoachMarkTargetsDone.add(Constarcts.keyBottomNavigationGAMES);
          tutorialCoachMarkTargetsDone.add(Constarcts.keyBottomCoins);
          tutorialCoachMarkTargetsDone.add(Constarcts.keyBottominviteCode);
          tutorialCoachMarkTargetsDone.add(Constarcts.keyBottomdailyGifts); */
          if (tutorialCoachMarkTargetsDone.length == 4) {
            UserData.updateUser(UserData.data!['phone'], {'needTutorial': false});
            UserData.fetchUser(UserData.data!['phone']).then((value) {
              Constarcts.myLoggingF("UserData updated: ${UserData.data}");
            });
          }
          Constarcts.myLoggingF("onFinish $tutorialCoachMarkTargetsDone");
        },
        onClickTarget: (target) {
          Constarcts.myLoggingF(target.identify + '99999999');
          tutorialCoachMarkTargetsDone.add(Constarcts.keyBottomNavigationGAMES);
          tutorialCoachMarkTargetsDone.add(Constarcts.keyBottomCoins);
          tutorialCoachMarkTargetsDone.add(Constarcts.keyBottominviteCode);
          Constarcts.myLoggingF("onClickTarget $tutorialCoachMarkTargetsDone");
        },
        onClickTargetWithTapPosition: (target, tapDetails) {
          //   Constarcts.myLoggingF("target: $target");
          //Constarcts.myLoggingF("clicked at position local: ${tapDetails.localPosition} - global: ${tapDetails.globalPosition}");
        },
        onClickOverlay: (target) {
          Constarcts.myLoggingINS(target);
          Constarcts.myLoggingF(target.identify);
          if (target.identify == "keyBottomNavigationGAMES") {
            tutorialCoachMarkTargetsDone.add(Constarcts.keyBottomNavigationGAMES);
          } else if (target.identify == "keyBottomCoins") {
            tutorialCoachMarkTargetsDone.add(Constarcts.keyBottomCoins);
          } else if (target.identify == "keyBottominviteCode") {
            tutorialCoachMarkTargetsDone.add(Constarcts.keyBottominviteCode);
          } else if (target.identify == "keyBottomdailyGifts") {
            tutorialCoachMarkTargetsDone.add(Constarcts.keyBottomdailyGifts);
          } else {
            Constarcts.myLoggingF("Clicked on another target: ${target.identify}");
          }
        },
        onSkip: () {
          tutorialCoachMarkTargetsDone.add(Constarcts.keyBottomNavigationGAMES);
          tutorialCoachMarkTargetsDone.add(Constarcts.keyBottomCoins);
          tutorialCoachMarkTargetsDone.add(Constarcts.keyBottominviteCode);
          tutorialCoachMarkTargetsDone.add(Constarcts.keyBottomdailyGifts);

          Constarcts.myLoggingF("skip $tutorialCoachMarkTargetsDone");
          return true;
        },
      );
    }
  }

  List<TargetFocus> _createTargets() {
    List<TargetFocus> targets = [];
    if (!tutorialCoachMarkTargetsDone.contains(Constarcts.keyBottomNavigationGAMES)) {
      targets.add(
        TargetFocus(
          identify: "keyBottomNavigationGAMES",
          keyTarget: Constarcts.keyBottomNavigationGAMES,
          alignSkip: Alignment.bottomLeft,
          enableOverlayTab: true,
          contents: [
            TargetContent(
              align: ContentAlign.top,
              builder: (context, controller) {
                return const Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      "صفحة الألعاب الرئيسية",
                      style: TextStyle(color: Colors.white, fontSize: 30, fontFamily: 'JannaR'),
                      textAlign: TextAlign.start,
                    ),
                    SizedBox(height: 10),
                    Text(
                      'هنا يمكنك استكشاف جميع الألعاب المتاحة، تصفحها، والبحث عن الألعاب التي تفضلها.',
                      style: TextStyle(color: Colors.white, fontSize: 18, fontFamily: 'JannaR'),
                      textAlign: TextAlign.start,
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      );
    }
    if (!tutorialCoachMarkTargetsDone.contains(Constarcts.keyBottomCoins)) {
      targets.add(
        TargetFocus(
          identify: "keyBottomCoins",
          keyTarget: Constarcts.keyBottomCoins,
          alignSkip: Alignment.bottomLeft,
          enableOverlayTab: true,
          contents: [
            TargetContent(
              align: ContentAlign.bottom,
              builder: (context, controller) {
                return const Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'عملاتي',
                      style: TextStyle(color: Colors.white, fontSize: 30, fontFamily: 'JannaR'),
                      textAlign: TextAlign.start,
                    ),
                    SizedBox(height: 10),
                    Text(
                      'هنا يمكنك استكشاف جميع العملات المتاحة، تصفحها، والبحث عن العملات التي تفضلها.',
                      style: TextStyle(color: Colors.white, fontSize: 18, fontFamily: 'JannaR'),
                      textAlign: TextAlign.start,
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      );
    }
    if (!tutorialCoachMarkTargetsDone.contains(Constarcts.keyBottominviteCode)) {
      targets.add(
        TargetFocus(
          identify: "keyBottominviteCode",
          keyTarget: Constarcts.keyBottominviteCode,
          alignSkip: Alignment.bottomCenter,
          enableOverlayTab: true,
          contents: [
            TargetContent(
              align: ContentAlign.bottom,
              builder: (context, controller) {
                return Container(
                  margin: const EdgeInsets.only(bottom: 24),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(color: Colors.black.withOpacity(0.8), borderRadius: BorderRadius.circular(16)),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: const [
                      Icon(Icons.code, color: Colors.orange, size: 40),
                      SizedBox(height: 12),
                      Text(
                        "كود الدعوة الخاص بك",
                        style: TextStyle(color: Colors.orange, fontSize: 28, fontFamily: 'JannaR', fontWeight: FontWeight.bold),
                        textAlign: TextAlign.center,
                      ),
                      SizedBox(height: 10),
                      Text(
                        'انسخ كود الدعوة وشاركه مع أصدقائك لتحصل على مكافآت إضافية عند استخدامهم للكود.',
                        style: TextStyle(color: Colors.white, fontSize: 16, fontFamily: 'JannaR'),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      );
    }
    if (!tutorialCoachMarkTargetsDone.contains(Constarcts.keyBottomdailyGifts)) {
      targets.add(
        TargetFocus(
          identify: "keyBottomdailyGifts",
          keyTarget: Constarcts.keyBottomdailyGifts,
          alignSkip: Alignment.bottomLeft,
          enableOverlayTab: true,
          contents: [
            TargetContent(
              align: ContentAlign.top,
              builder: (context, controller) {
                return Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.deepPurple.shade700.withOpacity(0.95),
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.25), blurRadius: 16, offset: const Offset(0, 8))],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: const [
                          Icon(Icons.card_giftcard, color: Colors.orange, size: 38),
                          SizedBox(width: 12),
                          Text(
                            "المكافأة اليومية",
                            style: TextStyle(color: Colors.orange, fontSize: 28, fontFamily: 'JannaR', fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      const Text(
                        'احصل على مكافأتك اليومية من هنا! اضغط على هذا الخيار كل يوم لجمع الجوائز والهدايا الخاصة بك.',
                        style: TextStyle(color: Colors.white, fontSize: 18, fontFamily: 'JannaR'),
                        textAlign: TextAlign.start,
                      ),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                        decoration: BoxDecoration(color: Colors.orange.withOpacity(0.8), borderRadius: BorderRadius.circular(12)),
                        child: const Text(
                          'لا تنسَ العودة يومياً!',
                          style: TextStyle(color: Colors.white, fontSize: 16, fontFamily: 'JannaR', fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      );
    }
    return targets;
  }

  showTutorial() {
    if (tutorialCoachMark != null && _createTargets().isNotEmpty) {
      tutorialCoachMark!.show(context: context);
    }
  }
}
