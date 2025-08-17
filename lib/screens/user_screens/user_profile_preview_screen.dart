
import 'package:cached_network_image/cached_network_image.dart';
import 'package:gateofgames/global/constarcts.dart';
import 'package:gateofgames/global/user_data.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:gateofgames/global/app_colors.dart';
import 'package:gateofgames/screens/user_screens/rate_products_screen.dart';
import 'package:gateofgames/widgets/showdate.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:flutter/services.dart';

class UserProfileReviewScreen extends StatefulWidget {
  const UserProfileReviewScreen({super.key});

  @override
  State<UserProfileReviewScreen> createState() => _UserProfileReviewScreenState();
}

class _UserProfileReviewScreenState extends State<UserProfileReviewScreen> {
  @override
  Widget build(BuildContext context) {
    final userData = UserData.data;
    final favList = userData?['favList'] as List? ?? [];
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    return MediaQuery(
      data: MediaQuery.of(context).copyWith(textScaleFactor: 1.0),
      child: Scaffold(
        backgroundColor: colorScheme.background,
        body: ResponsiveSizer(
          builder: (context, orientation, screenType) {
            Constarcts.myLoggingINS(orientation);
            Constarcts.myLoggingINS(screenType);
            return SingleChildScrollView(
              child: Column(
                children: [
                  Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(colors: [colorScheme.primary, colorScheme.background], begin: Alignment.topCenter, end: Alignment.bottomCenter),
                    ),
                    child: Padding(
                      padding: EdgeInsets.only(top: 24, left: 18, right: 18, bottom: 8),
                      child: Card(
                        elevation: 6,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                        margin: EdgeInsets.zero,
                        color: colorScheme.surface,
                        child: Padding(
                          padding: EdgeInsets.symmetric(vertical: 18, horizontal: 18),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  CircleAvatar(
                                    radius: 48,
                                    backgroundColor: colorScheme.surfaceVariant,
                                    backgroundImage: userData?['profile'] != null ? null : null,
                                    child: userData?['profile'] != null
                                        ? ClipOval(
                                            child: CachedNetworkImage(
                                              imageUrl: userData!['profile'],
                                              width: 96,
                                              height: 96,
                                              fit: BoxFit.cover,
                                              placeholder: (context, url) => CircularProgressIndicator(),
                                              errorWidget: (context, url, error) => Icon(Icons.person, size: 48, color: colorScheme.primary),
                                            ),
                                          )
                                        : Icon(Icons.person, size: 48, color: colorScheme.primary),
                                  ),
                                  SizedBox(width: 24),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          userData?['name'] ?? '---',
                                          style: TextStyle(fontFamily: 'JannaR', fontWeight: FontWeight.w900, fontSize: 24, color: colorScheme.onSurface),
                                        ),
                                        SizedBox(height: 6),
                                        Text(
                                          userData?['phone'] ?? '---',
                                          textDirection: TextDirection.ltr,
                                          style: TextStyle(fontFamily: 'JannaR', fontSize: 14, color: colorScheme.onSurface.withOpacity(0.7)),
                                        ),
                                        if (userData != null && userData['inviteCode'] != null && userData['inviteCode'].toString().isNotEmpty)
                                          Padding(
                                            padding: EdgeInsets.only(top: 4.0, bottom: 2.0),
                                            child: ElevatedButton.icon(
                                              key: Constarcts.keyBottominviteCode,
                                              style: ElevatedButton.styleFrom(
                                                backgroundColor: colorScheme.primary.withOpacity(0.08),
                                                foregroundColor: colorScheme.primary,
                                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                                elevation: 0,
                                                padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                              ),
                                              icon: Icon(Icons.card_giftcard, color: colorScheme.primary, size: 18),
                                              label: Text(
                                                'عرض كود الدعوة',
                                                style: TextStyle(fontFamily: 'JannaR', fontWeight: FontWeight.bold, fontSize: 14, color: colorScheme.primary),
                                              ),
                                              onPressed: () {
                                                showModalBottomSheet(
                                                  context: context,
                                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
                                                  builder: (ctx) {
                                                    return MediaQuery(
                                                      data: MediaQuery.of(context).copyWith(textScaleFactor: 1.0),
                                                      child: Container(
                                                        width: double.infinity,
                                                        padding: EdgeInsets.all(24.0),
                                                        child: Column(
                                                          mainAxisSize: MainAxisSize.min,
                                                          crossAxisAlignment: CrossAxisAlignment.center,
                                                          children: [
                                                            Icon(Icons.card_giftcard, color: colorScheme.primary, size: 36),
                                                            SizedBox(height: 12),
                                                            Text(
                                                              'كود الدعوة الخاص بك',
                                                              style: TextStyle(fontFamily: 'JannaR', fontWeight: FontWeight.bold, fontSize: 18, color: colorScheme.primary),
                                                            ),
                                                            SizedBox(height: 16),
                                                            Container(
                                                              padding: EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                                                              decoration: BoxDecoration(
                                                                color: colorScheme.surfaceVariant,
                                                                borderRadius: BorderRadius.circular(12),
                                                                border: Border.all(color: colorScheme.primary.withOpacity(0.2)),
                                                              ),
                                                              child: Row(
                                                                mainAxisSize: MainAxisSize.min,
                                                                children: [
                                                                  SelectableText(
                                                                    userData['inviteCode'],
                                                                    style: TextStyle(fontFamily: 'JannaR', fontSize: 20, color: colorScheme.onSurface, fontWeight: FontWeight.bold, letterSpacing: 2),
                                                                  ),
                                                                  SizedBox(width: 10),
                                                                  IconButton(
                                                                    icon: Icon(Icons.copy, color: colorScheme.primary),
                                                                    tooltip: 'نسخ',
                                                                    onPressed: () {
                                                                      Clipboard.setData(ClipboardData(text: userData['inviteCode']));
                                                                      Navigator.pop(ctx);
                                                                      ScaffoldMessenger.of(context).showSnackBar(
                                                                        SnackBar(
                                                                          content: Text('تم نسخ كود الدعوة!', style: TextStyle(fontFamily: 'JannaR')),
                                                                        ),
                                                                      );
                                                                    },
                                                                  ),
                                                                ],
                                                              ),
                                                            ),
                                                            SizedBox(height: 18),
                                                            Text(
                                                              'يمكنك مشاركة هذا الكود مع أصدقائك لدعوتهم للتطبيق',
                                                              style: TextStyle(fontFamily: 'JannaR', fontSize: 14, color: colorScheme.onSurface.withOpacity(0.7)),
                                                            ),
                                                            SizedBox(height: 8),
                                                          ],
                                                        ),
                                                      ),
                                                    );
                                                  },
                                                );
                                              },
                                            ),
                                          ),
                                        SizedBox(height: 10),
                                        ElevatedButton(
                                          onPressed: () => showEditProfileSheet(context, setState),
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: colorScheme.background,
                                            foregroundColor: colorScheme.primary,
                                            side: BorderSide(color: colorScheme.primary, width: 1.2),
                                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                            padding: EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                                            elevation: 0,
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Icon(Icons.edit, size: 18),
                                              SizedBox(width: 6),
                                              Expanded(
                                                child: Text(
                                                  'تعديل الملف الشخصي',
                                                  maxLines: 10,

                                                  overflow: TextOverflow.ellipsis,
                                                  style: TextStyle(fontFamily: 'JannaR', fontWeight: FontWeight.bold),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: 16),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                children: [
                                  _profileStatWithIcon({'icon': Icons.shopping_cart_outlined, 'color': AppColors.primary}, 'الطلبات', userData?['ordersCount']?.toString() ?? '--'),
                                  Container(width: 1, height: 32, color: colorScheme.outline.withOpacity(0.3)),
                                  _profileStatWithIcon({'icon': Icons.favorite, 'color': AppColors.red}, 'المفضلة', favList.length.toString()),
                                  Container(width: 1, height: 32, color: colorScheme.outline.withOpacity(0.3)),
                                  SizedBox(
                                    key: Constarcts.keyBottomCoins,
                                    child: _profileStatWithIcon({'icon': Icons.monetization_on_outlined, 'color': AppColors.coins}, 'عملاتي', userData?['coins']?.toString() ?? '--'),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  /*   Padding(
                  padding:   EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                  child: Card(
                    elevation: 2,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                    child: Padding(
                      padding:   EdgeInsets.symmetric(vertical: 14, horizontal: 8),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          _profileStat('الطلبات', userData?['ordersCount']?.toString() ?? '--'),
                          Container(width: 1, height: 32, color: Colors.grey[300]),
                          _profileStat('المفضلة', favList.length.toString()),
                          Container(width: 1, height: 32, color: Colors.grey[300]),
                          _profileStat('آخر ظهور', userData?['lastSeen'] != null ? _formatDate(userData!['lastSeen']) : '--'),
                        ],
                      ),
                    ),
                  ),
                */
                  // Requests (Orders) section
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Divider(thickness: 1.1, color: Color(0xFFE0E0E0)),
                        Align(
                          alignment: Alignment.centerRight,
                          child: Text(
                            'طلباتك الأخيرة',
                            style: TextStyle(fontFamily: 'JannaR', fontWeight: FontWeight.bold, fontSize: 20, color: AppColors.primary),
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(
                    // height: 180,
                    child: StreamBuilder<QuerySnapshot>(
                      stream: FirebaseFirestore.instance.collection('orders').where('userPhone', isEqualTo: userData?['phone']).orderBy('createdAt', descending: true).snapshots(),
                      builder: (context, snapshot) {
                        if (snapshot.connectionState == ConnectionState.waiting) {
                          return ListView.separated(
                            scrollDirection: Axis.vertical,
                            itemCount: 3,
                            shrinkWrap: true,
                            physics: ScrollPhysics(),
                            separatorBuilder: (context, i) => SizedBox(height: 10),
                            itemBuilder: (context, i) => Card(
                              elevation: 1,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                              child: Container(width: 160, height: 160, color: Theme.of(context).colorScheme.background),
                            ),
                          );
                        }
                        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                          return Center(
                            child: Text('لا توجد طلبات لك حالياً', style: TextStyle(fontSize: 16, color: colorScheme.onPrimary)),
                          );
                        }
                        final orders = snapshot.data!.docs.toList();
                        return ListView.separated(
                          scrollDirection: Axis.vertical,
                          itemCount: orders.length,
                          shrinkWrap: true,
                          physics: ScrollPhysics(),
                          separatorBuilder: (context, i) => SizedBox(height: 10),
                          itemBuilder: (context, i) {
                            final order = orders[i].data() as Map<String, dynamic>;
                            final products = order['products'] ?? [];
                            final firstProduct = products.isNotEmpty ? products[0] : null;
                            return FutureBuilder<DocumentSnapshot>(
                              future: firstProduct != null ? FirebaseFirestore.instance.collection('products').doc(firstProduct['productId']).get() : null,
                              builder: (context, productSnapshot) {
                                final productData = productSnapshot.data?.data() as Map<String, dynamic>?;
                                String? imageUrl = productData?['imageUrl'];
                                String productName = productData?['name'] ?? '---';
                                String statusText = order['status'] == 'pending_review'
                                    ? 'قيد المراجعة'
                                    : order['status'] == 'confirmed'
                                    ? 'تم تأكيد الدفع'
                                    : order['status'] == 'complete'
                                    ? 'تم تأكيد الشحن'
                                    : '---';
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
                                                      if (order['isService'] && order['results'] != null)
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
                                      child: Card(
                                        elevation: 2,
                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                        child: Container(
                                          width: 160,
                                          padding: EdgeInsets.all(12),
                                          decoration: BoxDecoration(
                                            color: colorScheme.background,
                                            borderRadius: BorderRadius.circular(16),
                                            border: Border.all(color: chipColor.withOpacity(0.6), width: 1.5),
                                            boxShadow: [BoxShadow(color: chipColor.withOpacity(0.18), blurRadius: 8, offset: Offset(0, 3))],
                                          ),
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
                                                Icon(Icons.access_time, size: 16, color: Colors.black45),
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
                                            contentPadding: EdgeInsets.zero,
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

                                                          /* 




Gathered your logo (G.O.G Gate of Games).
Downloaded high-quality official images for the games you listed:
PUBG, FC Sports, COD Mobile, eFootball, Valorant, Free Fire, Genshin Impact, Zooba, Honor of Kings.
Downloaded official icons for Netflix and Spotify.
Define the Color Palette & Style
Selected a gaming-themed palette: dark background (black/purple gradient), neon blue and violet highlights.
Chose bold, modern Arabic font for headlines (readable and attention-grabbing).
Set Up the Layout
Placed the logo at the top center.
Created a large headline section with the Arabic text:
"شحن جواهر و اشتراكات مدفوعة في ثواني"
ensuring correct spelling and spacing.
Added a subtext for the discount:
"خصم 20٪ لأول 100 عميل" (with the % symbol close to the number).
Add Game & Service Images
Arranged the game covers/icons in a neat grid under the text.
Placed Netflix and Spotify logos next to the games to show variety in services.
Ensured all images have the same style (consistent lighting and size).
Apply Graphic Effects
Added glow effects around the headline and icons to match the gaming theme.
Used soft drop shadows for the text and logo for better readability.
Final Checks
Verified Arabic spelling and grammar (no typos).
Exported in high-resolution PNG for posting.

Gathered your logo (G.O.G Gate of Games).
Downloaded high-quality official images for the games you listed:
PUBG, FC Sports, COD Mobile, eFootball, Valorant, Free Fire, Genshin Impact, Zooba, Honor of Kings.
Downloaded official icons for Netflix and Spotify.
Define the Color Palette & Style
Selected a gaming-themed palette: dark background (black/purple gradient), neon blue and violet highlights.
Chose bold, modern Arabic font for headlines (readable and attention-grabbing).
Set Up the Layout
Placed the logo at the top center.
Created a large headline section with the Arabic text:
"شحن جواهر و اشتراكات مدفوعة في ثواني"
ensuring correct spelling and spacing.
Added a subtext for the discount:
"خصم 20٪ لأول 100 عميل" (with the % symbol close to the number).
Add Game & Service Images
Arranged the game covers/icons in a neat grid under the text.
Placed Netflix and Spotify logos next to the games to show variety in services.
Ensured all images have the same style (consistent lighting and size)

 */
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
                  SizedBox(height: 24),
                  // ...existing code for other sections...
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _profileStatWithIcon(Map<String, dynamic> iconM, String label, String value) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    return Column(
      children: [
        Row(
          children: [
            Icon(iconM['icon'], color: iconM['color'], size: 22),
            SizedBox(width: 6),
            Text(
              value,
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: colorScheme.onSurface, fontFamily: 'JannaR'),
            ),
          ],
        ),
        SizedBox(height: 2),
        Text(
          label,
          style: TextStyle(fontSize: 13, color: colorScheme.onSurface.withOpacity(0.7), fontFamily: 'JannaR'),
        ),
      ],
    );
  }

  // Helper for toggling favorite
}

void showEditProfileSheet(BuildContext context, void Function(void Function()) parentSetState) async {
  final colorScheme = Theme.of(context).colorScheme;
  final userData = UserData.data;
  TextEditingController nameController = TextEditingController(text: userData?['name'] ?? '');
  DateTime? birthday = userData?['birthday'] is Timestamp ? (userData!['birthday'] as Timestamp).toDate() : null;
  String? imageUrl = userData?['profile'];
  bool isLoading = false;
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: colorScheme.surface,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
    builder: (ctx) {
      return WillPopScope(
        onWillPop: () async => (!isLoading),
        child: StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom, left: 18, right: 18, top: 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Stack(
                    alignment: Alignment.bottomRight,
                    children: [
                      CircleAvatar(
                        radius: 44,
                        backgroundColor: colorScheme.surfaceVariant,
                        child: (imageUrl?.isNotEmpty == true)
                            ? !isLoading
                                  ? ClipOval(
                                      child: CachedNetworkImage(
                                        imageUrl: imageUrl!,
                                        width: 88,
                                        height: 88,
                                        fit: BoxFit.cover,
                                        placeholder: (context, url) => CircularProgressIndicator(),
                                        errorWidget: (context, url, error) => Icon(Icons.person, size: 44, color: colorScheme.primary),
                                      ),
                                    )
                                  : CircularProgressIndicator()
                            : Icon(Icons.person, size: 44, color: colorScheme.primary),
                      ),
                      Positioned(
                        right: 0,
                        bottom: 0,
                        child: IconButton(
                          icon: Icon(Icons.camera_alt, color: colorScheme.primary),
                          tooltip: 'تغيير الصورة',
                          onPressed: () async {
                            final picker = await ImagePicker().pickImage(source: ImageSource.gallery, imageQuality: 70);
                            if (picker != null) {
                              setModalState(() => isLoading = true);
                              try {
                                final phone = userData?['phone'];
                                final storageRef = FirebaseStorage.instance.ref().child('profiles/$phone.jpg');
                                await storageRef.putData(await picker.readAsBytes());
                                final downloadUrl = await storageRef.getDownloadURL();
                                imageUrl = downloadUrl;
                                final ref = FirebaseFirestore.instance.collection('users').doc(phone);
                                await ref.update({'profile': imageUrl});
                              } catch (e) {
                                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('حدث خطأ أثناء رفع الصورة')));
                              }
                              setModalState(() => isLoading = false);
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 18),
                  TextField(
                    controller: nameController,
                    decoration: InputDecoration(
                      labelText: 'الاسم',
                      labelStyle: TextStyle(fontFamily: 'JannaR', fontSize: 16, color: colorScheme.onSurface.withOpacity(0.7)),
                      suffixStyle: TextStyle(fontFamily: 'JannaR', fontSize: 16, color: colorScheme.onSurface.withOpacity(0.7)),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      filled: true,
                      fillColor: colorScheme.surfaceVariant,
                    ),
                    style: TextStyle(fontFamily: 'JannaR', fontSize: 16, color: colorScheme.onSurface),
                  ),
                  SizedBox(height: 18),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          birthday != null ? 'تاريخ الميلاد: ${birthday!.year}/${birthday!.month}/${birthday!.day}' : 'تاريخ الميلاد غير محدد',
                          style: TextStyle(fontFamily: 'JannaR', fontSize: 15, color: colorScheme.onSurface),
                        ),
                      ),
                      TextButton(
                        child: Text(
                          'اختيار تاريخ',
                          style: TextStyle(fontFamily: 'JannaR', color: colorScheme.primary, fontSize: 16),
                        ),
                        onPressed: () async {
                          final picked = await showDatePicker(
                            context: context,
                            initialDate: birthday ?? DateTime(2000, 1, 1),
                            firstDate: DateTime(1950),
                            lastDate: DateTime.now(),
                            builder: (context, child) {
                              return Theme(
                                data: Theme.of(context).copyWith(colorScheme: colorScheme, dialogBackgroundColor: colorScheme.surface),
                                child: child!,
                              );
                            },
                          );
                          if (picked != null) {
                            setModalState(() => birthday = picked);
                          }
                        },
                      ),
                    ],
                  ),
                  SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      icon: Icon(Icons.save, color: colorScheme.onPrimary),
                      label: Text(
                        'حفظ التعديلات',
                        style: TextStyle(fontFamily: 'JannaR', color: colorScheme.onPrimary, fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: colorScheme.primary,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        padding: EdgeInsets.symmetric(vertical: 14),
                      ),
                      onPressed: isLoading
                          ? null
                          : () async {
                              await UserData.updateUser(userData?['phone'], {'name': nameController.text, 'birthday': birthday != null ? Timestamp.fromDate(birthday!) : null, 'profile': imageUrl});
                              await UserData.fetchUser(userData?['phone']);
                              parentSetState(() {});
                              Navigator.pop(context);
                            },
                    ),
                  ),
                  SizedBox(height: 12),
                ],
              ),
            );
          },
        ),
      );
    },
  );
}
