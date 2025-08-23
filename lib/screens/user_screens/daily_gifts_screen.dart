import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:gateofgames/global/app_data.dart';
import 'package:gateofgames/widgets/ad_banner.dart';
import 'package:gateofgames/widgets/interstitial_ad_widget.dart';

import '../../global/constarcts.dart';

class DailyGiftsScreen extends StatefulWidget {
  const DailyGiftsScreen({super.key});

  @override
  State<DailyGiftsScreen> createState() => _DailyGiftsScreenState();
}

class _DailyGiftsScreenState extends State<DailyGiftsScreen> {
  int coins = 0;
  int consecutiveDays = 1;
  DateTime? lastLoginDate;
  Map<String, bool> claimedDays = {};
  bool canClaimToday = false;
  bool claimedToday = false;
  Duration? timeLeft;
  Timer? countdownTimer;

  final userId = FirebaseAuth.instance.currentUser!.phoneNumber;

  final List<Map<String, dynamic>> rewards = [
    {"img": "assets/images/money_bag.png", "text": "+5", "amount": 5},
    {"img": "assets/images/money_bag.png", "text": "+10", "amount": 10},
    {"img": "assets/images/money_bag.png", "text": "+15", "amount": 15},
    {"img": "assets/images/money_bag.png", "text": "+20", "amount": 20},
    {"img": "assets/images/money_bag.png", "text": "+25", "amount": 25},
    {"img": "assets/images/money_bag.png", "text": "+30", "amount": 30},
    {"img": "assets/images/money_bag_plus.png", "text": "جائزة كبرى!", "amount": 70},
  ];

  @override
  void initState() {
    super.initState();
    checkStatus();
    _loadAndShowInterstitialAd();
  }

  Future<void> _loadAndShowInterstitialAd() async {
    try {
      bool isLoaded = await InterstitialAdWidget.interstitialAd.loadAd(
        onAdClosed: () {
          Constarcts.myLoggingF('onAdClosed');
        },
        onAdFailed: () {
          Constarcts.myLoggingF('onAdFailed');
        },
      );

      if (isLoaded) {
        Constarcts.myLoggingF('Interstitial ad loaded successfully');
        InterstitialAdWidget.interstitialAd.showAd();
      } else {
        Constarcts.myLoggingF('Interstitial ad failed to load');
      }
    } catch (e) {
      Constarcts.myLoggingF('Error loading ad: $e');
    }
  }

  void startCountdown() {
    countdownTimer?.cancel();
    if (lastLoginDate == null) return;
    final nextClaim = lastLoginDate!.add(const Duration(hours: 24));
    countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      final now = DateTime.now();
      final left = nextClaim.difference(now);
      if (left.isNegative) {
        timer.cancel();
        if (mounted) {
          setState(() {
            timeLeft = Duration.zero;
            canClaimToday = true;
            claimedToday = false;
          });
        } else {
          timeLeft = Duration.zero;
          canClaimToday = true;
          claimedToday = false;
        }
      } else {
        if (mounted) {
          setState(() {
            timeLeft = left;
          });
        } else {
          timeLeft = left;
        }
      }
    });
  }

  Future<void> checkStatus() async {
    final doc = await FirebaseFirestore.instance.collection('users').doc(userId).get();
    final data = doc.data();
    if (data == null) return;

    coins = data['coins'] ?? 0;
    consecutiveDays = data['consecutiveDays'] ?? 1;
    claimedDays = Map<String, bool>.from(data['claimedDays'] ?? {});
    final lastLogin = data['lastLoginDate'];
    if (lastLogin != null) {
      lastLoginDate = (lastLogin as Timestamp).toDate();
      final now = DateTime.now();
      final diff = now.difference(lastLoginDate!);
      if (diff.inHours >= 24 && diff.inHours < 48) {
        // User collected yesterday, can continue streak
        consecutiveDays = (consecutiveDays < 7) ? consecutiveDays + 1 : 1;
        claimedToday = false;
        canClaimToday = true;
        timeLeft = null;
        countdownTimer?.cancel();
      } else if (diff.inHours >= 48) {
        // User missed a day, reset streak
        consecutiveDays = 1;
        claimedDays.clear();
        claimedToday = false;
        canClaimToday = true;
        timeLeft = null;
        countdownTimer?.cancel();
      } else {
        // Already claimed today
        claimedToday = true;
        canClaimToday = false;
        timeLeft = lastLoginDate!.add(const Duration(hours: 24)).difference(now);
        startCountdown();
      }
    } else {
      canClaimToday = true;
      claimedToday = false;
      timeLeft = null;
      countdownTimer?.cancel();
    }
    setState(() {});
  }

  Future<void> claimGift() async {
    if (!canClaimToday) return;
    final now = DateTime.now();
    final reward = consecutiveDays == 0 ? rewards[consecutiveDays] : rewards[consecutiveDays - 1];
    coins += reward['amount'] as int;
    claimedDays['day$consecutiveDays'] = true;
    claimedToday = true;
    canClaimToday = false;
    lastLoginDate = now;
    timeLeft = const Duration(hours: 24);
    startCountdown();
    await UserData.updateUser(userId!, {'coins': coins, 'lastLoginDate': Timestamp.fromDate(now), 'consecutiveDays': consecutiveDays, 'claimedDays': claimedDays});
    UserData.fetchUser(userId!);
    setState(() {});
  }

  @override
  void dispose() {
    countdownTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return MediaQuery(
      data: MediaQuery.of(context).copyWith(textScaleFactor: 1.0),
      child: Scaffold(
        appBar: AppBar(
          title: const Text(
            "المكافآت اليومية",
            style: TextStyle(fontFamily: 'JannaR', color: Colors.white),
          ),
          centerTitle: true,
          backgroundColor: Colors.orange.shade700,
          elevation: 0,
        ),
        body: SafeArea(
          child: Stack(
            children: [
              FutureBuilder(
                future: checkStatus(),
                builder: (context, asyncSnapshot) {
                  if (claimedDays.keys.length == 7) {
                    FirebaseFirestore.instance.collection('users').doc(userId).update({'consecutiveDays': 0, 'claimedDays': {}, 'lastLoginDate': Timestamp.fromDate(DateTime.now())});
                  }

                  return Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(colors: [Colors.orange.shade50, Colors.orange.shade100, Colors.white], begin: Alignment.topCenter, end: Alignment.bottomCenter),
                    ),
                    child: Center(
                      child: SingleChildScrollView(
                        child: Padding(
                          padding: const EdgeInsets.all(5),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              // 1. العنوان الرئيسي
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.emoji_events, color: Colors.orange.shade700, size: 38),
                                  const SizedBox(width: 12),
                                  Text(
                                    "المكافآت اليومية",
                                    style: theme.textTheme.headlineMedium?.copyWith(color: Colors.orange.shade900, fontFamily: 'JannaR', fontWeight: FontWeight.w900, fontSize: 30),
                                  ),
                                ],
                              ),
                              // 2. الوصف تحت العنوان
                              const SizedBox(height: 16),
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 8.0),
                                child: Text(
                                  "سجّل دخولك يوميًا لتحصل على مكافآت متتالية وجائزة كبرى في اليوم السابع!",
                                  style: theme.textTheme.bodyMedium?.copyWith(color: Colors.orange.shade700, fontFamily: 'JannaR', fontWeight: FontWeight.w500, fontSize: 15),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                              // 3. شريط التقدم مع دوائر الأيام
                              SizedBox(
                                height: 60,
                                child: Stack(
                                  alignment: Alignment.center,
                                  children: [
                                    Padding(
                                      padding: const EdgeInsets.symmetric(horizontal: 24.0),
                                      child: LinearProgressIndicator(
                                        value: consecutiveDays / 7,
                                        minHeight: 12,
                                        backgroundColor: Colors.orange.shade100,
                                        color: Colors.orange.shade700,
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                    ),
                                    Positioned.fill(
                                      child: Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: List.generate(7, (i) {
                                          final isCurrent = consecutiveDays - 1 == i;
                                          return Column(
                                            mainAxisAlignment: MainAxisAlignment.center,
                                            children: [
                                              CircleAvatar(
                                                radius: isCurrent ? 18 : 14,
                                                backgroundColor: isCurrent ? Colors.orange.shade700 : Colors.orange.shade200,
                                                child: Text(
                                                  "${i + 1}",
                                                  style: TextStyle(color: isCurrent ? Colors.white : Colors.orange.shade900, fontWeight: FontWeight.bold, fontSize: isCurrent ? 18 : 14, fontFamily: 'JannaR'),
                                                ),
                                              ),
                                              if (i == 6)
                                                Padding(
                                                  padding: const EdgeInsets.only(top: 2.0),
                                                  child: Text(
                                                    "الجائزة الكبرى",
                                                    style: TextStyle(color: Colors.orange.shade700, fontWeight: FontWeight.bold, fontSize: 12, fontFamily: 'JannaR'),
                                                  ),
                                                ),
                                            ],
                                          );
                                        }),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 10),
                              // الكروت مع تدرج لوني وأيقونة تقويم
                              Container(
                                margin: const EdgeInsets.all(4.0),
                                child: SizedBox(
                                  height: 190,
                                  child: ListView.separated(
                                    scrollDirection: Axis.horizontal,
                                    itemCount: rewards.length,
                                    separatorBuilder: (_, __) => const SizedBox(width: 18),
                                    itemBuilder: (context, i) {
                                      final isClaimed = claimedDays['day${i + 1}'] ?? false;
                                      final isToday = consecutiveDays == i + 1;
                                      final dayColor = Colors.orange.shade100.withOpacity(0.7 + i * 0.04);
                                      final borderColor = i == 6 ? Colors.red.shade400 : Colors.orange.shade400;
                                      return TweenAnimationBuilder<double>(
                                        tween: Tween<double>(begin: 0.8, end: 1.0),
                                        duration: Duration(milliseconds: 400 + i * 80),
                                        curve: Curves.easeOutBack,
                                        builder: (context, scale, child) {
                                          return AnimatedOpacity(
                                            opacity: isToday ? 1.0 : 0.7,
                                            duration: const Duration(milliseconds: 350),
                                            child: Tooltip(
                                              message: isClaimed
                                                  ? "تم استلام مكافأة اليوم"
                                                  : isToday
                                                  ? "مكافأة اليوم!"
                                                  : "انتظر حتى تصل لهذا اليوم",
                                              child: AnimatedContainer(
                                                duration: const Duration(milliseconds: 350),
                                                curve: Curves.easeInOut,
                                                width: isToday ? 150 : 120,
                                                decoration: BoxDecoration(
                                                  gradient: i == 6 ? LinearGradient(colors: [Colors.red.shade100, Colors.orange.shade400]) : null,
                                                  color: dayColor,
                                                  borderRadius: BorderRadius.circular(18),
                                                  border: Border.all(color: borderColor, width: isToday ? 2.5 : 1.5),
                                                  boxShadow: isToday ? [BoxShadow(color: Colors.orange.withOpacity(0.10), blurRadius: 8, offset: const Offset(0, 2))] : [],
                                                ),
                                                child: Column(
                                                  mainAxisAlignment: MainAxisAlignment.center,
                                                  children: [
                                                    Hero(
                                                      tag: 'reward${i + 1}',
                                                      child: Image.asset(rewards[i]['img'], width: isToday ? 70 : 54, height: isToday ? 60 : 45, fit: BoxFit.contain),
                                                    ),
                                                    const SizedBox(height: 10),
                                                    Text(
                                                      'اليوم ${i + 1}',
                                                      textAlign: TextAlign.center,
                                                      style: TextStyle(fontFamily: 'JannaR', fontWeight: FontWeight.bold, color: isToday ? Colors.orange.shade900 : Colors.black, fontSize: isToday ? 19 : 16),
                                                    ),
                                                    Text(
                                                      rewards[i]['text'],
                                                      textAlign: TextAlign.center,
                                                      style: TextStyle(fontFamily: 'JannaR', color: Colors.black, fontSize: isToday ? 24 : 19, fontWeight: FontWeight.bold),
                                                    ),
                                                    if (i == 6)
                                                      Padding(
                                                        padding: const EdgeInsets.only(top: 2.0),
                                                        child: Text(
                                                          "اليوم السابع",
                                                          style: TextStyle(color: Colors.red.shade400, fontWeight: FontWeight.bold, fontSize: 15, fontFamily: 'JannaR'),
                                                        ),
                                                      ),
                                                    AnimatedSwitcher(
                                                      duration: const Duration(milliseconds: 400),
                                                      transitionBuilder: (child, anim) => ScaleTransition(scale: anim, child: child),
                                                      child: isClaimed
                                                          ? const Icon(Icons.check_circle, color: Colors.green, size: 26, key: ValueKey('claimed'))
                                                          : isToday && canClaimToday
                                                          ? const Icon(Icons.card_giftcard, color: Colors.orange, size: 26, key: ValueKey('today'))
                                                          : const SizedBox.shrink(key: ValueKey('empty')),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ),
                                          );
                                        },
                                      );
                                    },
                                  ),
                                ),
                              ),
                              // 4. الرصيد الحالي
                              const SizedBox(height: 18),
                              Divider(color: Colors.orange.shade200, thickness: 1, height: 32),
                              Container(
                                decoration: BoxDecoration(color: Colors.orange.shade50.withOpacity(0.7), borderRadius: BorderRadius.circular(12)),
                                padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 18),
                                child: Column(
                                  children: [
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Icon(Icons.account_balance_wallet, color: Colors.orange.shade700, size: 26),
                                        const SizedBox(width: 8),
                                        Text(
                                          "رصيدك الحالي:",
                                          style: theme.textTheme.titleMedium?.copyWith(color: Colors.orange.shade900, fontFamily: 'JannaR', fontWeight: FontWeight.bold, fontSize: 22),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 8),
                                    AnimatedSwitcher(
                                      duration: const Duration(milliseconds: 400),
                                      transitionBuilder: (child, anim) => ScaleTransition(scale: anim, child: child),
                                      child: Text(
                                        "$coins عملة",
                                        key: ValueKey(coins),
                                        style: theme.textTheme.headlineMedium?.copyWith(color: const Color.fromARGB(255, 18, 195, 30), fontWeight: FontWeight.bold, fontFamily: 'JannaR', fontSize: 28),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              // 5. زر المكافأة
                              const SizedBox(height: 32),
                              if (canClaimToday && !claimedToday)
                                SizedBox(
                                  width: MediaQuery.of(context).size.width * 0.9,
                                  child: AnimatedScale(
                                    scale: 1.08,
                                    duration: const Duration(milliseconds: 400),
                                    child: ElevatedButton.icon(
                                      onPressed: () async {
                                        await claimGift();
                                        showDialog(
                                          context: context,
                                          builder: (ctx) => MediaQuery(
                                            data: MediaQuery.of(context).copyWith(textScaleFactor: .9),
                                            child: AlertDialog(
                                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                                              title: Row(
                                                children: [
                                                  Icon(Icons.check_circle, color: Colors.green, size: 32),
                                                  const SizedBox(width: 12),
                                                  const Text(
                                                    'تم استلام المكافأة!',
                                                    style: TextStyle(fontFamily: 'JannaR', fontWeight: FontWeight.bold),
                                                  ),
                                                ],
                                              ),
                                              content: Text('رصيدك الجديد: $coins عملة', style: const TextStyle(fontFamily: 'JannaR')),
                                              actions: [
                                                TextButton(
                                                  onPressed: () => Navigator.of(ctx).pop(),
                                                  child: const Text('حسناً', style: TextStyle(fontFamily: 'JannaR')),
                                                ),
                                              ],
                                            ),
                                          ),
                                        );
                                      },
                                      icon: const Icon(Icons.redeem, size: 28),
                                      label: Padding(
                                        padding: const EdgeInsets.symmetric(horizontal: 8.0),
                                        child: Text("احصل على مكافأة اليوم", style: TextStyle(fontFamily: 'JannaR', fontSize: 20)),
                                      ),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.orange.shade700,
                                        foregroundColor: Colors.white,
                                        padding: const EdgeInsets.symmetric(vertical: 18),
                                        textStyle: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, fontFamily: 'JannaR'),
                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                                        elevation: 6,
                                        shadowColor: Colors.orange.shade200,
                                      ),
                                    ),
                                  ),
                                )
                              // مؤشر وقت التجديد
                              else if (claimedToday && timeLeft != null)
                                Padding(
                                  padding: const EdgeInsets.only(top: 16.0),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(Icons.timer_outlined, color: Colors.orange.shade700, size: 24),
                                      const SizedBox(width: 8),
                                      Text(
                                        "المكافأة تتجدد بعد: ${timeLeft!.inHours.toString().padLeft(2, '0')}:${(timeLeft!.inMinutes % 60).toString().padLeft(2, '0')}:${(timeLeft!.inSeconds % 60).toString().padLeft(2, '0')}",
                                        style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: Colors.orange, fontFamily: 'JannaR'),
                                      ),
                                    ],
                                  ),
                                ), // نهاية Row لمؤشر الوقت
                              // نهاية Padding لمؤشر الوقت
                            ], // نهاية children للـ Column الرئيسي
                          ), // نهاية Column الرئيسي
                        ), // نهاية Padding
                      ), // نهاية SingleChildScrollView
                    ), // نهاية Center
                  );
                },
              ),
              Positioned(left: 0, right: 0, bottom: 0, child: BannerAdWidget()),
            ],
          ),
        ), // نهاية Container
      ), // نهاية Container
    ); // نهاية Scaffold
  }
} // نهاية الكلاس
