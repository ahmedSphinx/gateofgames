import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:gateofgames/global/app_data.dart';
import 'package:gateofgames/global/constants.dart';
import 'package:in_app_review/in_app_review.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../global/app_colors.dart';

class AppReviewsPage extends StatefulWidget {
  static final InAppReview inAppReview = InAppReview.instance;
  static const String appPackageName = 'com.company.gateofgames';

  const AppReviewsPage({super.key});

  @override
  State<AppReviewsPage> createState() => _AppReviewsPageState();
}

class _AppReviewsPageState extends State<AppReviewsPage> {
  int _storeToShow = 2;

  Future<void> requestReview(BuildContext context) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('يجب تسجيل الدخول أولاً')));
      return;
    }

    // Check if user already rated the app
    if (UserData.data?['isRatedApp'] == true) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('لقد قمت بتقييم التطبيق بالفعل!')));
      return;
    }

    try {
      bool reviewed = false;
      if (await AppReviewsPage.inAppReview.isAvailable()) {
        await AppReviewsPage.inAppReview.requestReview();
        reviewed = true;
      } else {
        await AppReviewsPage.inAppReview.openStoreListing(appStoreId: AppReviewsPage.appPackageName);
        reviewed = true;
      }

      if (reviewed) {
        // Update user doc
        UserData.updateUser(user.phoneNumber!, {'isRatedApp': true, 'coins': FieldValue.increment(50)}).then((_) {
          UserData.data?['isRatedApp'] = true;
          UserData.data?['coins'] = (UserData.data?['coins'] ?? 0) + 50;
          UserData.fetchUser(user.phoneNumber!);
          setState(() {});
        });
        // Show congratulation dialog
        showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('تهانينا!'),
            content: const Text('لقد ربحت 50 عملة كمكافأة لتقييمك التطبيق.'),
            actions: [TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('حسناً'))],
          ),
        );
      }
    } catch (ee) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Column(children: [Text('تعذر فتح نافذة التقييم'), Text('$ee')])));
    }
  }

  Future<void> openPlayStore(BuildContext context) async {
    final url = "https://play.google.com/store/apps/details?id=${AppReviewsPage.appPackageName}";
    try {
      if (await canLaunchUrl(Uri.parse(url))) {
        await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تعذر فتح متجر التطبيقات')));
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('حدث خطأ أثناء محاولة فتح المتجر')));
    }
  }

  Future<void> addFakePositiveReviews(int count) async {
    final firestore = FirebaseFirestore.instance;
    final now = DateTime.now();
    for (int i = 0; i < count; i++) {
      await firestore.collection('reviews').add({
        'productId': 'test_product_${i % 3}',
        'rating': 4 + (i % 2), // 4 or 5 stars
        'feedback': i.isEven ? 'تطبيق رائع جداً!' : 'خدمة ممتازة وسريعة',
        'isfromStore': i.isEven,
        'createdAt': now.subtract(Duration(minutes: i * 7)),
        'productName': 'منتج ${i % 3}',
        'published': true,
        'order': DateTime.now().microsecond,
        'userPhone':
            '+20${i++}'
            '00002${1000 + i}',
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    const int initialStoreCount = 2;
    return Scaffold(
      backgroundColor: colorScheme.background,
      body: SingleChildScrollView(
        child: Column(
          children: [
            if (UserData.data?['isRatedApp'] != true)
              GestureDetector(
                onTap: () => requestReview(context),
                child: Container(
                  width: double.infinity,
                  margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: [BoxShadow(color: Colors.orange.withOpacity(0.18), blurRadius: 16, offset: const Offset(0, 6))],
                    gradient: LinearGradient(colors: [Colors.orange.shade700, Colors.orange.shade400], begin: Alignment.topLeft, end: Alignment.bottomRight),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.star_rate_rounded, color: Colors.white, size: 32),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'قيّم التطبيق واربح!',
                              style: TextStyle(
                                fontFamily: 'JannaR',
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                                shadows: [Shadow(color: Colors.black.withOpacity(0.12), blurRadius: 2, offset: const Offset(1, 1))],
                              ),
                            ),
                          ),
                          Material(
                            color: Colors.transparent,
                            child: InkWell(
                              borderRadius: BorderRadius.circular(30),
                              onTap: () => requestReview(context),
                              child: Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: Icon(Icons.open_in_new_rounded, color: Colors.white, size: 28),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'شاركنا رأيك وساعدنا في تطوير التطبيق، وستحصل على عملات خصم كمكافأة!',
                        style: TextStyle(fontFamily: 'JannaR', fontSize: 16, color: Colors.white.withOpacity(0.95)),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.13),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: Colors.white.withOpacity(0.3)),
                            ),
                            child: Row(
                              children: [
                                Icon(Icons.stars_rounded, color: AppColors.coins, size: 22),
                                const SizedBox(width: 6),
                                Icon(Icons.arrow_forward_rounded, color: Colors.white, size: 20),
                                const SizedBox(width: 6),
                                Icon(Icons.monetization_on_outlined, color: AppColors.green, size: 22),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            StreamBuilder(
              stream: FirebaseFirestore.instance.collection('reviews').where('published', isEqualTo: true).orderBy('isfromStore', descending: true).orderBy('order', descending: true).snapshots(),
              builder: (context, AsyncSnapshot snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (!snapshot.hasData || snapshot.data.docs.isEmpty) {
                  return const Center(
                    child: Text('لا توجد تقييمات بعد', style: TextStyle(fontFamily: 'JannaR')),
                  );
                }
                final reviews = snapshot.data.docs;
                final storeReviews = reviews.where((r) => r['isfromStore'] == true).toList();
                final userReviews = reviews.where((r) => r['isfromStore'] != true).toList();
                Widget buildReviewCard(review, {bool isStore = false}) {
                  final userPhone = review['userPhone'] ?? '';
                  final feedback = review['feedback'] ?? '';
                  final isfromStore = review['isfromStore'] ?? false;
                  final rating = review['rating']?.toDouble() ?? 0.0;
                  final createdAt = review['createdAt']?.toDate();
                  final productName = review['productName'] ?? '';
                  String phoneDisplay = userPhone.length > 6 ? userPhone.replaceRange(3, userPhone.length - 2, '*' * (userPhone.length - 5)) : userPhone;
                  return Card(
                    color: isStore ? (colorScheme.brightness == Brightness.dark ? Colors.green[900] : Colors.green[50]) : null,
                    elevation: 2,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    child: Padding(
                      padding: const EdgeInsets.all(10.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Row(
                            children: [
                              if (isStore) ...[Image.asset('assets/images/googleplay.png', width: 24, height: 24), const SizedBox(width: 6)],
                              Icon(Icons.person, color: colorScheme.primary, size: 22),
                              const SizedBox(width: 8),
                              Text(
                                phoneDisplay,
                                textDirection: TextDirection.ltr,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontFamily: 'JannaR', fontSize: 15),
                              ),
                              const Spacer(),
                              Row(children: List.generate(5, (star) => Icon(star < rating ? Icons.star_rounded : Icons.star_border_rounded, color: Colors.amber, size: 22))),
                            ],
                          ),
                          const SizedBox(height: 6),
                          if (!isfromStore)
                            if (productName.isNotEmpty)
                              Row(
                                children: [
                                  Icon(Icons.shopping_bag, color: Colors.deepPurple, size: 18),
                                  const SizedBox(width: 5),
                                  Expanded(
                                    child: Text(
                                      productName,
                                      style: const TextStyle(fontFamily: 'JannaR', fontSize: 15, color: Colors.deepPurple),
                                    ),
                                  ),
                                ],
                              ),
                          if (feedback.isNotEmpty) ...[const SizedBox(height: 10), Text(feedback, style: const TextStyle(fontFamily: 'JannaR', fontSize: 16))],
                          if (createdAt != null) ...[
                            const SizedBox(height: 8),
                            Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                '${createdAt.day}/${createdAt.month}/${createdAt.year}',
                                style: TextStyle(fontSize: 13, color: Colors.grey[600], fontFamily: 'JannaR'),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  );
                }

                List<Widget> children = [];
                if (storeReviews.isNotEmpty) {
                  children.add(
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Row(
                        children: [
                          Image.asset('assets/images/googleplay.png', width: 28, height: 28),
                          const SizedBox(width: 8),
                          const Text(
                            'تقييمات المتجر',
                            style: TextStyle(fontFamily: 'JannaR', fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ),
                  );
                  int showCount = _storeToShow < storeReviews.length ? _storeToShow : storeReviews.length;
                  children.add(
                    ListView.separated(
                      itemCount: showCount,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      separatorBuilder: (context, i) => const Divider(height: 3, thickness: 0.5),
                      itemBuilder: (context, i) => buildReviewCard(storeReviews[i], isStore: true),
                    ),
                  );
                  if (showCount < storeReviews.length) {
                    children.add(
                      Center(
                        child: TextButton.icon(
                          onPressed: () {
                            setState(() {
                              _storeToShow += initialStoreCount;
                            });
                          },
                          icon: const Icon(Icons.expand_more),
                          label: const Text('عرض المزيد', style: TextStyle(fontFamily: 'JannaR', fontSize: 16)),
                        ),
                      ),
                    );
                  }
                  children.add(const SizedBox(height: 12));
                }
                if (userReviews.isNotEmpty) {
                  children.add(
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Row(
                        children: [
                          Icon(Icons.people, color: colorScheme.primary, size: 28),
                          const SizedBox(width: 8),
                          const Text(
                            'تقييمات المستخدمين',
                            style: TextStyle(fontFamily: 'JannaR', fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ),
                  );
                  children.add(
                    ListView.separated(
                      itemCount: userReviews.length,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      separatorBuilder: (context, i) => const Divider(height: 18, thickness: 0.5),
                      itemBuilder: (context, i) => buildReviewCard(userReviews[i]),
                    ),
                  );
                }
                return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children);
              },
            ),
          ],
        ),
      ),
    );
  }
}
