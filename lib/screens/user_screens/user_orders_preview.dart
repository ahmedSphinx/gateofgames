import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:gateofgames/global/app_colors.dart';
import 'package:gateofgames/global/app_data.dart';
import 'package:gateofgames/screens/user_screens/rate_products_screen.dart';
import 'package:gateofgames/widgets/showdate.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

class UserOrdersPreview extends StatefulWidget {
  @override
  State<UserOrdersPreview> createState() => _UserOrdersPreviewState();
}

class _UserOrdersPreviewState extends State<UserOrdersPreview> {
  updateLength(length) {
    FirebaseFirestore.instance.collection('users').doc(UserData.data!['phone']).update({'ordersCount': length}).then((_) {}).catchError((error) {});
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    return MediaQuery(
      data: MediaQuery.of(context).copyWith(textScaleFactor: 1.0),
      child: Scaffold(
        backgroundColor: colorScheme.background,
        appBar: AppBar(
          automaticallyImplyLeading: true,
          flexibleSpace: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [AppColors.primary, AppColors.secColor], begin: Alignment.topLeft, end: Alignment.bottomRight),
            ),
          ),
          backgroundColor: Colors.transparent,
          elevation: 4,

          title: Text(
            'طلباتي',
            style: const TextStyle(color: Colors.white, fontFamily: 'JannaR', fontWeight: FontWeight.bold, fontSize: 20),
          ),
        ),
        body: Container(
          //  color: Colors.amber,
          child: StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance.collection('orders').where('userPhone', isEqualTo: UserData.data!['phone']).orderBy('createdAt', descending: true).snapshots(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return ListView.separated(
                  scrollDirection: Axis.vertical,
                  itemCount: 3,
                  shrinkWrap: true,
                  physics: NeverScrollableScrollPhysics(),
                  separatorBuilder: (context, i) => SizedBox(height: 10),
                  itemBuilder: (context, i) => Card(
                    elevation: 1,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    child: Container(width: 160, height: 100, color: Theme.of(context).colorScheme.background),
                  ),
                );
              }
              if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                return Center(
                  child: Text('لا توجد طلبات لك حالياً', style: TextStyle(fontSize: 16, color: colorScheme.onPrimary)),
                );
              }
              final orders = snapshot.data!.docs.toList();
              WidgetsBinding.instance.addPostFrameCallback((_) {
                updateLength(orders.length);
              });
              return ListView.separated(
                scrollDirection: Axis.vertical,
                itemCount: orders.length,
                shrinkWrap: true,
                physics: NeverScrollableScrollPhysics(),
                separatorBuilder: (context, i) => SizedBox(height: 1),
                itemBuilder: (context, i) {
                  final order = orders[i].data() as Map<String, dynamic>;
                  final products = order['products'] ?? [];
                  final firstProduct = products.isNotEmpty ? products[0] : null;
                  return FutureBuilder<DocumentSnapshot>(
                    future: firstProduct != null ? FirebaseFirestore.instance.collection('products').doc(firstProduct['productId']).get() : null,
                    builder: (context, productSnapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return SizedBox();
                      }
                      final productData = productSnapshot.data?.data() as Map<String, dynamic>?;
                      String? imageUrl = productData?['imageUrl'];
                      String productName = productData?['name'] ?? '---';
                      String statusText = order['status'] == 'pending_review'
                          ? 'قيد المراجعة'
                          : order['status'] == 'confirmed'
                          ? 'تم تأكيد الدفع'
                          : order['status'] == 'complete'
                          ? 'تم تأكيد الشحن'
                          : 'خطأ';
                      Color chipColor = order['status'] == 'pending_review'
                          ? Colors.orange[200]!
                          : order['status'] == 'confirmed'
                          ? Colors.blue
                          : order['status'] == 'complete'
                          ? Colors.green
                          : Colors.red;
                      IconData chipIcon = order['status'] == 'pending_review'
                          ? Icons.hourglass_bottom_outlined
                          : order['status'] == 'confirmed'
                          ? Icons.check_circle
                          : order['status'] == 'complete'
                          ? Icons.local_shipping
                          : Icons.error;
                      return MediaQuery(
                        data: MediaQuery.of(context).copyWith(textScaleFactor: 1),

                        child: GestureDetector(
                          onTap: () {
                            showDialog<void>(
                              context: context,
                              builder: (context) {
                                return MediaQuery(
                                  data: MediaQuery.of(context).copyWith(textScaleFactor: 1.0),
                                  child: AlertDialog(
                                    backgroundColor: colorScheme.surface,
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
                                    title: Row(
                                      children: [
                                        Icon(Icons.receipt_long, color: colorScheme.primary, size: 28),
                                        SizedBox(width: 10),
                                        Text(
                                          'تفاصيل الطلب',
                                          style: TextStyle(fontFamily: 'JannaR', fontWeight: FontWeight.bold, fontSize: 22, color: colorScheme.primary),
                                        ),
                                      ],
                                    ),
                                    content: SizedBox(
                                      width: 340,
                                      child: SingleChildScrollView(
                                        child: Column(
                                          mainAxisSize: MainAxisSize.min,
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              children: [
                                                Icon(Icons.shopping_bag, color: colorScheme.secondary, size: 22),
                                                SizedBox(width: 6),
                                                Text(
                                                  'عدد المنتجات: ${products.length}',
                                                  style: TextStyle(fontFamily: 'JannaR', fontWeight: FontWeight.bold, fontSize: 16, color: colorScheme.onSurface),
                                                ),
                                              ],
                                            ),
                                            SizedBox(height: 10),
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
                                                    margin: EdgeInsets.symmetric(vertical: 7),
                                                    padding: EdgeInsets.all(10),
                                                    decoration: BoxDecoration(
                                                      color: colorScheme.surfaceVariant,
                                                      borderRadius: BorderRadius.circular(14),
                                                      boxShadow: [BoxShadow(color: colorScheme.shadow.withOpacity(0.07), blurRadius: 7, offset: Offset(0, 2))],
                                                    ),
                                                    child: Row(
                                                      crossAxisAlignment: CrossAxisAlignment.start,
                                                      children: [
                                                        ClipRRect(
                                                          borderRadius: BorderRadius.circular(8),
                                                          child: imageUrl != null
                                                              ? CachedNetworkImage(
                                                                  imageUrl: imageUrl,
                                                                  width: 54,
                                                                  height: 54,
                                                                  fit: BoxFit.cover,
                                                                  placeholder: (context, url) => Container(
                                                                    width: 54,
                                                                    height: 54,
                                                                    color: colorScheme.background,
                                                                    child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
                                                                  ),
                                                                  errorWidget: (context, url, error) => Container(
                                                                    width: 54,
                                                                    height: 54,
                                                                    color: colorScheme.background,
                                                                    child: Icon(Icons.broken_image, color: colorScheme.primary, size: 28),
                                                                  ),
                                                                )
                                                              : Container(
                                                                  width: 54,
                                                                  height: 54,
                                                                  color: colorScheme.background,
                                                                  child: Icon(Icons.image, size: 28, color: colorScheme.outline),
                                                                ),
                                                        ),
                                                        SizedBox(width: 10),
                                                        Expanded(
                                                          child: Column(
                                                            crossAxisAlignment: CrossAxisAlignment.start,
                                                            children: [
                                                              Text(
                                                                productName,
                                                                maxLines: 2,
                                                                overflow: TextOverflow.ellipsis,
                                                                style: TextStyle(fontFamily: 'JannaR', fontWeight: FontWeight.bold, fontSize: 17, color: colorScheme.onSurface),
                                                              ),
                                                              if (prod['qty'] != null)
                                                                Padding(
                                                                  padding: const EdgeInsets.only(top: 2.0),
                                                                  child: Text(
                                                                    'الكمية: ${prod['qty']}',
                                                                    style: TextStyle(fontFamily: 'JannaR', fontSize: 14, color: colorScheme.onSurface.withOpacity(0.7)),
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
                                            Divider(height: 24, color: colorScheme.outline.withOpacity(0.2)),
                                            Row(
                                              children: [
                                                Icon(Icons.info_outline, color: colorScheme.secondary, size: 20),
                                                SizedBox(width: 4),
                                                Text(
                                                  'الحالة:',
                                                  style: TextStyle(fontFamily: 'JannaR', fontWeight: FontWeight.bold, fontSize: 15, color: colorScheme.onSurface),
                                                ),
                                                SizedBox(width: 4),
                                                Text(
                                                  statusText,
                                                  style: TextStyle(fontFamily: 'JannaR', color: chipColor, fontSize: 18, fontWeight: FontWeight.bold),
                                                ),
                                              ],
                                            ),
                                            SizedBox(height: 8),
                                            Row(
                                              children: [
                                                Icon(Icons.access_time, color: colorScheme.onSurface, size: 18),
                                                SizedBox(width: 4),
                                                Text(
                                                  CountdownTimerWidget.formatDate(order['createdAt']),
                                                  style: TextStyle(fontFamily: 'JannaR', fontSize: 15, color: colorScheme.onSurface),
                                                ),
                                              ],
                                            ),
                                            SizedBox(height: 8),
                                            if ((order['isService'] ?? false) && order['results'] != null)
                                              Container(
                                                width: double.infinity,
                                                padding: EdgeInsets.all(12),
                                                decoration: BoxDecoration(
                                                  color: colorScheme.surfaceVariant,
                                                  borderRadius: BorderRadius.circular(10),
                                                  border: Border.all(color: colorScheme.primary.withOpacity(0.15)),
                                                ),
                                                child: Column(
                                                  crossAxisAlignment: CrossAxisAlignment.start,
                                                  children: [
                                                    Row(
                                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                      children: [
                                                        Row(
                                                          children: [
                                                            Icon(Icons.assignment_turned_in, color: Colors.green, size: 22),
                                                            SizedBox(width: 8),
                                                            Text(
                                                              'نتائج الخدمة',
                                                              style: TextStyle(fontFamily: 'JannaR', fontWeight: FontWeight.bold, fontSize: 16, color: Colors.green),
                                                            ),
                                                          ],
                                                        ),
                                                        IconButton(
                                                          icon: const Icon(Icons.copy, color: Colors.blueGrey, size: 18),
                                                          onPressed: () {
                                                            Clipboard.setData(ClipboardData(text: order['results']));
                                                            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم النسخ'), backgroundColor: Colors.blue));
                                                          },
                                                        ),
                                                      ],
                                                    ),
                                                    SizedBox(height: 8),
                                                    Text(
                                                      order['results'],
                                                      style: TextStyle(fontFamily: 'JannaR', fontSize: 15, color: colorScheme.onSurface),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                          ],
                                        ),
                                      ),
                                    ),
                                    actions: [
                                      TextButton(
                                        onPressed: () => Navigator.pop(context),
                                        child: Text(
                                          'إغلاق',
                                          style: TextStyle(fontFamily: 'JannaR', color: colorScheme.primary, fontWeight: FontWeight.bold, fontSize: 15),
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            );
                          },
                          child: MediaQuery(
                            data: MediaQuery.of(context).copyWith(textScaleFactor: 1),
                            child: Container(
                              width: 160,
                              //padding: EdgeInsets.all(12),
                              /* decoration: BoxDecoration(
                                          //color: colorScheme.surface,
                                          borderRadius: BorderRadius.circular(16),
                                          border: Border.all(color: chipColor.withOpacity(0.6), width: 1.5),
                                          //  boxShadow: [BoxShadow(color: chipColor.withOpacity(0.18), blurRadius: 8, offset: Offset(0, 3))],
                                        ), */
                              child: Card(
                                elevation: 8,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                child: ListTile(
                                  title: Text(
                                    productName,
                                    style: TextStyle(fontFamily: 'JannaR', fontWeight: FontWeight.bold, fontSize: 22, color: colorScheme.onPrimary),
                                    maxLines: 4,

                                    overflow: TextOverflow.ellipsis,
                                    textAlign: TextAlign.start,
                                  ),
                                  subtitle: Row(
                                    mainAxisAlignment: MainAxisAlignment.start,
                                    children: [
                                      Icon(Icons.access_time, size: 16, color: colorScheme.onPrimary),
                                      SizedBox(width: 2),
                                      Expanded(
                                        child: Text(
                                          CountdownTimerWidget.formatDate(order['createdAt']),
                                          maxLines: 10,

                                          overflow: TextOverflow.ellipsis,
                                          textAlign: TextAlign.start,
                                          style: TextStyle(fontFamily: 'JannaR', color: colorScheme.onPrimary, fontSize: 15),
                                        ),
                                      ),
                                    ],
                                  ),
                                  contentPadding: EdgeInsets.all(12),
                                  leading: ClipRRect(
                                    borderRadius: BorderRadius.circular(12),
                                    child: imageUrl != null
                                        ? CachedNetworkImage(
                                            imageUrl: imageUrl,
                                            width: 60,
                                            height: 60,
                                            fit: BoxFit.cover,
                                            placeholder: (context, url) => Container(
                                              width: 60,
                                              height: 60,
                                              color: Colors.grey[200],
                                              child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
                                            ),
                                            errorWidget: (context, url, error) => Container(
                                              width: 60,
                                              height: 60,
                                              color: Colors.grey[200],
                                              child: Icon(Icons.broken_image, color: AppColors.primary, size: 32),
                                            ),
                                          )
                                        : Container(
                                            width: 60,
                                            height: 60,
                                            color: Colors.grey[200],
                                            child: Icon(Icons.image, size: 32, color: Colors.grey[400]),
                                          ),
                                  ),

                                  trailing: Column(
                                    children: [
                                      if (order['status'] == 'complete')
                                        if (order['isService'] && order['results'] != null)
                                          SizedBox(
                                            width: MediaQuery.of(context).size.width * 0.25,
                                            height: 30,
                                            child: Material(
                                              color: Colors.transparent,
                                              child: Container(
                                                decoration: BoxDecoration(
                                                  gradient: LinearGradient(colors: [AppColors.primary, Colors.deepPurple]),
                                                  borderRadius: BorderRadius.circular(1.0.h),
                                                  boxShadow: [BoxShadow(color: AppColors.primary.withOpacity(0.12), blurRadius: 1.2.h, offset: Offset(0, 0.7.h))],
                                                ),

                                                child: Padding(
                                                  padding: EdgeInsets.symmetric(vertical: 0),
                                                  child: Center(
                                                    child: Row(
                                                      mainAxisAlignment: MainAxisAlignment.center,
                                                      children: [
                                                        Expanded(
                                                          child: Text(
                                                            'ضغط لعرض النائج',
                                                            maxLines: 1,

                                                            overflow: TextOverflow.ellipsis,
                                                            style: TextStyle(fontFamily: 'JannaR', fontWeight: FontWeight.bold, fontSize: 13, color: colorScheme.onPrimary, letterSpacing: 1.2),
                                                          ),
                                                        ),
                                                        SizedBox(width: 5),
                                                        Icon(Icons.keyboard_double_arrow_down, size: 13, color: Colors.white),
                                                      ],
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ),
                                          )
                                        else
                                          SizedBox(
                                            width: MediaQuery.of(context).size.width * 0.25,
                                            height: 30,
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
                                                    borderRadius: BorderRadius.circular(1.0.h),
                                                    boxShadow: [BoxShadow(color: AppColors.primary.withOpacity(0.12), blurRadius: 1.2.h, offset: Offset(0, 0.7.h))],
                                                  ),
                                                  child: Padding(
                                                    padding: EdgeInsets.symmetric(vertical: 0),
                                                    child: Center(
                                                      child: Row(
                                                        mainAxisAlignment: MainAxisAlignment.center,
                                                        children: [
                                                          Expanded(
                                                            child: Text(
                                                              'تقييم الخدمة',
                                                              maxLines: 2,

                                                              overflow: TextOverflow.ellipsis,
                                                              style: TextStyle(fontFamily: 'JannaR', fontWeight: FontWeight.bold, fontSize: 13, color: Colors.white, letterSpacing: 1.2),
                                                            ),
                                                          ),
                                                          SizedBox(width: 5),
                                                          Icon(Icons.arrow_forward_ios_rounded, size: 13, color: Colors.white),
                                                        ],
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ),
                                          )
                                      else
                                        SizedBox(
                                          width: MediaQuery.of(context).size.width * 0.25,
                                          height: 30,
                                          child: Chip(
                                            label: Row(
                                              mainAxisAlignment: MainAxisAlignment.center,
                                              children: [
                                                Expanded(
                                                  child: Text(
                                                    statusText,
                                                    maxLines: 1,
                                                    overflow: TextOverflow.ellipsis,
                                                    textAlign: TextAlign.center,
                                                    style: TextStyle(fontFamily: 'JannaR', fontWeight: FontWeight.bold, fontSize: 13, color: Colors.white, letterSpacing: 1.2),
                                                  ),
                                                ),
                                                SizedBox(width: 5),
                                                Icon(chipIcon, size: 13, color: Colors.white),
                                              ],
                                            ),
                                            backgroundColor: chipColor,
                                            padding: EdgeInsets.symmetric(horizontal: 10, vertical: 0),
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }
}
