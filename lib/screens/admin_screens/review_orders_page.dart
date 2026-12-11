import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:gateofgames/global/constants.dart';
import 'package:gateofgames/screens/admin_screens/admin_confirming.dart';
import 'package:flutter/material.dart';
import 'package:gateofgames/global/app_colors.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:url_launcher/url_launcher.dart';

class ReviewOrdersPage extends StatefulWidget {
  final String? userPhone;
  final Map? user;

  const ReviewOrdersPage({super.key, this.userPhone, this.user});
  @override
  State<ReviewOrdersPage> createState() => _ReviewOrdersPageState();
}

class _ReviewOrdersPageState extends State<ReviewOrdersPage> {
  @override
  Widget build(BuildContext context) {
    Constarcts.myLoggingINS(widget.user);

    return MediaQuery(
      data: MediaQuery.of(context).copyWith(textScaleFactor: .9),
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: AppColors.primary,
          // ignore: prefer_interpolation_to_compose_strings
          title: widget.userPhone != null ? Text('مراجعة الطلبات ' + widget.user!['name'], style: TextStyle(color: Colors.white)) : Text('مراجعة الطلبات', style: TextStyle(color: Colors.white)),
        ),
        body: StreamBuilder<QuerySnapshot>(
          stream: widget.userPhone != null
              ? FirebaseFirestore.instance.collection('orders').where('userPhone', isEqualTo: widget.userPhone).orderBy('createdAt', descending: true).snapshots()
              : FirebaseFirestore.instance.collection('orders').orderBy('status').orderBy('createdAt', descending: false).snapshots(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
              return const Center(child: Text('لا توجد طلبات حالياً'));
            }
            if (snapshot.hasError) {
              Constarcts.myLoggingINS(snapshot.hasError);
              return const Center(child: Text('لا '));
            }
            final allorders = snapshot.data!.docs;
            // Only include non-empty orders
            var orders = allorders.where((element) => element['status'] != null && element['status'] != '').map((element) {
              return {
                'status': element['status'],
                'data': {...element.data() as Map<String, dynamic>, 'id': element.id},
              };
            }).toList();

            // Group orders by status
            Map<String, List<Map<String, dynamic>>> groupedOrders = {};
            for (var order in orders) {
              final status = order['status'] ?? 'unknown';
              groupedOrders.putIfAbsent(status, () => []).add(order);
            }

            if (orders.isEmpty) {
              return const Center(child: Text('لا توجد طلبات حالياً'));
            }

            return MediaQuery(
              data: MediaQuery.of(context).copyWith(textScaleFactor: .9),
              child: ListView(
                padding: EdgeInsets.all(2.w),
                children: groupedOrders.entries.map((entry) {
                  final status = entry.key;
                  final statusname = status == 'pending_review'
                      ? 'قيد المراجعة'
                      : status == 'confirmed'
                      ? 'تم تأكيد الدفع'
                      : status == 'complete'
                      ? 'تم تأكيد الشحن'
                      : status == 'notConfirmed'
                      ? '❌ خطأ في الدفع'
                      : status == 'primitive'
                      ? 'بدائي'
                      : '-sdfs--';
                  final ordersList = entry.value;
                  final statusColor = status == 'pending_review'
                      ? Colors.amber.shade700
                      : status == 'confirmed'
                      ? Colors.blue.shade700
                      : status == 'complete'
                      ? Colors.green.shade700
                      : status == 'notConfirmed'
                      ? Colors.red.shade700
                      : status == 'primitive'
                      ? Colors.grey.shade700
                      : Colors.grey.shade400;
                  return ExpansionTile(
                    title: Row(
                      children: [
                        Icon(Icons.folder_open, color: statusColor, size: 24),
                        SizedBox(width: 8),
                        Text(
                          'الطلبات $statusname',
                          style: TextStyle(fontFamily: 'JannaR', fontWeight: FontWeight.bold, fontSize: 18, color: statusColor),
                        ),
                        SizedBox(width: 8),
                        Container(
                          padding: EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(color: statusColor.withOpacity(0.12), borderRadius: BorderRadius.circular(12)),
                          child: Text(
                            '${ordersList.length}',
                            style: TextStyle(fontFamily: 'JannaR', fontWeight: FontWeight.bold, fontSize: 14, color: statusColor),
                          ),
                        ),
                      ],
                    ),
                    backgroundColor: statusColor.withOpacity(0.18),
                    initiallyExpanded: status == 'pending_review',
                    children: ordersList.map<Widget>((orderMap) {
                      final order = orderMap['data'] as Map<String, dynamic>;
                      final products = order['products'] ?? [];
                      return Card(
                        color: statusColor.withOpacity(0.08),
                        elevation: 3,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(2.w)),
                        margin: EdgeInsets.symmetric(horizontal: 2.w, vertical: 1.2.h),
                        child: Padding(
                          padding: EdgeInsets.all(2.w),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // بيانات المستخدم
                              FutureBuilder<DocumentSnapshot>(
                                future: FirebaseFirestore.instance.collection('users').doc(order['userPhone']).get(),
                                builder: (context, userSnapshot) {
                                  final userData = userSnapshot.data?.data() as Map<String, dynamic>?;
                                  return Card(
                                    elevation: 0,
                                    color: Colors.white.withOpacity(0.85),
                                    margin: const EdgeInsets.symmetric(vertical: 8),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                    child: Padding(
                                      padding: const EdgeInsets.all(12.0),
                                      child: Row(
                                        children: [
                                          CircleAvatar(
                                            backgroundColor: statusColor.withOpacity(0.15),
                                            child: Icon(Icons.person, color: statusColor, size: 22),
                                          ),
                                          SizedBox(width: 12),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  userData != null && userData['name'] != null ? userData['name'] : 'اسم غير متوفر',
                                                  style: TextStyle(fontFamily: 'JannaR', fontWeight: FontWeight.bold, fontSize: 16, color: statusColor),
                                                ),
                                                SizedBox(height: 2),
                                                Text(
                                                  userData != null && userData['phone'] != null ? userData['phone'] : '',
                                                  style: TextStyle(fontFamily: 'JannaR', fontSize: 14, color: Colors.grey[700]),
                                                ),
                                              ],
                                            ),
                                          ),
                                          if (userData != null && userData['phone'] != null)
                                            IconButton(
                                              icon: Icon(Icons.phone, color: Colors.deepPurple, size: 28),
                                              onPressed: () {
                                                final phoneNumber = userData?['phone'] ?? '';
                                                if (phoneNumber.isNotEmpty) {
                                                  launch('tel:$phoneNumber');
                                                }
                                              },
                                            )
                                          else
                                            CircularProgressIndicator(),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              ),
                              Divider(thickness: 1.2, color: statusColor.withOpacity(0.18)),
                              // المنتجات في الطلب
                              Text(
                                'المنتجات:',
                                style: TextStyle(fontFamily: 'JannaR', fontWeight: FontWeight.bold, fontSize: 2.2.h, color: Colors.deepOrange),
                              ),
                              SizedBox(height: 0.7.h),
                              GridView.builder(
                                shrinkWrap: true,
                                itemCount: products.length,
                                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, mainAxisSpacing: 1.2.h, crossAxisSpacing: 1.2.h, childAspectRatio: 2.9),
                                physics: NeverScrollableScrollPhysics(),
                                itemBuilder: (context, idx) {
                                  final prod = products[idx];
                                  return FutureBuilder<DocumentSnapshot>(
                                    future: FirebaseFirestore.instance.collection('products').doc(prod['productId']).get(),
                                    builder: (context, productSnapshot) {
                                      final productData = productSnapshot.data?.data() as Map<String, dynamic>?;
                                      return AnimatedContainer(
                                        duration: Duration(milliseconds: 200),
                                        decoration: BoxDecoration(
                                          gradient: LinearGradient(colors: [Colors.white, AppColors.primary.withOpacity(0.04)], begin: Alignment.topLeft, end: Alignment.bottomRight),
                                          borderRadius: BorderRadius.circular(1.5.w),
                                          border: Border.all(color: AppColors.primary.withOpacity(0.10)),
                                          boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.06), blurRadius: 2, offset: Offset(0, 1))],
                                        ),
                                        padding: EdgeInsets.symmetric(horizontal: 1.2.w, vertical: 0.7.h),
                                        child: Row(
                                          children: [
                                            ClipRRect(
                                              borderRadius: BorderRadius.circular(1.2.w),
                                              child: productData != null && productData['imageUrl'] != null
                                                  ? CachedNetworkImage(
                                                      imageUrl: productData['imageUrl'],
                                                      width: 5.2.w,
                                                      height: 5.2.w,
                                                      fit: BoxFit.cover,
                                                      placeholder: (context, url) => Container(
                                                        width: 5.2.w,
                                                        height: 5.2.w,
                                                        color: Colors.grey[200],
                                                        child: Icon(Icons.image, size: 2.2.h, color: Colors.grey[400]),
                                                      ),
                                                      errorWidget: (context, url, error) => Container(
                                                        width: 5.2.w,
                                                        height: 5.2.w,
                                                        color: Colors.grey[200],
                                                        child: Icon(Icons.broken_image, size: 2.2.h, color: Colors.grey[400]),
                                                      ),
                                                    )
                                                  : Container(
                                                      width: 5.2.w,
                                                      height: 5.2.w,
                                                      color: Colors.grey[200],
                                                      child: Icon(Icons.image, size: 2.2.h, color: Colors.grey[400]),
                                                    ),
                                            ),
                                            SizedBox(width: 1.2.w),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                mainAxisAlignment: MainAxisAlignment.center,
                                                children: [
                                                  Text(
                                                    productData != null ? productData['name'] ?? '--' : '--',
                                                    style: TextStyle(fontFamily: 'JannaR', fontWeight: FontWeight.w700, fontSize: 1.7.h, color: AppColors.primary),
                                                    maxLines: 1,
                                                    overflow: TextOverflow.ellipsis,
                                                  ),
                                                  SizedBox(height: 0.3.h),
                                                  Text(
                                                    'الكمية: ${prod['qty'] ?? 1}',
                                                    style: TextStyle(fontFamily: 'JannaR', fontSize: 1.3.h, color: Colors.blue[900], fontWeight: FontWeight.bold),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                      );
                                    },
                                  );
                                },
                              ),
                              Divider(thickness: 1.2, color: statusColor.withOpacity(0.18)),
                              // بيانات الحسابات لكل منتج
                              Text(
                                'بيانات الحسابات:',
                                style: TextStyle(fontFamily: 'JannaR', fontWeight: FontWeight.bold, fontSize: 16, color: Colors.deepPurple),
                              ),
                              const SizedBox(height: 4),
                              ...products.map((prod) {
                                final accountInfoList = prod['accountInfoList'] ?? [];
                                return Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    FutureBuilder<DocumentSnapshot>(
                                      future: FirebaseFirestore.instance.collection('products').doc(prod['productId']).get(),
                                      builder: (context, productSnapshot) {
                                        final productData = productSnapshot.data?.data() as Map<String, dynamic>?;
                                        return Text(
                                          'منتج: ${productData != null ? productData['name'] ?? prod['productId'] : prod['productId']}',
                                          style: TextStyle(fontFamily: 'JannaR', fontWeight: FontWeight.bold, fontSize: 14, color: AppColors.primary),
                                        );
                                      },
                                    ),
                                    ...List.generate(accountInfoList.length, (idx) {
                                      final info = accountInfoList[idx];
                                      if (info['isID'] == true) {
                                        return Row(
                                          children: [
                                            Icon(Icons.person, color: Colors.blueGrey, size: 16),
                                            SizedBox(width: 4),
                                            Text(
                                              'ID اللاعب: ${info['playerId']}',
                                              style: TextStyle(fontFamily: 'JannaR', fontSize: 13, color: Colors.black87),
                                            ),
                                          ],
                                        );
                                      } else if ((info['email'] ?? '').isNotEmpty && (info['password'] ?? '').isNotEmpty) {
                                        return Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              children: [
                                                Icon(Icons.email, color: Colors.blueGrey, size: 16),
                                                SizedBox(width: 4),
                                                Text(
                                                  'Email: ${info['email']}',
                                                  style: TextStyle(fontFamily: 'JannaR', fontSize: 13, color: Colors.black87),
                                                ),
                                              ],
                                            ),
                                            Row(
                                              children: [
                                                Icon(Icons.lock, color: Colors.blueGrey, size: 16),
                                                SizedBox(width: 4),
                                                Text(
                                                  'Password: ${info['password']}',
                                                  style: TextStyle(fontFamily: 'JannaR', fontSize: 13, color: Colors.black87),
                                                ),
                                              ],
                                            ),
                                          ],
                                        );
                                      } else if ((info['email'] ?? '').isNotEmpty) {
                                        return Row(
                                          children: [
                                            Icon(Icons.email, color: Colors.blueGrey, size: 16),
                                            SizedBox(width: 4),
                                            Text(
                                              'Email: ${info['email']}',
                                              style: TextStyle(fontFamily: 'JannaR', fontSize: 13, color: Colors.black87),
                                            ),
                                          ],
                                        );
                                      } else {
                                        return SizedBox.shrink();
                                      }
                                    }),
                                    const SizedBox(height: 6),
                                  ],
                                );
                              }).toList(),
                              Divider(thickness: 1.2, color: statusColor.withOpacity(0.18)),
                              // الحالة
                              Row(
                                children: [
                                  Icon(Icons.info, color: statusColor, size: 22),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      'الحالة: $statusname',
                                      style: TextStyle(fontFamily: 'JannaR', fontWeight: FontWeight.bold, fontSize: 17, color: statusColor),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              if (status != 'complete')
                                if (widget.userPhone == null) ...[
                                  Row(
                                    children: [
                                      Expanded(
                                        child: ElevatedButton.icon(
                                          icon: Icon(Icons.check_circle, color: Colors.white),
                                          onPressed: () {
                                            Navigator.push(context, MaterialPageRoute(builder: (context) => AdminConfirming(orderId: order['id'])));
                                          },
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: statusColor,
                                            padding: EdgeInsets.symmetric(vertical: 1.5.h),
                                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                          ),
                                          label: Text(
                                            'تأكيد الطلب',
                                            style: TextStyle(fontFamily: 'JannaR', fontSize: 18, color: Colors.white),
                                          ),
                                        ),
                                      ),
                                      SizedBox(width: 2.w),
                                      Expanded(
                                        child: ElevatedButton.icon(
                                          icon: Icon(Icons.cancel, color: Colors.white),
                                          onPressed: () {
                                            Navigator.push(context, MaterialPageRoute(builder: (context) => AdminConfirming(orderId: order['id'])));
                                          },
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: Colors.redAccent,
                                            padding: EdgeInsets.symmetric(vertical: 1.5.h),
                                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                          ),
                                          label: Text(
                                            'رفض الطلب',
                                            style: TextStyle(fontFamily: 'JannaR', fontSize: 18, color: Colors.white),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                ],
                            ],
                          ),
                        ),
                      );
                    }).toList(), // <-- Ensure .toList() for children
                  );
                }).toList(), // <-- Ensure .toList() for ListView children
              ),
            );
          },
        ),
      ),
    );
  }
}
