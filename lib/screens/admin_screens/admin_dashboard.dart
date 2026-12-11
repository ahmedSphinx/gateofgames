import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:gateofgames/screens/admin_screens/admin_app_reviews_dashboard.dart';
import 'package:gateofgames/screens/admin_screens/backups/back.dart';
import 'package:gateofgames/global/app_colors.dart';
import 'package:gateofgames/global/app_data.dart';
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
  int specialOrdersCount = 0;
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
      getDataCounts()
          .then((_) {
            setState(() {});
          })
          .catchError((error) {
            print('Error fetching users count: $error');
          });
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
                Icon(icon, color: Colors.white),
                SizedBox(width: 1.5.w),
                Expanded(
                  child: Center(
                    child: Text(
                      label,
                      maxLines: 3,
                      textAlign: TextAlign.center,
                      style: TextStyle(fontFamily: 'JannaR', /*  fontSize: 2.5.h, */ fontWeight: FontWeight.bold, color: Colors.white),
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

  getDataCounts() async {
    final users = await FirebaseFirestore.instance.collection('users').count().get();
    final games = await GamesData.gamesListData!.length;
    final products = await FirebaseFirestore.instance.collection('products').count().get();
    final orders = await FirebaseFirestore.instance.collection('orders').count().get();
    final specialOrders = await FirebaseFirestore.instance.collection('special_requests').count().get();

    gamesCount = games;
    productsCount = products.count!;
    ordersCount = orders.count!;
    specialOrdersCount = specialOrders.count!;
    usersCount = users.count!;
  }

  @override
  Widget build(BuildContext context) {
    return ResponsiveSizer(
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

        return Scaffold(
          backgroundColor: Theme.of(context).colorScheme.background,
          appBar: AppBar(
            surfaceTintColor: AppColors.primary,
            backgroundColor: AppColors.primary,
            title: Text(
              'لوحة التحكم',
              style: TextStyle(fontFamily: 'JannaR', fontSize: 20, color: Colors.white),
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
            child: DefaultTextStyle(
              style: Theme.of(context).textTheme.bodyMedium ?? TextStyle(fontFamily: 'JannaR', fontSize: 16.sp),
              child: RefreshIndicator(
                onRefresh: () => getDataCounts().then((_) {
                  setState(() {});
                }),
                child: SingleChildScrollView(
                  padding: EdgeInsets.all(2.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      isLoading
                          ? const Center(child: CircularProgressIndicator())
                          : Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'إجمالي المستخدمين: $usersCount',
                                  style: TextStyle(fontFamily: 'JannaR', fontSize: 2.5.h, fontWeight: FontWeight.bold, color: Colors.blueGrey),
                                ),
                                Text(
                                  'إجمالي الالعاب: $gamesCount',
                                  style: TextStyle(fontFamily: 'JannaR', fontSize: 2.5.h, fontWeight: FontWeight.bold, color: Colors.blueGrey),
                                ),
                                Text(
                                  'إجمالي المنتجات: $productsCount',
                                  style: TextStyle(fontFamily: 'JannaR', fontSize: 2.5.h, fontWeight: FontWeight.bold, color: Colors.blueGrey),
                                ),
                                Text(
                                  'إجمالي الطلبات: $ordersCount',
                                  style: TextStyle(fontFamily: 'JannaR', fontSize: 2.5.h, fontWeight: FontWeight.bold, color: Colors.blueGrey),
                                ),
                                Text(
                                  'إجمالي الطلبات الخاصة: $specialOrdersCount',
                                  style: TextStyle(fontFamily: 'JannaR', fontSize: 2.5.h, fontWeight: FontWeight.bold, color: Colors.blueGrey),
                                ),
                              ],
                            ),
                      ////////////////////////////////////////////////////////////////////////////
                      /// Ads Banner
                      if (false)
                        // ignore: dead_code
                        UnifiedAdsBannerWidget(width: 95.w, height: 180, styleName: 'services'),

                      ////////////////////////////////////////////////////////////////////////////
                      if (UserData.data!['phone'] == '+201030020158' || UserData.data!['phone'] == '+201234567891')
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
                        // ignore: dead_code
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
                      GridView.count(
                        shrinkWrap: true,
                        crossAxisCount: orientation == Orientation.landscape ? 3 : 2,
                        crossAxisSpacing: 3.w,
                        mainAxisSpacing: 3.w,
                        childAspectRatio: 2.2,
                        physics: const NeverScrollableScrollPhysics(),
                        children: [
                          SizedBox(
                            width: 45.w,
                            child: Material(
                              color: Colors.transparent,
                              child: InkWell(
                                borderRadius: BorderRadius.circular(4.w),
                                onTap: () {
                                  Navigator.push(context, MaterialPageRoute(builder: (context) => MainScreen()));
                                  //    Navigator.push(context, MaterialPageRoute(builder: (context) => MyAppds()));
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
                                                });AppColors.secColor */
                                },
                                child: Ink(
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(colors: [AppColors.primary, AppColors.secColor]),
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
                                        Expanded(
                                          child: Text(
                                            'الصفحة الرئيسية',
                                            maxLines: 2,
                                            textAlign: TextAlign.center,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(fontFamily: 'JannaR', fontSize: 2.2.h, fontWeight: FontWeight.bold, color: Colors.white, letterSpacing: 1.2),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          SizedBox(
                            width: 45.w,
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
                                        Expanded(
                                          child: Text(
                                            'الصفحة المدير',
                                            maxLines: 2,
                                            textAlign: TextAlign.center,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(fontFamily: 'JannaR', fontSize: 2.2.h, fontWeight: FontWeight.bold, color: Colors.white, letterSpacing: 1.2),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),

                          /*   SizedBox(height: 3.h),
                          SizedBox(height: 3.h), */
                          _dashboardButton('مراجعة الطلبات', Icons.shopify_outlined, AppColors.primary, () => Navigator.push(context, MaterialPageRoute(builder: (context) => const ReviewOrdersPage()))),
                          _dashboardButton('الطلبات الخاصه', Icons.shopping_bag_outlined, AppColors.secColor, () => Navigator.push(context, MaterialPageRoute(builder: (context) => const AdminSpecialRequestsScreen()))),
                          _dashboardButton('إدارة الألعاب', Icons.games_outlined, AppColors.lightGreen, () => Navigator.push(context, MaterialPageRoute(builder: (context) => const ManageGamesPage()))),
                          _dashboardButton('إدارة المنتجات', Icons.category_outlined, AppColors.offWhite1, () => Navigator.push(context, MaterialPageRoute(builder: (context) => const ManageProductsPage()))),
                          _dashboardButton('إدارة الخدمات', Icons.miscellaneous_services, Colors.yellow[800]!, () => Navigator.push(context, MaterialPageRoute(builder: (context) => const ManageServicesPage()))),
                          _dashboardButton('إدارة المستخدمين', Icons.people, AppColors.orangeBold, () => Navigator.push(context, MaterialPageRoute(builder: (context) => ManageUsersPage(usersc: usersCount)))),
                          _dashboardButton('البلاغات', Icons.report, AppColors.red, () => Navigator.push(context, MaterialPageRoute(builder: (context) => const ManageReportsPage()))),
                          _dashboardButton('سجلات تواجد ', Icons.timeline, AppColors.boldBlack, () => Navigator.push(context, MaterialPageRoute(builder: (context) => const UserOnlineLogPage()))),
                          _dashboardButton('إدارة الروابط', Icons.link, AppColors.primary, () => Navigator.push(context, MaterialPageRoute(builder: (context) => const UrlsManager()))),
                          if (UserData.data!['phone'] == '+201030020158' || UserData.data!['phone'] == '+201234567891')
                            _dashboardButton('النسخ الاحتياطية', Icons.backup, AppColors.lightGreen, () => Navigator.push(context, MaterialPageRoute(builder: (context) => const MyBackups()))),
                          if (UserData.data!['phone'] == '+201030020158' || UserData.data!['phone'] == '+201234567891')
                            _dashboardButton('إدارة الإعلانات', Icons.ads_click_outlined, AppColors.orangeBold, () => Navigator.push(context, MaterialPageRoute(builder: (context) => const AdminAdsPage()))),
                          _dashboardButton('الإعلانتي', Icons.ads_click_outlined, AppColors.secColor, () => Navigator.push(context, MaterialPageRoute(builder: (context) => UserAdsPreview()))),
                          _dashboardButton('إدارة تقييمات التطبيق', Icons.star, AppColors.star, () => Navigator.push(context, MaterialPageRoute(builder: (context) => AdminAppReviewsDashboard()))),
                        ],
                      ),
                      SizedBox(height: 3.h),

                      // BannerAdWidget usage
                      BannerAdWidget(key: Key(DateTime.now().toString())),
                      SizedBox(height: 30.h),

                      //SizedBox(height: 3.h),
                      //SizedBox(height: 6.h),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/*   shrinkWrap: true,
                        physics: NeverScrollableScrollPhysics(),
                      
                      SingleChildScrollView */
class MyAppds extends StatefulWidget {
  const MyAppds({super.key});

  @override
  State<MyAppds> createState() => _MyAppdsState();
}

class _MyAppdsState extends State<MyAppds> {
  var w = 100.0;
  var wDrop = 'w';
  var h = 100.0;
  var hDrop = 'h';
  double borderRadius = 20;
  double rotation = 0;
  double fontSize = 16;

  // Border
  double borderWidth = 2;
  Color borderColor = Colors.black;

  // Shadow
  Color shadowColor = Colors.black54;
  double shadowBlur = 10;
  double shadowSpread = 1;
  double shadowDx = 5;
  double shadowDy = 5;

  // Gradient
  bool useGradient = false;
  GradientType gradientType = GradientType.linear;
  Color gradientStart = Colors.blue;
  Color gradientEnd = Colors.purple;

  // Shape
  BoxShape shape = BoxShape.rectangle;

  // Map max values
  final Map<String, double> maxValues = {
    'Q': 100,
    'cm': 50,
    'dp': 500,
    'w': 100,
    'h': 100,
    'inches': 20,
    'mm': 1000,
    'pc': 300,
    'pt': 1000,
    'px': 2000,
    'sh': 100,
    'sp': 200,
    'spa': 200,
    'sw': 100,
    'vmax': 100,
    'vmin': 100,
  };

  List<Color> colors = [
    Colors.amber,
    Colors.black,
    Colors.blue,
    Colors.cyan,
    Colors.deepOrange,
    Colors.deepPurple,
    Colors.green,
    Colors.grey,
    Colors.indigo,
    Colors.lime,
    Colors.teal,
    Colors.pink,
    Colors.purple,
    Colors.red,
    Colors.yellow,
    Colors.white,
  ];

  Color color = Colors.amber;

  @override
  Widget build(BuildContext context) {
    return ResponsiveSizer(
      builder: (context, orientation, screenType) {
        return Scaffold(
          backgroundColor: Colors.grey[900],
          appBar: AppBar(title: const Text('Decoration Playground')),
          body: Stack(
            children: [
              // الصندوق المتحكم فيه
              Container(
                alignment: Alignment.bottomCenter,
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      const SizedBox(height: 10),

                      // Color / Gradient toggle
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Switch(value: useGradient, onChanged: (v) => setState(() => useGradient = v)),
                          Text(useGradient ? "Gradient" : "Solid Color", style: const TextStyle(color: Colors.white)),
                        ],
                      ),

                      if (!useGradient) buildColorPicker("Color", (c) => setState(() => color = c)),
                      if (useGradient) ...[
                        DropdownButton<GradientType>(
                          value: gradientType,
                          dropdownColor: Colors.grey[800],
                          items: GradientType.values
                              .map(
                                (e) => DropdownMenuItem(
                                  value: e,
                                  child: Text(e.toString().split('.').last, style: const TextStyle(color: Colors.white)),
                                ),
                              )
                              .toList(),
                          onChanged: (v) => setState(() => gradientType = v!),
                        ),
                        buildColorPicker("Start", (c) => setState(() => gradientStart = c)),
                        buildColorPicker("End", (c) => setState(() => gradientEnd = c)),
                      ],

                      // Width & Height
                      buildSliderWithDropdown(
                        label: "Width",
                        value: w,
                        unit: wDrop,
                        onChanged: (val) => setState(() => w = val),
                        onUnitChanged: (val) => setState(() {
                          wDrop = val;
                          if (w > (maxValues[wDrop] ?? 10)) {
                            w = maxValues[wDrop]!;
                          }
                        }),
                      ),
                      buildSliderWithDropdown(
                        label: "Height",
                        value: h,
                        unit: hDrop,
                        onChanged: (val) => setState(() => h = val),
                        onUnitChanged: (val) => setState(() {
                          hDrop = val;
                          if (h > (maxValues[hDrop] ?? 10)) {
                            h = maxValues[hDrop]!;
                          }
                        }),
                      ),

                      // Shape
                      DropdownButton<BoxShape>(
                        value: shape,
                        dropdownColor: Colors.grey[800],
                        items: [
                          DropdownMenuItem(
                            value: BoxShape.rectangle,
                            child: Text("Rectangle", style: TextStyle(color: Colors.white)),
                          ),
                          DropdownMenuItem(
                            value: BoxShape.circle,
                            child: Text("Circle", style: TextStyle(color: Colors.white)),
                          ),
                        ],
                        onChanged: (v) => setState(() => shape = v!),
                      ),

                      if (shape == BoxShape.rectangle) buildSimpleSlider(label: "BorderRadius", value: borderRadius, max: 200, onChanged: (val) => setState(() => borderRadius = val)),

                      // Border
                      buildSimpleSlider(label: "BorderWidth", value: borderWidth, max: 20, onChanged: (val) => setState(() => borderWidth = val)),
                      buildColorPicker("Border Color", (c) => setState(() => borderColor = c)),

                      // Shadow
                      buildSimpleSlider(label: "Shadow Blur", value: shadowBlur, max: 50, onChanged: (val) => setState(() => shadowBlur = val)),
                      buildSimpleSlider(label: "Shadow Spread", value: shadowSpread, max: 20, onChanged: (val) => setState(() => shadowSpread = val)),
                      buildSimpleSlider(label: "Shadow Dx", value: shadowDx, max: 50, onChanged: (val) => setState(() => shadowDx = val)),
                      buildSimpleSlider(label: "Shadow Dy", value: shadowDy, max: 50, onChanged: (val) => setState(() => shadowDy = val)),
                      buildColorPicker("Shadow Color", (c) => setState(() => shadowColor = c)),

                      // Rotation + Font Size
                      buildSimpleSlider(label: "Rotation", value: rotation, max: 6.28, onChanged: (val) => setState(() => rotation = val)),
                      buildSimpleSlider(label: "Font Size", value: fontSize, max: 50, onChanged: (val) => setState(() => fontSize = val)),
                    ],
                  ),
                ),
              ),

              // الكنترولز
              Center(
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 100),
                  curve: Curves.easeInOut,
                  decoration: BoxDecoration(
                    color: useGradient ? null : color,
                    gradient: useGradient ? (gradientType == GradientType.linear ? LinearGradient(colors: [gradientStart, gradientEnd]) : RadialGradient(colors: [gradientStart, gradientEnd])) : null,
                    shape: shape,
                    borderRadius: shape == BoxShape.circle ? null : BorderRadius.circular(borderRadius),
                    border: Border.all(color: borderColor, width: borderWidth),
                    boxShadow: [BoxShadow(color: shadowColor, blurRadius: shadowBlur, spreadRadius: shadowSpread, offset: Offset(shadowDx, shadowDy))],
                  ),
                  height: getValue(h, hDrop),
                  width: getValue(w, wDrop),
                  child: Transform.rotate(
                    angle: rotation,
                    child: Center(
                      child: Text(
                        'Hello World',
                        style: TextStyle(fontSize: fontSize, color: Colors.black, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget buildSliderWithDropdown({required String label, required double value, required String unit, required ValueChanged<double> onChanged, required ValueChanged<String> onUnitChanged}) {
    return Row(
      children: [
        Expanded(
          child: Slider(min: 0, max: maxValues[unit] ?? 10, value: value, onChanged: onChanged),
        ),
        Text("$label: ${value.floor()}", style: const TextStyle(color: Colors.white)),
        DropdownButton(
          dropdownColor: Colors.grey[800],
          value: unit,
          items: maxValues.keys
              .map(
                (e) => DropdownMenuItem(
                  value: e,
                  child: Text(e, style: const TextStyle(color: Colors.white)),
                ),
              )
              .toList(),
          onChanged: (val) => onUnitChanged(val!),
        ),
      ],
    );
  }

  Widget buildSimpleSlider({required String label, required double value, required double max, required ValueChanged<double> onChanged}) {
    return Row(
      children: [
        Expanded(
          child: Slider(min: 0, max: max, value: value, onChanged: onChanged),
        ),
        Text("$label: ${value.floor()}", style: const TextStyle(color: Colors.white)),
      ],
    );
  }

  Widget buildColorPicker(String label, Function(Color) onPick) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Colors.white)),
        SizedBox(
          height: 50,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: colors
                .map(
                  (e) => GestureDetector(
                    onTap: () => onPick(e),
                    child: Container(
                      margin: const EdgeInsets.all(4),
                      width: 30,
                      height: 30,
                      decoration: BoxDecoration(color: e, shape: BoxShape.circle),
                    ),
                  ),
                )
                .toList(),
          ),
        ),
      ],
    );
  }

  double getValue(double base, String unit) {
    switch (unit) {
      case 'Q':
        return base.Q;
      case 'cm':
        return base.cm;
      case 'dp':
        return base.dp;
      case 'w':
        return base.w;
      case 'h':
        return base.h;
      case 'inches':
        return base.inches;
      case 'mm':
        return base.mm;
      case 'pc':
        return base.pc;
      case 'pt':
        return base.pt;
      case 'px':
        return base.px;
      case 'sh':
        return base.sh;
      case 'sp':
        return base.sp;
      case 'spa':
        return base.spa;
      case 'sw':
        return base.sw;
      case 'vmax':
        return base.vmax;
      case 'vmin':
        return base.vmin;
      default:
        return base;
    }
  }
}

enum GradientType { linear, radial }
