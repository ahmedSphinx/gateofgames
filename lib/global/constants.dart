import 'dart:developer';
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:gateofgames/global/app_colors.dart';
import 'package:tutorial_coach_mark/tutorial_coach_mark.dart';

import 'app_data.dart';

class Constarcts {
  // This class contains constants used throughout the application.
  static const String paymobApiKey =
      'ZXlKaGJHY2lPaUpJVXpVeE1pSXNJblI1Y0NJNklrcFhWQ0o5LmV5SmpiR0Z6Y3lJNklrMWxjbU5vWVc1MElpd2ljSEp2Wm1sc1pWOXdheUk2TWpFME1qWTJMQ0p1WVcxbElqb2lNVGMxTXpFd016RTFNeTR3TVRFeE5EUWlmUS5Pa0xSdUJiX1VLN1dHYlg3MkVTeUFXUDFnUVplbTdzSFlfZGZxRW9fa0RJQTQ5aUpGV2dXM1RzME5SSjIwek1WOXJLNVVIZHAtX0JaS2N6TU1UN0s1UQ==';
  static const String paymobIntegrationId = '2269200';
  static const String paymobWalletIntegrationId = '5199123';
  static const String paymobIframeId = '405919';
  static const String appName = 'Gate of Game';
  static const String appPackageName = 'com.company.gateofgame';
  static GlobalKey keyBottomNavigationGAMES = GlobalKey();
  static GlobalKey keyBottomCoins = GlobalKey();
  static GlobalKey keyBottominviteCode = GlobalKey();
  static GlobalKey keyBottomdailyGifts = GlobalKey();
  static GlobalKey keyBottomNavigationSERVICES = GlobalKey();
  static GlobalKey keyBottomNavigationFAVORITES = GlobalKey();
  static GlobalKey keyBottomNavigationPROFILE = GlobalKey();
  static void myLoggingF(message) {
    if (kDebugMode) {
      log('DEBUG LOG: $message'); // Or use debugPrint for better handling of large outputs
    }
  }

  static void myLoggingINS(message) {
    if (kDebugMode) {
      inspect(message); // Or use debugPrint for better handling of large outputs
    }
  }

  static final Set tutorialCoachMarkTargetsDone = <Key>{};
  static TutorialCoachMark? tutorialCoachMark;

  static Future<void> createTutorial() async {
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

  static List<TargetFocus> _createTargets() {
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
                    color: AppColors.secColor.withOpacity(0.95),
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

  static showTutorial(context) {
    if (tutorialCoachMark != null && _createTargets().isNotEmpty) {
      tutorialCoachMark!.show(context: context);
    }
  }
}
