import 'package:cached_network_image/cached_network_image.dart';
import 'package:gateofgames/global/app_colors.dart';
import 'package:gateofgames/global/app_data.dart';
import 'package:gateofgames/screens/games_screens/product_details_screen.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:gateofgames/widgets/showdate.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

class FavoritesListScreen extends StatefulWidget {
  final bool isNeedAppBar;
  const FavoritesListScreen({super.key, this.isNeedAppBar = false});

  @override
  State<FavoritesListScreen> createState() => _FavoritesListScreenState();
}

class _FavoritesListScreenState extends State<FavoritesListScreen> {
  late Future<List<Map<String, dynamic>>> _favProductsFuture;

  @override
  void initState() {
    super.initState();
    _favProductsFuture = _fetchFavoriteProducts();
  }

  Future<List<Map<String, dynamic>>> _fetchFavoriteProducts() async {
    final favList = List<String>.from(UserData.data?['favList'] ?? []);
    if (favList.isEmpty) return [];
    final snapshots = await Future.wait(favList.map((id) => FirebaseFirestore.instance.collection('products').doc(id).get()));
    return [
      for (final snap in snapshots)
        if (snap.exists && snap.data() != null) {...snap.data() as Map<String, dynamic>, 'id': snap.id},
    ];
  }

  @override
  Widget build(BuildContext context) {
    final favList = List<String>.from(UserData.data?['favList'] ?? []);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    return Scaffold(
      appBar: !widget.isNeedAppBar
          ? null
          : AppBar(
              surfaceTintColor: colorScheme.primary,
              backgroundColor: colorScheme.primary,
              leading: IconButton(
                icon: Icon(Icons.arrow_back_ios, color: colorScheme.onPrimary, size: 22),
                onPressed: () => Navigator.pop(context),
              ),
              title: Text(
                'المفضلة',
                style: TextStyle(color: colorScheme.onPrimary, fontSize: 22, fontFamily: 'JannaR', fontWeight: FontWeight.bold),
              ),
            ),
      body: favList.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.favorite_border, color: colorScheme.primary, size: 60),
                  SizedBox(height: 2.h),
                  Text(
                    'لا يوجد منتجات مفضلة',
                    style: TextStyle(fontFamily: 'JannaR', fontSize: 20, color: colorScheme.onSurface.withOpacity(0.7), fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 1.h),
                  Text(
                    'يمكنك إضافة المنتجات إلى المفضلة بالنقر على أيقونة القلب',
                    style: TextStyle(fontFamily: 'JannaR', fontSize: 15, color: colorScheme.onSurface.withOpacity(0.5)),
                  ),
                ],
              ),
            )
          : FutureBuilder<List<Map<String, dynamic>>>(
              future: _favProductsFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  // Shimmer loading grid
                  return ListView.builder(
                    padding: EdgeInsets.all(16),
                    itemCount: 6,
                    itemBuilder: (context, i) => Container(
                      decoration: BoxDecoration(color: colorScheme.surfaceVariant, borderRadius: BorderRadius.circular(18)),
                      child: Container(
                        height: 250,
                        margin: EdgeInsets.symmetric(vertical: 0.5.h),
                        decoration: BoxDecoration(
                          color: colorScheme.surface,
                          borderRadius: BorderRadius.circular(18),
                          boxShadow: [BoxShadow(color: colorScheme.primary.withOpacity(0.08), spreadRadius: 1, blurRadius: 16, offset: Offset(0, 6))],
                          border: Border.all(color: colorScheme.primary.withOpacity(0.10), width: 1.2),
                        ),
                        child: Center(child: CircularProgressIndicator()),
                      ),
                    ),
                  );
                }
                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.favorite_border, color: colorScheme.primary, size: 60),
                        SizedBox(height: 2.h),
                        Text(
                          'لا يوجد منتجات مفضلة',
                          style: TextStyle(fontFamily: 'JannaR', fontSize: 20, color: colorScheme.onSurface.withOpacity(0.7), fontWeight: FontWeight.bold),
                        ),
                        SizedBox(height: 1.h),
                        Text(
                          'يمكنك إضافة المنتجات إلى المفضلة بالنقر على أيقونة القلب',
                          style: TextStyle(fontFamily: 'JannaR', fontSize: 15, color: colorScheme.onSurface.withOpacity(0.5)),
                        ),
                      ],
                    ),
                  );
                }
                final products = snapshot.data!;
                return Padding(
                  padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 1.h),
                  child: ListView.separated(
                    itemCount: products.length,
                    separatorBuilder: (context, i) => SizedBox(height: 1.5.h),
                    itemBuilder: (context, index) {
                      final product = products[index];
                      final productId = product['id'];
                      return GestureDetector(
                        onTap: () {
                          Navigator.push(context, MaterialPageRoute(builder: (context) => ProductDetailsScreen(productId: productId)));
                        },
                        child: AnimatedContainer(
                          duration: Duration(milliseconds: 200),
                          curve: Curves.easeInOut,
                          margin: EdgeInsets.symmetric(vertical: 0.5.h),
                          decoration: BoxDecoration(
                            color: colorScheme.surface,
                            borderRadius: BorderRadius.circular(18),
                            boxShadow: [BoxShadow(color: colorScheme.primary.withOpacity(0.10), spreadRadius: 1, blurRadius: 18, offset: Offset(0, 8))],
                            border: Border.all(color: colorScheme.primary.withOpacity(0.13), width: 1.2),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (product['imageUrl'] != null && product['imageUrl'].toString().isNotEmpty)
                                ClipRRect(
                                  borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
                                  child: Container(
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
                                      color: AppColors.backgroundGrey,
                                    ),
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
                                        Tooltip(
                                          message: (UserData.data != null && (UserData.data!['favList'] as List).contains(productId)) ? 'إزالة من المفضلة' : 'إضافة إلى المفضلة',
                                          child: Material(
                                            color: Colors.transparent,
                                            child: InkWell(
                                              borderRadius: BorderRadius.circular(50),
                                              onTap: () => _toggleFav(productId),
                                              child: Padding(
                                                padding: const EdgeInsets.all(6.0),
                                                child: Icon(
                                                  (UserData.data != null && (UserData.data!['favList'] as List).contains(productId)) ? Icons.favorite : Icons.favorite_border,
                                                  color: (UserData.data != null && (UserData.data!['favList'] as List).contains(productId)) ? colorScheme.error : colorScheme.onSurface.withOpacity(0.7),
                                                  size: 26,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    SizedBox(height: 1.h),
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
                                                return Text(
                                                  ' ',
                                                  key: const Key('productDescription'),
                                                  style: TextStyle(fontSize: 13.sp, color: colorScheme.onSurface.withOpacity(0.7), fontFamily: 'JannaR'),
                                                );
                                              }
                                            },
                                          ),
                                        ],
                                      ),
                                    SizedBox(height: 1.h),
                                    Text(
                                      product['description'] ?? '',
                                      style: TextStyle(fontSize: 15.sp, fontFamily: 'JannaR', color: colorScheme.onSurface.withOpacity(0.8)),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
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
              },
            ),
    );
  }

  Future<void> _toggleFav(String productId) async {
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
      UserData.fetchUser(userPhone);
    });
  }
}
/* StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('orders').where('userPhone', isEqualTo: FirebaseAuth.instance.currentUser?.phoneNumber).orderBy('createdAt', descending: true).snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return Center(
              child: Text('لا توجد طلبات لك حالياً', style: TextStyle(fontSize: 22, color: AppColors.primary)),
            );
          }
          final orders = snapshot.data!.docs;
          return ListView.builder(
            itemCount: orders.length,
            itemBuilder: (context, i) {
              final order = orders[i].data() as Map<String, dynamic>;
              final products = order['products'] ?? [];
              final firstProduct = products.isNotEmpty ? products[0] : null;
              final accountInfoList = firstProduct != null ? (firstProduct['accountInfoList'] ?? []) : [];
              return FutureBuilder<DocumentSnapshot>(
                future: firstProduct != null ? FirebaseFirestore.instance.collection('products').doc(firstProduct['productId']).get() : null,
                builder: (context, productSnapshot) {
                  final productData = productSnapshot.data?.data() as Map<String, dynamic>?;
                  Color statusColor = order['status'] == 'pending_review'
                      ? Colors.yellow.shade100
                      : order['status'] == 'confirmed'
                      ? Colors.blue.shade100
                      : order['status'] == 'complete'
                      ? Colors.green.shade200
                      : Colors.red.shade100;
                  String statusText = order['status'] == 'pending_review'
                      ? 'قيد المراجعة'
                      : order['status'] == 'confirmed'
                      ? 'تم تأكيد الدفع'
                      : order['status'] == 'complete'
                      ? 'تم تأكيد الشحن'
                      : '---';
                  Color chipColor = order['status'] == 'pending_review'
                      ? Colors.orange
                      : order['status'] == 'confirmed'
                      ? Colors.blue
                      : order['status'] == 'complete'
                      ? Colors.green
                      : Colors.red;
                  return Card(
                    color: statusColor,
                    margin: EdgeInsets.symmetric(horizontal: 3.5.w, vertical: 1.5.h),
                    elevation: 5,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(2.2.h)),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(2.2.h),
                      onTap: () {
                        // عرض تفاصيل الطلب في Dialog عصري للمستخدم
                        showDialog(
                          context: context,
                          builder: (context) {
                            return AlertDialog(
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(2.2.h)),
                              title: Row(
                                children: [
                                  Icon(Icons.receipt_long, color: AppColors.primary, size: 2.2.h),
                                  SizedBox(width: 2.w),
                                  Text(
                                    'تفاصيل الطلب',
                                    style: TextStyle(fontFamily: 'JannaR', fontWeight: FontWeight.bold, fontSize: 2.1.h),
                                  ),
                                ],
                              ),
                              content: SizedBox(
                                width: 80.w,
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'عدد المنتجات: ${products.length}',
                                      style: TextStyle(fontFamily: 'JannaR', fontWeight: FontWeight.bold, fontSize: 2.h),
                                    ),
                                    SizedBox(height: 1.h),
                                    ...products.map(
                                      (prod) => FutureBuilder<DocumentSnapshot>(
                                        future: FirebaseFirestore.instance.collection('products').doc(prod['productId']).get(),
                                        builder: (context, snapshot) {
                                          String productName = prod['productId'] ?? '---';
                                          String? imageUrl;
                                          if (snapshot.hasData && snapshot.data != null && snapshot.data!.exists) {
                                            final data = snapshot.data!.data() as Map<String, dynamic>?;
                                            if (data != null) {
                                              if (data['name'] != null) productName = data['name'];
                                              if (data['imageUrl'] != null) imageUrl = data['imageUrl'];
                                            }
                                          }
                                          return Container(
                                            margin: EdgeInsets.symmetric(vertical: 0.8.h),
                                            padding: EdgeInsets.all(1.2.h),
                                            decoration: BoxDecoration(
                                              color: Colors.grey[100],
                                              borderRadius: BorderRadius.circular(1.8.h),
                                              boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 1.2.h, offset: Offset(0, 0.3.h))],
                                            ),
                                            child: Row(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                ClipRRect(
                                                  borderRadius: BorderRadius.circular(1.1.h),
                                                  child: imageUrl != null
                                                      ? Image .network(imageUrl, width: 6.2.h, height: 6.2.h, fit: BoxFit.cover)
                                                      : Container(
                                                          width: 6.2.h,
                                                          height: 6.2.h,
                                                          color: Colors.grey[300],
                                                          child: Icon(Icons.image, size: 3.1.h, color: Colors.grey[400]),
                                                        ),
                                                ),
                                                SizedBox(width: 2.2.w),
                                                Expanded(
                                                  child: Column(
                                                    crossAxisAlignment: CrossAxisAlignment.start,
                                                    children: [
                                                      Text(
                                                        productName,
                                                        style: TextStyle(fontFamily: 'JannaR', fontWeight: FontWeight.bold, fontSize: 2.1.h, color: AppColors.primary),
                                                      ),
                                                      if ((prod['accountInfoList'] ?? []).isNotEmpty)
                                                        Padding(
                                                          padding: EdgeInsets.only(top: 0.5.h),
                                                          child: Row(
                                                            children: [
                                                              Icon(Icons.person, color: Colors.deepPurple, size: 2.h),
                                                              SizedBox(width: 1.w),
                                                              Text(
                                                                (prod['accountInfoList'][0]['isID'] == true) ? 'ID:${prod['accountInfoList'][0]['playerId']}' : (prod['accountInfoList'][0]['email'] ?? ''),
                                                                style: TextStyle(fontFamily: 'JannaR', fontSize: 1.7.h, color: Colors.black87),
                                                              ),
                                                            ],
                                                          ),
                                                        ),
                                                    ],
                                                  ),
                                                ),
                                              ],
                                            ),
                                          );
                                        },
                                      ),
                                    ),
                                    Divider(),
                                    Row(
                                      children: [
                                        Icon(Icons.info, color: AppColors.primary, size: 2.1.h),
                                        SizedBox(width: 1.w),
                                        Text(
                                          'الحالة: ',
                                          style: TextStyle(fontFamily: 'JannaR', fontWeight: FontWeight.bold, fontSize: 1.8.h),
                                        ),
                                        Text(
                                          statusText,
                                          style: TextStyle(fontFamily: 'JannaR', fontSize: 1.8.h),
                                        ),
                                      ],
                                    ),
                                    SizedBox(height: 0.8.h),
                                    Row(
                                      children: [
                                        Icon(Icons.access_time, color: Colors.black45, size: 2.1.h),
                                        SizedBox(width: 1.w),
                                        Text(
                                          _formatDate(order['createdAt']),
                                          style: TextStyle(fontFamily: 'JannaR', fontSize: 1.7.h, color: Colors.black54),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(context),
                                  child: Text(
                                    'إغلاق',
                                    style: TextStyle(fontFamily: 'JannaR', color: AppColors.primary, fontSize: 2.h),
                                  ),
                                ),
                              ],
                            );
                          },
                        );
                      },
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: 1.5.h, horizontal: 1.2.h),
                        child: Row(
                          children: [
                            // صورة المنتج الأول أو أيقونة افتراضية
                            ClipRRect(
                              borderRadius: BorderRadius.circular(1.3.h),
                              child: firstProduct != null && productData != null && productData['imageUrl'] != null
                                  ? Image .network(productData['imageUrl'], width: 7.h, height: 7.h, fit: BoxFit.cover)
                                  : Container(
                                      width: 7.h,
                                      height: 7.h,
                                      color: Colors.grey[200],
                                      child: Icon(Icons.image, size: 3.5.h, color: Colors.grey[400]),
                                    ),
                            ),
                            SizedBox(width: 3.2.w),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          order['gameIdd'] ?? (productData != null ? productData['name'] ?? '---' : '---'),
                                          style: TextStyle(fontFamily: 'JannaR', fontWeight: FontWeight.bold, fontSize: 2.3.h, color: AppColors.primary),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      if (products.length > 1)
                                        Container(
                                          margin: EdgeInsets.only(right: 1.2.w),
                                          padding: EdgeInsets.symmetric(horizontal: 2.2.w, vertical: 0.5.h),
                                          decoration: BoxDecoration(color: AppColors.primary.withOpacity(0.09), borderRadius: BorderRadius.circular(1.1.h)),
                                          child: Row(
                                            children: [
                                              Icon(Icons.shopping_cart, size: 1.9.h, color: AppColors.primary),
                                              SizedBox(width: 0.5.w),
                                              Text(
                                                'x${products.length}',
                                                style: TextStyle(fontFamily: 'JannaR', fontSize: 1.7.h, color: AppColors.primary),
                                              ),
                                            ],
                                          ),
                                        ),
                                    ],
                                  ),
                                  SizedBox(height: 0.8.h),
                                  Row(
                                    children: [
                                      Chip(
                                        label: Text(
                                          statusText,
                                          style: TextStyle(fontFamily: 'JannaR', color: Colors.white, fontWeight: FontWeight.bold, fontSize: 1.7.h),
                                        ),
                                        backgroundColor: chipColor,
                                        padding: EdgeInsets.symmetric(horizontal: 2.2.w, vertical: 0.1.h),
                                      ),
                                      SizedBox(width: 2.2.w),
                                      Icon(Icons.access_time, size: 2.1.h, color: Colors.black45),
                                      SizedBox(width: 0.5.w),
                                      Text(
                                        _formatDate(order['createdAt']),
                                        style: TextStyle(fontFamily: 'JannaR', fontSize: 1.7.h, color: Colors.black54),
                                      ),
                                    ],
                                  ),
                                  if (accountInfoList.isNotEmpty)
                                    Padding(
                                      padding: EdgeInsets.only(top: 1.h),
                                      child: Row(
                                        children: [
                                          Icon(Icons.person, color: Colors.deepPurple, size: 2.2.h),
                                          SizedBox(width: 1.w),
                                          Text(
                                            'بيانات حساب: ',
                                            style: TextStyle(fontFamily: 'JannaR', fontSize: 1.7.h, color: Colors.deepPurple),
                                          ),
                                          Expanded(
                                            child: Text(
                                              accountInfoList[0]['isID'] == true ? 'ID:${accountInfoList[0]['playerId']}' : (accountInfoList[0]['email'] ?? ''),
                                              style: TextStyle(fontFamily: 'JannaR', fontSize: 1.7.h, color: Colors.black87),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  if (order['status'] == 'complete')
                                    Padding(
                                      padding: EdgeInsets.only(top: 1.5.h),
                                      child: SizedBox(
                                        width: double.infinity,
                                        child: Material(
                                          color: Colors.transparent,
                                          child: InkWell(
                                            borderRadius: BorderRadius.circular(1.5.h),
                                            onTap: () {
                                              Navigator.push(context, MaterialPageRoute(builder: (context) => RateProductsScreen(productIds: products.map((prod) => prod['productId']).toList())));
                                            },
                                            child: Ink(
                                              decoration: BoxDecoration(
                                                gradient: LinearGradient(colors: [AppColors.primary, Colors.deepPurple]),
                                                borderRadius: BorderRadius.circular(1.5.h),
                                                boxShadow: [BoxShadow(color: AppColors.primary.withOpacity(0.12), blurRadius: 1.2.h, offset: Offset(0, 0.7.h))],
                                              ),
                                              child: Padding(
                                                padding: EdgeInsets.symmetric(vertical: 1.5.h),
                                                child: Center(
                                                  child: Text(
                                                    'تقييم الخدمة',
                                                    style: TextStyle(fontFamily: 'JannaR', fontWeight: FontWeight.bold, fontSize: 2.2.h, color: Colors.white, letterSpacing: 1.2),
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            Icon(Icons.arrow_forward_ios, color: AppColors.primary, size: 2.5.h),
                          ],
                        ),
                      ),
                    ), // Close Card
                  );
                },
              ); // Close FutureBuilder
            },
          ); // Close ListView.builder
        },
      ),
    */