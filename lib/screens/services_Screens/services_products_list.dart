import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:gateofgames/global/app_colors.dart';
import 'package:gateofgames/global/user_data.dart';
import 'package:gateofgames/screens/games_screens/product_details_screen.dart';
import 'package:flutter/material.dart';
import 'package:gateofgames/widgets/showdate.dart';
import 'package:gateofgames/widgets/user_ads_banner_widget.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

class ServiceProductsList extends StatefulWidget {
  final String serviceId;
  final String? serviceName;
  const ServiceProductsList({super.key, required this.serviceId, this.serviceName});

  @override
  State<ServiceProductsList> createState() => _ServiceProductsListState();
}

class _ServiceProductsListState extends State<ServiceProductsList> with SingleTickerProviderStateMixin {
  TabController? _tabController;
  int _categoriesLength = 0;
  bool isLoading = true;
  String? errorMsg;
  Map<String, dynamic>? serviceData;
  List categories = [];

  @override
  void initState() {
    super.initState();
    fetchServiceData();
  }

  Future<void> fetchServiceData() async {
    setState(() {
      isLoading = true;
      errorMsg = null;
    });
    try {
      final doc = await FirebaseFirestore.instance.collection('services').doc(widget.serviceId).get();
      if (!doc.exists || doc.data() == null) {
        setState(() {
          errorMsg = 'لا توجد بيانات متاحة لهذه الخدمة';
          isLoading = false;
        });
        return;
      }
      serviceData = doc.data() as Map<String, dynamic>;
      categories = (serviceData?['categories'] as List?) ?? [];
      if (_tabController == null || _categoriesLength != categories.length) {
        _tabController?.dispose();
        _tabController = TabController(length: categories.length, vsync: this);
        _categoriesLength = categories.length;
      }
    } catch (e) {
      setState(() {
        errorMsg = 'حدث خطأ في تحميل البيانات';
      });
    }
    setState(() {
      isLoading = false;
    });
  }

  @override
  void dispose() {
    _tabController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    if (isLoading) {
      return Scaffold(
        appBar: AppBar(
          centerTitle: true,
          elevation: 6,
          backgroundColor: Colors.transparent,
          flexibleSpace: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [colorScheme.primary, colorScheme.secondary], begin: Alignment.topLeft, end: Alignment.bottomRight),
              borderRadius: const BorderRadius.vertical(bottom: Radius.circular(22)),
            ),
          ),
          leading: Padding(
            padding: EdgeInsets.only(right: 2.w),
            child: IconButton(
              icon: Icon(Icons.arrow_back_ios, color: Colors.white, size: 22.sp),
              onPressed: () => Navigator.pop(context),
            ),
          ),
          title: Text(
            widget.serviceName ?? 'منتجات الخدمة',
            style: TextStyle(color: Colors.white, fontSize: 20.sp, fontFamily: 'JannaR', fontWeight: FontWeight.bold),
          ),
          shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(bottom: Radius.circular(22))),
        ),
        backgroundColor: colorScheme.background,
        body: Center(
          child: Text('...تحميل المنتجات', style: TextStyle(fontSize: 18.sp)),
        ),
      );
    }
    if (errorMsg != null) {
      return Scaffold(
        appBar: AppBar(
          centerTitle: true,
          elevation: 6,
          backgroundColor: Colors.transparent,
          flexibleSpace: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [colorScheme.primary, colorScheme.secondary], begin: Alignment.topLeft, end: Alignment.bottomRight),
              borderRadius: const BorderRadius.vertical(bottom: Radius.circular(22)),
            ),
          ),
          leading: Padding(
            padding: EdgeInsets.only(right: 2.w),
            child: IconButton(
              icon: Icon(Icons.arrow_back_ios, color: Colors.white, size: 22.sp),
              onPressed: () => Navigator.pop(context),
            ),
          ),
          title: Text(
            widget.serviceName ?? 'منتجات الخدمة',
            style: TextStyle(color: Colors.white, fontSize: 20.sp, fontFamily: 'JannaR', fontWeight: FontWeight.bold),
          ),
          shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(bottom: Radius.circular(22))),
        ),
        backgroundColor: colorScheme.background,
        body: Center(
          child: Text(
            errorMsg!,
            style: TextStyle(fontSize: 18.sp, color: AppColors.boldGrey),
          ),
        ),
      );
    }
    if (categories.isEmpty) {
      return Scaffold(
        backgroundColor: colorScheme.background,
        appBar: AppBar(
          centerTitle: true,
          elevation: 6,
          backgroundColor: Colors.transparent,
          flexibleSpace: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [colorScheme.primary, colorScheme.secondary], begin: Alignment.topLeft, end: Alignment.bottomRight),
              borderRadius: const BorderRadius.vertical(bottom: Radius.circular(22)),
            ),
          ),
          leading: Padding(
            padding: EdgeInsets.only(right: 2.w),
            child: IconButton(
              icon: Icon(Icons.arrow_back_ios, color: Colors.white, size: 22.sp),
              onPressed: () => Navigator.pop(context),
            ),
          ),
          title: Text(
            widget.serviceName ?? 'منتجات الخدمة',
            style: TextStyle(color: Colors.white, fontSize: 20.sp, fontFamily: 'JannaR', fontWeight: FontWeight.bold),
          ),
          shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(bottom: Radius.circular(22))),
        ),
        body: Center(
          child: Text(
            'لا توجد فئات متاحة لهذه الخدمة',
            style: TextStyle(fontSize: 18.sp, color: AppColors.boldGrey),
          ),
        ),
      );
    }
    return Scaffold(
      backgroundColor: colorScheme.background,
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(15.h),
        child: MediaQuery(
          data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(1.0)),
          child: AppBar(
            centerTitle: true,
            elevation: 6,
            backgroundColor: Colors.transparent,
            flexibleSpace: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: [colorScheme.primary, colorScheme.secondary], begin: Alignment.topLeft, end: Alignment.bottomRight),
                borderRadius: const BorderRadius.vertical(bottom: Radius.circular(22)),
              ),
            ),
            leading: Padding(
              padding: EdgeInsets.only(right: 2.w),
              child: IconButton(
                icon: Icon(Icons.arrow_back_ios, color: Colors.white, size: 22.sp),
                onPressed: () => Navigator.pop(context),
              ),
            ),
            title: Text(
              widget.serviceName ?? 'منتجات الخدمة',
              style: TextStyle(color: Colors.white, fontSize: 20.sp, fontFamily: 'JannaR', fontWeight: FontWeight.bold),
            ),
            shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(bottom: Radius.circular(22))),
            bottom: TabBar(
              dividerColor: Colors.transparent,

              isScrollable: false,
              controller: _tabController,
              tabs: [
                ...categories.map(
                  (category) => Tab(
                    key: Key('Tabcategory_$category'),
                    child: Text(
                      category.toString(),
                      style: TextStyle(color: Colors.white, fontSize: 16.sp, fontFamily: 'JannaR', fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
              //   indicator: BoxDecoration(borderRadius: BorderRadius.circular(12), color: colorScheme.secondary),
              indicatorColor: Colors.white,
              labelColor: Colors.white,
              unselectedLabelColor: Colors.white70,
              labelStyle: TextStyle(fontWeight: FontWeight.bold, fontSize: 16.sp, fontFamily: 'JannaR'),
              unselectedLabelStyle: TextStyle(fontWeight: FontWeight.normal, fontSize: 16.sp, fontFamily: 'JannaR'),
            ),
          ),
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          ...categories.map(
            (category) => StreamBuilder<QuerySnapshot>(
              key: Key('category_$category'),
              stream: FirebaseFirestore.instance.collection('products').where('serviceId', isEqualTo: widget.serviceId).where('category', isEqualTo: category).snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  // Show shimmer loading effect
                  return Padding(
                    padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
                    child: ListView.builder(
                      shrinkWrap: true,
                      physics: NeverScrollableScrollPhysics(),
                      itemCount: 4,
                      itemBuilder: (context, index) {
                        return Padding(
                          padding: EdgeInsets.only(bottom: 2.h),
                          child: Container(
                            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)),
                            width: double.infinity,
                            constraints: BoxConstraints(minHeight: 22.h),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  height: 20.h,
                                  width: double.infinity,
                                  decoration: BoxDecoration(
                                    color: Colors.grey[300],
                                    borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
                                  ),
                                ),
                                Padding(
                                  padding: EdgeInsets.all(3.w),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Container(height: 20, width: 120, color: Colors.grey[300]),
                                      SizedBox(height: 8),
                                      Container(height: 16, width: 80, color: Colors.grey[300]),
                                      SizedBox(height: 8),
                                      Container(height: 14, width: double.infinity, color: Colors.grey[300]),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  );
                }
                if (snapshot.hasError) {
                  return Center(
                    child: Text(
                      'حدث خطأ في تحميل المنتجات',
                      style: TextStyle(fontSize: 18.sp, color: AppColors.red, fontFamily: 'JannaR'),
                    ),
                  );
                }
                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return Center(
                    child: Text(
                      'لا توجد منتجات متاحة لهذه الخدمة',
                      style: TextStyle(fontSize: 18.sp, color: AppColors.boldGrey, fontFamily: 'JannaR'),
                    ),
                  );
                }
                final products = snapshot.data!.docs;
                return MediaQuery(
                  data: MediaQuery.of(context).copyWith(textScaleFactor: 1.0),
                  child: ListView.builder(
                    shrinkWrap: true,
                    physics: ScrollPhysics(),
                    padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
                    itemCount: products.length + ((products.length + 3) ~/ 4),
                    itemBuilder: (context, index) {
                      // Banner at index 0 (header)
                      if (index == 0) {
                        return UnifiedAdsBannerWidget(width: 95.w, height: 250, styleName: 'products');
                      }
                      int numBannersBefore = (index / 5).floor();
                      if (index > 0 && (index - 1) % 5 == 4) {
                        return UnifiedAdsBannerWidget(width: 90.w, height: 250, styleName: 'products');
                      }
                      int productIndex = index - 1 - numBannersBefore;
                      if (productIndex < 0 || productIndex >= products.length) return SizedBox.shrink();
                      // After every 4 products, insert a banner

                      final product = products[productIndex].data() as Map<String, dynamic>;
                      final productId = products[productIndex].id;
                      if (product['offerOn'] == true && product['offerExpiry'] != null && product['offerExpiry'] is Timestamp) {
                        final expiryDate = (product['offerExpiry'] as Timestamp).toDate();
                        if (expiryDate.isBefore(DateTime.now())) {
                          FirebaseFirestore.instance.collection('products').doc(productId).update({'offerOn': false});
                        }
                      }
                      return Padding(
                        padding: EdgeInsets.only(bottom: 2.h),
                        child: GestureDetector(
                          onTap: () {
                            Navigator.push(context, MaterialPageRoute(builder: (context) => ProductDetailsScreen(productId: productId, isService: true)));
                          },
                          child: Stack(
                            children: [
                              Container(
                                margin: EdgeInsets.symmetric(vertical: 0.5.h),
                                decoration: BoxDecoration(
                                  color: colorScheme.surface,
                                  borderRadius: BorderRadius.circular(18),
                                  boxShadow: [BoxShadow(color: colorScheme.primary.withOpacity(0.08), spreadRadius: 1, blurRadius: 16, offset: Offset(0, 6))],
                                  border: Border.all(color: colorScheme.primary.withOpacity(0.10), width: 1.2),
                                ),
                                width: double.infinity,
                                constraints: BoxConstraints(minHeight: 22.h),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    if (product['imageUrl'] != null && product['imageUrl'].toString().isNotEmpty)
                                      Container(
                                        decoration: BoxDecoration(
                                          borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
                                          color: AppColors.backgroundGrey,
                                        ),
                                        child: ClipRRect(
                                          borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
                                          child: CachedNetworkImage(
                                            imageUrl: product['imageUrl'],
                                            width: double.infinity,
                                            height: 20.h,
                                            fit: BoxFit.contain,
                                            placeholder: (context, url) => Container(height: 20.h, alignment: Alignment.center, child: CircularProgressIndicator()),
                                            errorWidget: (context, url, error) => Container(
                                              height: 20.h,
                                              color: colorScheme.surfaceVariant,
                                              child: Icon(Icons.broken_image, size: 8.h, color: colorScheme.onSurface.withOpacity(0.5)),
                                            ),
                                          ),
                                        ),
                                      ),
                                    Padding(
                                      padding: EdgeInsets.all(3.w),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                            children: [
                                              Expanded(
                                                child: Text(
                                                  product['name'] ?? 'بدون اسم',
                                                  style: TextStyle(fontSize: 20.sp, fontFamily: 'JannaR', color: colorScheme.primary, fontWeight: FontWeight.bold),
                                                  overflow: TextOverflow.ellipsis,
                                                ),
                                              ),
                                              SizedBox(width: 2.w),
                                              Column(
                                                crossAxisAlignment: CrossAxisAlignment.end,
                                                children: [
                                                  Row(
                                                    children: [
                                                      if (product['offerOn'] == true)
                                                        Row(
                                                          children: [
                                                            Text(
                                                              '${product['offerPrice'] ?? '-'} ${product['currency'] ?? ''}',
                                                              style: TextStyle(fontSize: 18.sp, color: Colors.green[700], fontFamily: 'JannaR', fontWeight: FontWeight.bold),
                                                            ),
                                                            SizedBox(width: 1.w),
                                                            Container(
                                                              padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 0.5.h),
                                                              decoration: BoxDecoration(color: Colors.green[100], borderRadius: BorderRadius.circular(8)),
                                                              child: Text(
                                                                'عرض',
                                                                style: TextStyle(color: Colors.green[800], fontWeight: FontWeight.bold, fontFamily: 'JannaR', fontSize: 14.sp),
                                                              ),
                                                            ),
                                                          ],
                                                        )
                                                      else
                                                        Text(
                                                          '${product['price'] ?? '-'} ${product['currency'] ?? ''}',
                                                          style: TextStyle(fontSize: 16.sp, color: Colors.green[700], fontFamily: 'JannaR', fontWeight: FontWeight.bold),
                                                        ),
                                                    ],
                                                  ),
                                                  if (product['offerOn'] == true)
                                                    Row(
                                                      children: [
                                                        Text(
                                                          '${product['price'] ?? '-'} ${product['currency'] ?? ''}',
                                                          style: TextStyle(
                                                            fontSize: 14.sp,
                                                            decoration: TextDecoration.lineThrough,
                                                            decorationColor: colorScheme.onSurface,
                                                            decorationThickness: 2,
                                                            decorationStyle: TextDecorationStyle.solid,
                                                            color: colorScheme.error,
                                                            fontFamily: 'JannaR',
                                                            fontWeight: FontWeight.bold,
                                                          ),
                                                        ),
                                                        SizedBox(width: 1.w),
                                                        Builder(
                                                          builder: (context) {
                                                            final expiry = product['offerExpiry'];
                                                            if (expiry != null && expiry is Timestamp) {
                                                              final expiryDate = expiry.toDate();
                                                              return CountdownTimerWidget(expiryDate: expiryDate, expiryDateColor: colorScheme.onSurface.withOpacity(0.8), type: '');
                                                            } else {
                                                              return SizedBox.shrink();
                                                            }
                                                          },
                                                        ),
                                                      ],
                                                    ),
                                                ],
                                              ),
                                            ],
                                          ),
                                          SizedBox(height: 1.h),
                                          Row(
                                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                            children: [
                                              Expanded(
                                                child: Text(
                                                  product['description'] ?? '',
                                                  style: TextStyle(fontSize: 15.sp, fontFamily: 'JannaR', color: colorScheme.onSurface.withOpacity(0.8)),
                                                  maxLines: 2,
                                                  overflow: TextOverflow.ellipsis,
                                                ),
                                              ),
                                              favButton(productId),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              if (product['offerOn'] == true)
                                Positioned(
                                  top: 5,
                                  left: 8,
                                  child: AnimatedScale(
                                    scale: 1.2,
                                    duration: const Duration(milliseconds: 350),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: Theme.of(context).colorScheme.secondary,
                                        borderRadius: const BorderRadius.only(topLeft: Radius.circular(18), bottomRight: Radius.circular(12)),
                                        boxShadow: [BoxShadow(color: Theme.of(context).colorScheme.primary.withOpacity(0.18), blurRadius: 6, offset: const Offset(0, 2))],
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(Icons.local_offer, color: Colors.white, size: 14),
                                          const SizedBox(width: 3),
                                          const Text(
                                            'عرض لفترة محدوده',
                                            style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold, fontFamily: 'JannaR'),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  IconButton favButton(String productId) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    return IconButton(
      style: IconButton.styleFrom(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        padding: EdgeInsets.all(2.w),
      ),
      key: Key('favButton_$productId'),
      icon: Icon(
        (UserData.data != null && (UserData.data!['favList'] as List).contains(productId)) ? Icons.favorite : Icons.favorite_border,
        color: (UserData.data != null && (UserData.data!['favList'] as List).contains(productId)) ? colorScheme.error : Colors.grey.withOpacity(0.7),
        size: 22.sp,
      ),
      onPressed: () async {
        final userPhone = UserData.data?['phone'];
        if (userPhone == null) return;
        final favList = List<String>.from(UserData.data!['favList'] ?? []);
        final isFav = favList.contains(productId);
        final userRef = FirebaseFirestore.instance.collection('users').doc(userPhone);
        if (isFav) {
          await userRef.update({
            'favList': FieldValue.arrayRemove([productId]),
          });
          favList.remove(productId);
        } else {
          await userRef.update({
            'favList': FieldValue.arrayUnion([productId]),
          });
          favList.add(productId);
        }
        setState(() {
          UserData.data!['favList'] = favList;
        });
        await UserData.fetchUser(userPhone);
      },
    );
  }
}
