
import 'package:curved_labeled_navigation_bar/curved_navigation_bar.dart';
import 'package:curved_labeled_navigation_bar/curved_navigation_bar_item.dart';
import 'package:flutter/services.dart';
import 'package:gateofgames/global/app_colors.dart';
import 'package:gateofgames/global/constarcts.dart';
import 'package:gateofgames/global/user_data.dart';
import 'package:gateofgames/screens/user_screens/cart_list_screen.dart';
import 'package:gateofgames/screens/games_screens/games_list_screen.dart';
import 'package:gateofgames/screens/user_screens/confirem_special_Order.dart';
import 'package:gateofgames/screens/user_screens/favorites_list_screen.dart';
import 'package:gateofgames/screens/services_Screens/services_list_screen.dart';
import 'package:flutter/material.dart';
import 'package:gateofgames/widgets/custom_drawer.dart';
import 'package:gateofgames/widgets/interstitial_ad_widget.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:cached_network_image/cached_network_image.dart';

import 'package:gateofgames/screens/user_screens/user_profile_preview_screen.dart';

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
    fetchData();
    controller = PageController(initialPage: _currentIndex);
    if (!mounted) return;

    Future.delayed(const Duration(seconds: 5)).then((value) {
      if (UserData.data?['hasSpecialOrder'] ?? false) {
        if (UserData.data?['specialOrderStatus'] != 'paid') {
          if (mounted) {
            Navigator.of(context).pushAndRemoveUntil(MaterialPageRoute(builder: (_) => ConfirmSpecialOrderScreen(orderId: UserData.data?['specialOrderId'])), (route) => false);
          } else {
            Constarcts.myLoggingF('MainScreen: User has a special order but is not mounted');
            return;
          }
        }
      }
      if (UserData.data!['needTutorial']) {
        Constarcts.createTutorial().then((_) => Constarcts.showTutorial(context));
      } else {
        InterstitialAdWidget.interstitialAd.showAd();
      }
    });
  }

  var children = [GamesListScreen(), ServicesListScreen(), FavoritesListScreen(isNeedAppBar: false), UserProfileReviewScreen()];

  fetchData() async {
    await AdsData.fetchAds();
    await GamesData.fetchGamesListData();
  }

  void _onTabTapped(int index) {
    HapticFeedback.lightImpact();
    setState(() {
      _currentIndex = index;
    });
    controller?.animateToPage(index, duration: Duration(milliseconds: 300), curve: Curves.easeInOut);
    if (UserData.data!['needTutorial'] ?? false) {
      Constarcts.createTutorial().then((_) => Constarcts.showTutorial(context));
    }
  }

  final GlobalKey<ScaffoldState> _scaffoldkey = GlobalKey();

  @override
  void dispose() {
    controller!.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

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
                preferredSize: Size.fromHeight(9.sh),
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
              drawer: CustomDrawer(),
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
                        height: 10.sh,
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
}
