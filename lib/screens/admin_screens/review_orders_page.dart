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
          title: widget.userPhone != null ? Text('مراجعة الطلبات ' + widget.user!['name'], style: TextStyle(color: Colors.white)) : Text('مراجعة الطلبات', style: TextStyle(color: Colors.white)),
        ),
        body: StreamBuilder<QuerySnapshot>(
          stream: widget.userPhone != null
              ? FirebaseFirestore.instance.collection('orders').where('userPhone', isEqualTo: widget.userPhone).orderBy('createdAt', descending: true).snapshots()
              : FirebaseFirestore.instance.collection('orders').where('status', isNotEqualTo: 'primitive').orderBy('confirmedAt', descending: true).snapshots(),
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
            final orders = snapshot.data!.docs;

            return MediaQuery(
              data: MediaQuery.of(context).copyWith(textScaleFactor: .9),
              child: ListView.builder(
                itemCount: orders.length,
                itemBuilder: (context, i) {
                  final order = orders[i].data() as Map<String, dynamic>;
                  final products = order['products'] ?? [];

                  return Card(
                    color: order['status'] == 'pending_review'
                        ? Colors.yellow.shade100
                        : order['status'] == 'confirmed'
                        ? Colors.blue.shade100
                        : order['status'] == 'complete'
                        ? Colors.green.shade100
                        : order['status'] == 'notConfirmed'
                        ? Colors.red.shade900
                        : Colors.grey.shade100,
                    elevation: 2,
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
                                elevation: 1,
                                margin: const EdgeInsets.symmetric(vertical: 8),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                child: Padding(
                                  padding: const EdgeInsets.all(12.0),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              children: [
                                                Icon(Icons.person, color: Colors.blueGrey, size: 22),
                                                const SizedBox(width: 8),
                                                Text(
                                                  'بيانات المستخدم:',
                                                  style: TextStyle(fontFamily: 'JannaR', fontSize: 16, color: Theme.of(context).colorScheme.onPrimary),
                                                ),
                                              ],
                                            ),
                                            userData != null && userData['name'] != null
                                                ? Row(
                                                    children: [
                                                      Icon(Icons.badge, color: Colors.teal, size: 18),
                                                      const SizedBox(width: 4),
                                                      Text(
                                                        'الاسم: ${userData['name']}',
                                                        style: TextStyle(fontFamily: 'JannaR', fontSize: 15, color: Theme.of(context).colorScheme.onPrimary),
                                                      ),
                                                    ],
                                                  )
                                                : SizedBox.shrink(),
                                            userData != null && userData['phone'] != null
                                                ? Row(
                                                    children: [
                                                      Icon(Icons.phone, color: Colors.deepPurple, size: 18),
                                                      const SizedBox(width: 4),
                                                      Text(
                                                        'رقم الهاتف: ${userData['phone']}',
                                                        style: TextStyle(fontFamily: 'JannaR', fontSize: 15, color: Theme.of(context).colorScheme.onPrimary),
                                                      ),
                                                    ],
                                                  )
                                                : SizedBox.shrink(),
                                            userSnapshot.connectionState == ConnectionState.waiting
                                                ? const Padding(
                                                    padding: EdgeInsets.symmetric(vertical: 8.0),
                                                    child: Center(child: CircularProgressIndicator()),
                                                  )
                                                : SizedBox.shrink(),
                                          ],
                                        ),
                                      ),
                                      IconButton(
                                        icon: Icon(Icons.phone, color: Colors.deepPurple, size: 28),
                                        onPressed: () {
                                          final phoneNumber = userData!['phone'] ?? '';
                                          if (phoneNumber.isNotEmpty) {
                                            launch('tel:$phoneNumber');
                                          }
                                        },
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                          Divider(thickness: 1.2, color: Theme.of(context).colorScheme.surfaceVariant),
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
                          Divider(thickness: 1.2, color: Theme.of(context).colorScheme.surfaceVariant),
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
                          Divider(thickness: 1.2, color: Theme.of(context).colorScheme.surfaceVariant),
                          // الحالة
                          Row(
                            children: [
                              Icon(Icons.info, color: Theme.of(context).colorScheme.primary, size: 22),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'الحالة: ${order['status'] == 'pending_review'
                                      ? 'قيد المراجعة'
                                      : order['status'] == 'confirmed'
                                      ? 'تم تأكيد الدفع'
                                      : order['status'] == 'complete'
                                      ? 'تم تأكيد الشحن'
                                      : order['status'] == 'notConfirmed'
                                      ? '❌ خطأ في الدفع'
                                      : order['status'] == 'primitive'
                                      ? 'بدائي'
                                      /* FIRST20158 */
                                      : '-sdfs--'}',
                                  style: TextStyle(
                                    fontFamily: 'JannaR',
                                    fontWeight: FontWeight.bold,
                                    fontSize: 17,
                                    color: order['status'] == 'pending_review'
                                        ? Theme.of(context).colorScheme.tertiary
                                        : order['status'] == 'confirmed'
                                        ? Theme.of(context).colorScheme.primary
                                        : order['status'] == 'complete'
                                        ? Theme.of(context).colorScheme.secondary
                                        : order['status'] == 'notConfirmed'
                                        ? Theme.of(context).colorScheme.error
                                        : Theme.of(context).colorScheme.onSurface,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          Divider(thickness: 1.2, color: Theme.of(context).colorScheme.surfaceVariant),
                          // طريقة الدفع
                          order['paymentMethod'] != null
                              ? Padding(
                                  padding: const EdgeInsets.only(top: 6),
                                  child: Row(
                                    children: [
                                      Icon(Icons.payment, color: Theme.of(context).colorScheme.secondary, size: 22),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          'طريقة الدفع: ${order['paymentMethod']}',
                                          style: TextStyle(
                                            fontFamily: 'JannaR',
                                            fontWeight: FontWeight.bold,
                                            fontSize: 17,
                                            color: order['status'] == 'notConfirmed' ? Theme.of(context).colorScheme.onSurface : Theme.of(context).colorScheme.secondary,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                )
                              : Text(
                                  'طريقة الدفع مفقوده',
                                  style: TextStyle(fontFamily: 'JannaR', fontWeight: FontWeight.bold, fontSize: 17, color: Colors.black, fontStyle: FontStyle.italic),
                                ),
                          Divider(thickness: 1.2, color: Theme.of(context).colorScheme.surfaceVariant),
                          // تاريخ الإنشاء
                          order['createdAt'] != null
                              ? Padding(
                                  padding: const EdgeInsets.only(top: 6),
                                  child: Row(
                                    children: [
                                      Icon(Icons.calendar_today, color: Colors.teal, size: 22),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          'تاريخ الإنشاء: ${_formatDate(order['createdAt'])}',
                                          style: const TextStyle(fontFamily: 'JannaR', fontWeight: FontWeight.bold, fontSize: 18, color: Colors.teal),
                                        ),
                                      ),
                                    ],
                                  ),
                                )
                              : SizedBox.shrink(),
                          const SizedBox(height: 10),
                          order['confirmedAt'] != null
                              ? Padding(
                                  padding: const EdgeInsets.only(top: 6),
                                  child: Row(
                                    children: [
                                      Icon(Icons.calendar_today, color: Colors.teal, size: 22),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          'تاريخ ارسال الطلب: ${_formatDate(order['confirmedAt'])}',
                                          style: const TextStyle(fontFamily: 'JannaR', fontWeight: FontWeight.bold, fontSize: 18, color: Colors.teal),
                                        ),
                                      ),
                                    ],
                                  ),
                                )
                              : SizedBox.shrink(),
                          const SizedBox(height: 10),
                          Align(
                            alignment: Alignment.center,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                ElevatedButton.icon(
                                  icon: Icon(Icons.visibility, color: Colors.white, size: 2.2.h),
                                  label: Text(
                                    'اظهار التفاصيل',
                                    style: TextStyle(fontFamily: 'JannaR', color: Colors.white, fontSize: 2.1.h),
                                  ),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.primary,
                                    padding: EdgeInsets.symmetric(horizontal: 3.2.w, vertical: 1.2.h),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(1.5.w)),
                                    elevation: 2,
                                  ),
                                  onPressed: () async {
                                    Navigator.push(context, MaterialPageRoute(builder: (context) => AdminConfirming(orderId: orders[i].id)));
                                  },
                                ),
                                SizedBox(width: 2.2.w),
                                ElevatedButton.icon(
                                  icon: Icon(Icons.delete, color: Colors.white, size: 2.2.h),
                                  label: Text(
                                    'حذف',
                                    style: TextStyle(fontFamily: 'JannaR', color: Colors.white, fontSize: 2.1.h),
                                  ),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.red,
                                    padding: EdgeInsets.symmetric(horizontal: 2.2.w, vertical: 1.2.h),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(1.5.w)),
                                    elevation: 2,
                                  ),
                                  onPressed: () async {
                                    final confirm = await showDialog<bool>(
                                      context: context,
                                      builder: (context) => MediaQuery(
                                        data: MediaQuery.of(context).copyWith(textScaleFactor: .9),
                                        child: AlertDialog(
                                          title: Text(
                                            'تأكيد الحذف',
                                            style: TextStyle(fontFamily: 'JannaR', fontWeight: FontWeight.bold),
                                          ),
                                          content: Text('هل أنت متأكد أنك تريد حذف هذا الطلب؟', style: TextStyle(fontFamily: 'JannaR')),
                                          actions: [
                                            TextButton(
                                              onPressed: () => Navigator.of(context).pop(false),
                                              child: Text('إلغاء', style: TextStyle(fontFamily: 'JannaR')),
                                            ),
                                            TextButton(
                                              onPressed: () => Navigator.of(context).pop(true),
                                              child: Text(
                                                'حذف',
                                                style: TextStyle(fontFamily: 'JannaR', color: Colors.red),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    );
                                    if (confirm == true) {
                                      await FirebaseFirestore.instance.collection('orders').doc(orders[i].id).delete();
                                    }
                                  },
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
      ),
    );
  }

  String _formatDate(dynamic timestamp) {
    if (timestamp is Timestamp) {
      final dt = timestamp.toDate();
      return '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')} / ${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';
    }
    return timestamp.toString();
  }
}
