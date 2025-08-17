import 'package:firebase_auth/firebase_auth.dart';
import 'package:gateofgames/screens/admin_screens/backups/back.dart';
import 'package:gateofgames/global/app_colors.dart';
import 'package:gateofgames/global/user_data.dart';
import 'package:gateofgames/main.dart';
import 'package:gateofgames/screens/admin_screens/admin_special_requests_screen.dart';
import 'package:gateofgames/screens/admin_screens/manager_dashboard.dart';
import 'package:gateofgames/screens/admin_screens/urls_manager.dart';
import 'package:gateofgames/screens/admin_screens/users_ads/manage_users_ads_page.dart';
import 'package:gateofgames/screens/user_screens/main_screen.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:gateofgames/screens/admin_screens/review_orders_page.dart';
import 'package:flutter/material.dart';
import 'package:gateofgames/screens/admin_screens/manage_games_screen.dart';
import 'package:gateofgames/screens/admin_screens/manage_products_screen.dart';
import 'package:gateofgames/screens/admin_screens/manage_users_screen.dart';
import 'package:gateofgames/screens/admin_screens/manage_services_page.dart';
import 'package:gateofgames/screens/user_screens/my_ads/user_ads_preview.dart';
import 'package:gateofgames/widgets/ad_banner.dart';
import 'package:gateofgames/widgets/theme_screen.dart';
import 'package:gateofgames/widgets/user_ads_banner_widget.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:gateofgames/screens/admin_screens/manage_reports_page.dart';
import 'package:gateofgames/screens/admin_screens/user_online_log_page.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  int gamesCount = 0;
  int productsCount = 0;
  int ordersCount = 0;
  int usersCount = 0;
  bool isLoading = true;
  bool isShowfetchAccountingSummary = false;

  @override
  void initState() {
    super.initState();
    fetchStats();
  }

  Future<void> fetchStats() async {
    setState(() => isLoading = true);
    //final games = await FirebaseFirestore.instance.collection('games').get();
    // final products = await FirebaseFirestore.instance.collection('products').get();
    // final orders = await FirebaseFirestore.instance.collection('orders').get();
    //final users = await FirebaseFirestore.instance.collection('users').get();
    setState(() {
      // ordersCount = orders.docs.length;
      // gamesCount = games.docs.length;
      // productsCount = products.docs.length;
      // usersCount = users.docs.length;
      isLoading = false;
    });
  }

  // Helper for beautiful dashboard buttons
  Widget _dashboardButton(String label, IconData icon, Color color, VoidCallback onTap) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(3.5.w),
        onTap: onTap,
        child: Ink(
          decoration: BoxDecoration(
            gradient: LinearGradient(colors: [color, color.withOpacity(0.7)]),
            borderRadius: BorderRadius.circular(3.5.w),
            boxShadow: [BoxShadow(color: color.withOpacity(0.15), blurRadius: 1.5.h, offset: Offset(0, 0.7.h))],
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 2.5.w, vertical: 2.2.h),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, color: Colors.white, size: 3.h),
                SizedBox(width: 1.5.w),
                Expanded(
                  child: Center(
                    child: Text(
                      label,
                      maxLines: 3,
                      style: TextStyle(fontFamily: 'JannaR', fontSize: 2.5.h, fontWeight: FontWeight.bold, color: Colors.white),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<Map<String, dynamic>> fetchAccountingSummary() async {
    double totalCapital = 0;
    double totalSales = 0;
    double totalCost = 0;

    // Fetch capital from settings
    final settingsSnap = await FirebaseFirestore.instance.collection('settings').doc('accounting').get();
    if (settingsSnap.exists) {
      final settings = settingsSnap.data() ?? {};
      totalCapital = (settings['capital'] ?? 0).toDouble();
    }

    // Fetch all completed orders
    final ordersSnapshot = await FirebaseFirestore.instance.collection('orders').where('status', isEqualTo: 'complete').get();
    for (var doc in ordersSnapshot.docs) {
      final data = doc.data();
      final totalAmount = (data['totalAmount'] ?? 0).toDouble();
      final costPrice = (data['costPrice'] ?? 0).toDouble();
      totalSales += totalAmount;
      totalCost += costPrice;
    }

    return {'رأس المال': totalCapital, 'إجمالي المبيعات': totalSales, 'إجمالي المصروفات': totalCost, 'إجمالي الطلبات': ordersSnapshot.docs.length, 'إجمالي الأرباح': totalSales - totalCost};
  }

  // Utility: Add 15 test orders to Firestore for testing
  Future<void> addTestOrders() async {
    final ordersRef = FirebaseFirestore.instance.collection('orders');
    final now = DateTime.now();
    for (int i = 0; i < 15; i++) {
      await ordersRef.add({
        'confirmedAt': now.add(Duration(minutes: i)),
        'costPrice': 50 + i * 5,
        'createdAt': now.subtract(Duration(minutes: i * 2)),
        'gameId': 'game_${i % 5}',
        'isService': i % 2 == 0,
        'paymentMethod': i % 3 == 0 ? 'vodafone' : (i % 3 == 1 ? 'orange' : 'etisalat'),
        'products': [
          {
            'accountInfoList': [
              {'email': 'user$i@example.com', 'isID': true, 'password': 'pass$i', 'playerId': 'player${1000 + i}'},
            ],
            'productId': 'prod_${i % 7}',
            'qty': 1 + (i % 3),
          },
        ],
        'status': 'complete',
        'totalAmount': 45 + i * 10,
        'transferImage': 'https://via.placeholder.com/150?text=Order+$i',
        'userPhone': '+201080073386',
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.background,
      appBar: AppBar(
        surfaceTintColor: AppColors.primary,
        backgroundColor: AppColors.primary,
        title: Text(
          'لوحة التحكم',
          style: TextStyle(fontFamily: 'JannaR', fontSize: 20.sp, color: Colors.white),
        ),
        actions: [
          IconButton(
            key: const Key('ThemeToggleScreens'),
            onPressed: () {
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
            icon: const Icon(Icons.dark_mode, size: 30, color: Colors.white),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              padding: EdgeInsets.symmetric(vertical: 2.h, horizontal: 4.w),
            ),
          ),
          IconButton(
            key: const Key('logoutButtonAdmin'),
            onPressed: () async {
              // Handle logout logic
              final confirm = await showDialog<bool>(
                context: context,
                builder: (context) => MediaQuery(
                  data: MediaQuery.of(context).copyWith(textScaleFactor: .9),
                  child: AlertDialog(
                    title: Text(
                      'هل تريد تسجيل الخروج؟',
                      style: TextStyle(fontFamily: 'JannaR', fontWeight: FontWeight.bold),
                    ),
                    content: Text('هل أنت متأكد أنك تريد تسجيل الخروج؟', style: TextStyle(fontFamily: 'JannaR')),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.of(context).pop(false),
                        child: Text('إلغاء', style: TextStyle(fontFamily: 'JannaR')),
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
            icon: Icon(Icons.logout, size: 30, color: Colors.red[400]!),
          ),
        ],
      ),
      body: MediaQuery(
        data: MediaQuery.of(context).copyWith(textScaleFactor: 1.0),
        child: isLoading
            ? const Center(child: CircularProgressIndicator())
            : ResponsiveSizer(
                builder: (context, orientation, screenType) {
                  var futureBuilder = FutureBuilder<Map<String, dynamic>>(
                    future: fetchAccountingSummary(),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      if (snapshot.hasError) {
                        return Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                'تعذر تحميل ملخص الحسابات',
                                style: TextStyle(fontFamily: 'JannaR', color: Colors.red),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                snapshot.error.toString(),
                                style: const TextStyle(fontSize: 12, color: Colors.grey),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        );
                      }
                      if (!snapshot.hasData) {
                        return Center(
                          child: Text(
                            'لا توجد بيانات حسابات متاحة',
                            style: TextStyle(fontFamily: 'JannaR', color: Colors.orange),
                          ),
                        );
                      }
                      final data = snapshot.data!;
                      return Column(
                        children: [
                          Card(
                            color: Colors.yellow[50],
                            margin: const EdgeInsets.symmetric(vertical: 8),
                            child: Padding(
                              padding: const EdgeInsets.all(16.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'ملخص الحسابات',
                                    style: TextStyle(fontFamily: 'JannaR', fontWeight: FontWeight.bold, fontSize: 20, color: Colors.orange[900]),
                                  ),
                                  const SizedBox(height: 10),
                                  Text(
                                    'إجمالي الطلبات: ${data['إجمالي الطلبات'] ?? '-'} عدد',
                                    style: TextStyle(fontFamily: 'JannaR', fontSize: 16, color: Colors.orange[800]),
                                  ),
                                  Text(
                                    'رأس المال: ${data['رأس المال']?.toStringAsFixed(2) ?? '-'} ج',
                                    style: TextStyle(fontFamily: 'JannaR', fontSize: 16, color: Colors.orange[800]),
                                  ),
                                  Text(
                                    'إجمالي المبيعات: ${data['إجمالي المبيعات']?.toStringAsFixed(2) ?? '-'} ج',
                                    style: TextStyle(fontFamily: 'JannaR', fontSize: 16, color: Colors.orange[800]),
                                  ),
                                  Text(
                                    'إجمالي المصروفات: ${data['إجمالي المصروفات']?.toStringAsFixed(2) ?? '-'} ج',
                                    style: TextStyle(fontFamily: 'JannaR', fontSize: 16, color: Colors.orange[800]),
                                  ),
                                  Text(
                                    'إجمالي الأرباح: ${data['إجمالي الأرباح']?.toStringAsFixed(2) ?? '-'} ج',
                                    style: TextStyle(fontFamily: 'JannaR', fontWeight: FontWeight.bold, fontSize: 18, color: Colors.green[800]),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Text('Raw: $data', style: const TextStyle(fontSize: 12, color: Colors.grey)),
                          ),
                        ],
                      );
                    },
                  );
                  return DefaultTextStyle(
                    style: Theme.of(context).textTheme.bodyMedium ?? TextStyle(fontFamily: 'JannaR', fontSize: 16.sp),
                    child: SingleChildScrollView(
                      padding: EdgeInsets.all(2.w),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          ////////////////////////////////////////////////////////////////////////////
                          /// Ads Banner
                          UnifiedAdsBannerWidget(width: 95.w, height: 180, styleName: 'services'),

                          ////////////////////////////////////////////////////////////////////////////
                          TextButton(
                            onPressed: () => setState(() {
                              isShowfetchAccountingSummary = (!isShowfetchAccountingSummary);
                              // addTestOrders();
                            }),
                            child: Text(
                              'عرض ملخص الحسابات',
                              textAlign: TextAlign.center,
                              style: TextStyle(fontFamily: 'JannaR', color: Colors.green),
                            ),
                          ),
                          if (false)
                            TextButton(
                              onPressed: () => setState(() {
                                addTestOrders();
                              }),
                              child: Text(
                                'عرض',
                                textAlign: TextAlign.center,
                                style: TextStyle(fontFamily: 'JannaR', color: Colors.green),
                              ),
                            ),
                          if (isShowfetchAccountingSummary) futureBuilder,
                          SizedBox(height: 3.h),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Center(
                                child: Material(
                                  color: Colors.transparent,
                                  child: InkWell(
                                    borderRadius: BorderRadius.circular(4.w),
                                    onTap: () {
                                      Navigator.push(context, MaterialPageRoute(builder: (context) => MainScreen()));
                                      //  Navigator.push(context, MaterialPageRoute(builder: (context) => OrderConfirmationScreen(paymentIds: ['2ztEBWtbYwSFB9gYVaYU'], isHasService: false, isSpecialRequests: false)));

                                      /*   FirebaseFirestore.instance
                                          .collection('games')
                                          // .where('gameId', isEqualTo: 'qgfvxRctW8vJfwuy98vY')
                                          .get()
                                          .then((snapshot) {
                                            if (snapshot.docs.isNotEmpty) {
                                              for (var v = 0; v < snapshot.docs.length; v++) {
                                                var product = snapshot.docs[v];
                                                product.reference
                                                    .update({'order': v})
                                                    .then((_) {
                                                      log('$v Product ${product.id} updated successfully, gameID: ${product.data()['gameId']}');
                                                    })
                                                    .catchError((error) {
                                                      log('Error updating product ${product.id}: $error, gameID: ${product.data()['gameId']}');
                                                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('خطأ في تحديث المنتج')));
                                                    });
                                              }
                                            }
                                          })
                                          .catchError((error) {
                                            log('Error fetching products: $error');
                                            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('خطأ في تحميل المنتجات')));
                                          }); */
                                    },
                                    child: Ink(
                                      decoration: BoxDecoration(
                                        gradient: LinearGradient(colors: [AppColors.primary, Colors.deepPurple]),
                                        borderRadius: BorderRadius.circular(4.w),
                                        boxShadow: [BoxShadow(color: AppColors.primary.withOpacity(0.12), blurRadius: 2.h, offset: Offset(0, 1.h))],
                                      ),
                                      child: Padding(
                                        padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.2.h),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(Icons.home, color: Colors.white, size: 3.5.h),
                                            //  SizedBox(width: 2.w),
                                            Text(
                                              'الصفحة الرئيسية',
                                              style: TextStyle(fontFamily: 'JannaR', fontSize: 2.2.h, fontWeight: FontWeight.bold, color: Colors.white, letterSpacing: 1.2),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              Center(
                                child: Material(
                                  color: Colors.transparent,
                                  child: InkWell(
                                    borderRadius: BorderRadius.circular(4.w),
                                    onTap: () {
                                      Navigator.push(context, MaterialPageRoute(builder: (context) => ManagerDashboard()));
                                      //  Navigator.push(context, MaterialPageRoute(builder: (context) => OrderConfirmationScreen(paymentIds: ['2ztEBWtbYwSFB9gYVaYU'], isHasService: false, isSpecialRequests: false)));

                                      /* FirebaseFirestore.instance
                                          .collection('products')
                                          // .where('gameId', isEqualTo: 'qgfvxRctW8vJfwuy98vY')
                                          .get()
                                          .then((snapshot) {
                                            if (snapshot.docs.isNotEmpty) {
                                              for (var v = 0; v < snapshot.docs.length; v++) {
                                                var product = snapshot.docs[v];
                                                product.reference
                                                    .update({
                                                      'inputs': ['ID', 'EMAIL'],
                                                    })
                                                    .then((_) {
                                                      log('$v Product ${product.id} updated successfully, gameID: ${product.data()['gameId']}');
                                                    })
                                                    .catchError((error) {
                                                      log('Error updating product ${product.id}: $error, gameID: ${product.data()['gameId']}');
                                                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('خطأ في تحديث المنتج')));
                                                    });
                                              }
                                            }
                                          })
                                          .catchError((error) {
                                            log('Error fetching products: $error');
                                            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('خطأ في تحميل المنتجات')));
                                          }); */
                                    },
                                    child: Ink(
                                      decoration: BoxDecoration(
                                        gradient: LinearGradient(colors: [AppColors.primary, Colors.deepPurple]),
                                        borderRadius: BorderRadius.circular(4.w),
                                        boxShadow: [BoxShadow(color: AppColors.primary.withOpacity(0.12), blurRadius: 2.h, offset: Offset(0, 1.h))],
                                      ),
                                      child: Padding(
                                        padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.2.h),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(Icons.admin_panel_settings, color: Colors.white, size: 3.5.h),
                                            // SizedBox(width: 2.w),
                                            Text(
                                              'الصفحة المدير',
                                              style: TextStyle(fontFamily: 'JannaR', fontSize: 2.2.h, fontWeight: FontWeight.bold, color: Colors.white, letterSpacing: 1.2),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 3.h),
                          GridView.count(
                            shrinkWrap: true,
                            crossAxisCount: 2,
                            crossAxisSpacing: 3.w,
                            mainAxisSpacing: 3.w,
                            childAspectRatio: 2.2,
                            physics: const NeverScrollableScrollPhysics(),
                            children: [
                              _dashboardButton('مراجعة الطلبات', Icons.shopify_outlined, AppColors.primary, () => Navigator.push(context, MaterialPageRoute(builder: (context) => const ReviewOrdersPage()))),
                              _dashboardButton('الطلبات الخاصه', Icons.shopping_bag_outlined, Colors.lime, () => Navigator.push(context, MaterialPageRoute(builder: (context) => const AdminSpecialRequestsScreen()))),
                              _dashboardButton('إدارة الألعاب', Icons.abc, AppColors.lightGreen, () => Navigator.push(context, MaterialPageRoute(builder: (context) => const ManageGamesPage()))),
                              _dashboardButton('إدارة المنتجات', Icons.abc, AppColors.offWhite1, () => Navigator.push(context, MaterialPageRoute(builder: (context) => const ManageProductsPage()))),
                              _dashboardButton('إدارة الخدمات', Icons.miscellaneous_services, Colors.yellow[800]!, () => Navigator.push(context, MaterialPageRoute(builder: (context) => const ManageServicesPage()))),
                              _dashboardButton('إدارة المستخدمين', Icons.people, AppColors.orangeBold, () => Navigator.push(context, MaterialPageRoute(builder: (context) => const ManageUsersPage()))),
                              _dashboardButton('البلاغات', Icons.report, AppColors.red, () => Navigator.push(context, MaterialPageRoute(builder: (context) => const ManageReportsPage()))),
                              _dashboardButton('سجلات تواجد ', Icons.timeline, AppColors.boldBlack, () => Navigator.push(context, MaterialPageRoute(builder: (context) => const UserOnlineLogPage()))),
                              _dashboardButton('إدارة الروابط', Icons.link, AppColors.primary, () => Navigator.push(context, MaterialPageRoute(builder: (context) => const UrlsManager()))),
                              if (UserData.data!['phone'] == '+201030020158' || UserData.data!['phone'] == '+201234567891')
                                _dashboardButton('النسخ الاحتياطية', Icons.backup, AppColors.lightGreen, () => Navigator.push(context, MaterialPageRoute(builder: (context) => const MyBackups()))),
                              if (UserData.data!['phone'] == '+201030020158' || UserData.data!['phone'] == '+201234567891')
                                _dashboardButton('إدارة الإعلانات', Icons.ads_click_outlined, AppColors.orangeBold, () => Navigator.push(context, MaterialPageRoute(builder: (context) => const AdminAdsPage()))),
                              _dashboardButton('الإعلانتي', Icons.ads_click_outlined, AppColors.secColor, () => Navigator.push(context, MaterialPageRoute(builder: (context) => UserAdsPreview()))),
                            ],
                          ),
                          SizedBox(height: 3.h),
                          // BannerAdWidget usage
                          BannerAdWidget(key: Key(DateTime.now().toString())),

                          //SizedBox(height: 3.h),
                          //SizedBox(height: 6.h),
                        ],
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }
}
