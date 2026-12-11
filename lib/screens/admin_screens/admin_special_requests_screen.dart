import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:gateofgames/global/app_colors.dart';
import 'package:gateofgames/global/app_data.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:url_launcher/url_launcher.dart';

class AdminSpecialRequestsScreen extends StatefulWidget {
  const AdminSpecialRequestsScreen({super.key});

  @override
  State<AdminSpecialRequestsScreen> createState() => _AdminSpecialRequestsScreenState();
}

class _AdminSpecialRequestsScreenState extends State<AdminSpecialRequestsScreen> {
  var payment = 0;
  @override
  Widget build(BuildContext context) {
    return MediaQuery(
      data: MediaQuery.of(context).copyWith(textScaleFactor: .9),
      child: Scaffold(
        backgroundColor: Theme.of(context).colorScheme.background,
        appBar: AppBar(
          //forceMaterialTransparency: true,
          //excludeHeaderSemantics: true,
          title: const Text(
            "طلبات خاصة",
            style: TextStyle(fontFamily: 'JannaR', fontWeight: FontWeight.bold, fontSize: 20, color: Colors.white),
          ),
          backgroundColor: Theme.of(context).colorScheme.secondary,
          elevation: 4,
          shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(bottom: Radius.circular(18))),
          centerTitle: true,
        ),
        body: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(colors: [Colors.deepPurple.shade50, Colors.white], begin: Alignment.topLeft, end: Alignment.bottomRight),
          ),
          child: StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance.collection('special_requests').orderBy('createdAt', descending: true).snapshots(),
            builder: (context, snapshot) {
              if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
              final requests = snapshot.data!.docs;
              if (requests.isEmpty) {
                return Center(
                  child: Text(
                    'لا توجد طلبات خاصة بعد',
                    style: TextStyle(fontFamily: 'JannaR', fontSize: 18, color: Colors.deepPurple),
                  ),
                );
              }
              /*return ListView.builder(
                itemCount: requests.length,
                itemBuilder: (BuildContext context, int index) {
                  return ListTile(
                    title: Text(requests[index]['userPhone'] ?? ''),
                    subtitle: Text(
                      requests[index]['imageUrl'] ?? '',
                      style: TextStyle(fontFamily: 'JannaR', fontSize: 16, color: Colors.deepPurple),
                    ),
                  );
                },
              );
              */ // تجميع الطلبات حسب الحالة
              final Map<String, List<QueryDocumentSnapshot>> grouped = {};
              for (var doc in requests) {
                final status = (doc['status'] ?? 'pending') as String;
                grouped.putIfAbsent(status, () => []).add(doc);
              }
              final statusOrder = ['pending', 'waiting_payment', 'paid', 'complete', 'rejected', 'primitive'];
              final statusTitles = {'pending': 'قيد المراجعة', 'waiting_payment': 'بانتظار الدفع', 'paid': 'مدفوع', 'complete': 'مكتمل', 'rejected': 'مرفوض', 'primitive': 'بدائي'};
              final statusIcons = {'pending': Icons.hourglass_top, 'waiting_payment': Icons.payments, 'paid': Icons.verified, 'complete': Icons.check_circle, 'rejected': Icons.cancel, 'primitive': Icons.access_time};
              final statusColors = {'pending': Colors.orange, 'waiting_payment': Colors.blue, 'paid': Colors.teal, 'complete': Colors.green, 'rejected': Colors.red, 'primitive': Colors.grey};
              return ListView(
                padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
                children: [
                  for (final status in statusOrder)
                    if (grouped[status]?.isNotEmpty ?? false)
                      ExpansionTile(
                        //  initiallyExpanded: status == 'pending',
                        leading: CircleAvatar(
                          backgroundColor: statusColors[status],
                          child: Icon(statusIcons[status], color: Colors.white),
                        ),
                        title: Row(
                          children: [
                            Text(
                              statusTitles[status] ?? status,
                              style: const TextStyle(fontFamily: 'JannaR', fontWeight: FontWeight.bold, fontSize: 17),
                            ),
                            const SizedBox(width: 10),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                              decoration: BoxDecoration(color: statusColors[status], borderRadius: BorderRadius.circular(12)),
                              child: Text(
                                '${grouped[status]!.length}',
                                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                              ),
                            ),
                          ],
                        ),
                        children: [
                          ...grouped[status]!.map((doc) {
                            final data = doc.data() as Map<String, dynamic>;
                            return Card(
                              color: statusColors[status]!.withOpacity(0.4),
                              elevation: 5,
                              margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                              child: Padding(
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // بيانات المستخدم
                                    FutureBuilder<DocumentSnapshot>(
                                      future: data['userPhone'] != null && data['userPhone'].toString().isNotEmpty ? FirebaseFirestore.instance.collection('users').doc(data['userPhone']).get() : Future.value(null),
                                      builder: (context, userSnapshot) {
                                        if (userSnapshot.connectionState == ConnectionState.waiting) {
                                          return const Padding(
                                            padding: EdgeInsets.symmetric(vertical: 12),
                                            child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
                                          );
                                        }
                                        final userData = userSnapshot.data?.data() as Map<String, dynamic>?;
                                        return Card(
                                          elevation: 0,
                                          color: Colors.deepPurple.shade50,
                                          margin: const EdgeInsets.symmetric(vertical: 8),
                                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                          child: Padding(
                                            padding: const EdgeInsets.all(12.0),
                                            child: Row(
                                              children: [
                                                if (userData != null && userData['profile'] != null && userData['profile'].toString().isNotEmpty)
                                                  CircleAvatar(backgroundImage: CachedNetworkImageProvider(userData['profile']), radius: 22)
                                                else
                                                  CircleAvatar(
                                                    backgroundColor: Colors.deepPurple[100],
                                                    radius: 22,
                                                    child: Icon(Icons.person, color: Colors.deepPurple, size: 22),
                                                  ),
                                                const SizedBox(width: 12),
                                                Expanded(
                                                  child: Column(
                                                    crossAxisAlignment: CrossAxisAlignment.start,
                                                    children: [
                                                      Text(
                                                        userData != null && userData['name'] != null ? userData['name'] : 'اسم غير متوفر',
                                                        style: const TextStyle(fontFamily: 'JannaR', fontWeight: FontWeight.bold, fontSize: 16, color: Colors.deepPurple),
                                                      ),
                                                      const SizedBox(height: 2),
                                                      Row(
                                                        children: [
                                                          Icon(Icons.phone, color: Colors.grey[700], size: 16),
                                                          const SizedBox(width: 4),
                                                          Text(
                                                            userData != null && userData['phone'] != null ? userData['phone'] : (data['userPhone'] ?? ''),
                                                            style: TextStyle(fontFamily: 'JannaR', fontSize: 14, color: Colors.grey[700]),
                                                          ),
                                                        ],
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                                if ((userData != null && userData['phone'] != null && userData['phone'].toString().isNotEmpty) || (data['userPhone'] != null && data['userPhone'].toString().isNotEmpty))
                                                  IconButton(
                                                    icon: const Icon(Icons.phone, color: Colors.deepPurple, size: 28),
                                                    tooltip: 'اتصال',
                                                    onPressed: () {
                                                      final phoneNumber = userData != null && userData['phone'] != null && userData['phone'].toString().isNotEmpty ? userData['phone'] : data['userPhone'] ?? '';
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

                                    // رقم الطلب وتاريخ الإنشاء
                                    Row(
                                      children: [
                                        Icon(statusIcons[status], color: statusColors[status], size: 22),
                                        const SizedBox(width: 8),
                                        Text(
                                          'رقم الطلب: ',
                                          style: TextStyle(fontFamily: 'JannaR', fontWeight: FontWeight.bold),
                                        ),
                                        Text(
                                          doc.id.substring(0, 6),
                                          style: TextStyle(fontFamily: 'JannaR', color: Colors.grey[700]),
                                        ),
                                        const Spacer(),
                                        Icon(Icons.access_time, color: Colors.grey, size: 18),
                                        const SizedBox(width: 3),
                                        Text(
                                          data['createdAt'] != null && data['createdAt'] is Timestamp ? _formatDate(data['createdAt']) : '',
                                          style: TextStyle(fontFamily: 'JannaR', color: Colors.grey[700], fontSize: 13),
                                        ),
                                        IconButton(
                                          icon: const Icon(Icons.delete, color: Colors.red),
                                          tooltip: 'حذف',
                                          onPressed: () async {
                                            final confirm = await showDialog<bool>(
                                              context: context,
                                              builder: (context) => MediaQuery(
                                                data: MediaQuery.of(context).copyWith(textScaleFactor: .9),
                                                child: AlertDialog(
                                                  title: const Text(
                                                    'تأكيد الحذف',
                                                    style: TextStyle(fontFamily: 'JannaR', fontWeight: FontWeight.bold),
                                                  ),
                                                  content: const Text('هل أنت متأكد أنك تريد حذف هذا الطلب؟', style: TextStyle(fontFamily: 'JannaR')),
                                                  actions: [
                                                    TextButton(
                                                      onPressed: () => Navigator.of(context).pop(false),
                                                      child: const Text('إلغاء', style: TextStyle(fontFamily: 'JannaR')),
                                                    ),
                                                    TextButton(
                                                      onPressed: () => Navigator.of(context).pop(true),
                                                      child: const Text(
                                                        'حذف',
                                                        style: TextStyle(fontFamily: 'JannaR', color: Colors.red),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            );
                                            if (confirm == true) {
                                              await FirebaseFirestore.instance.collection('special_requests').doc(doc.id).delete();
                                            }
                                          },
                                        ),
                                      ],
                                    ),
                                    const Divider(height: 18, thickness: 1),
                                    Row(
                                      children: [
                                        Icon(Icons.local_offer, color: Colors.amber, size: 22),
                                        const SizedBox(width: 6),
                                        Text(
                                          'اسم العرض: ',
                                          style: TextStyle(fontFamily: 'JannaR', fontWeight: FontWeight.bold),
                                        ),
                                        Expanded(
                                          child: Text(
                                            data['offerName'] ?? '',
                                            style: const TextStyle(fontFamily: 'JannaR', fontSize: 16, color: Colors.deepPurple),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 6),
                                    Row(
                                      children: [
                                        Icon(Icons.info_outline, color: Colors.blueGrey, size: 20),
                                        const SizedBox(width: 6),
                                        Text(
                                          'الحالة: ',
                                          style: TextStyle(fontFamily: 'JannaR', fontWeight: FontWeight.bold),
                                        ),
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                          decoration: BoxDecoration(color: statusColors[status], borderRadius: BorderRadius.circular(8)),
                                          child: Text(
                                            statusTitles[status] ?? status,
                                            style: const TextStyle(fontFamily: 'JannaR', color: Colors.white, fontWeight: FontWeight.bold),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      'الوصف:',
                                      style: TextStyle(fontFamily: 'JannaR', fontWeight: FontWeight.bold),
                                    ),
                                    Container(
                                      width: double.infinity,
                                      margin: const EdgeInsets.symmetric(vertical: 4),
                                      padding: const EdgeInsets.all(10),
                                      decoration: BoxDecoration(color: Colors.deepPurple.shade50, borderRadius: BorderRadius.circular(8)),
                                      child: Text(data['details'] ?? '', style: const TextStyle(fontFamily: 'JannaR', fontSize: 15)),
                                    ),
                                    const SizedBox(height: 8),
                                    if (data['imageUrl'] != null)
                                      GestureDetector(
                                        onTap: () {
                                          showDialog(
                                            context: context,
                                            builder: (context) {
                                              return MediaQuery(
                                                data: MediaQuery.of(context).copyWith(textScaleFactor: .9),
                                                child: Dialog(
                                                  backgroundColor: Colors.transparent,
                                                  child: InteractiveViewer(
                                                    child: ClipRRect(
                                                      borderRadius: BorderRadius.circular(16),
                                                      child: CachedNetworkImage(
                                                        imageUrl: data['imageUrl'],
                                                        fit: BoxFit.contain,
                                                        placeholder: (context, url) => Container(
                                                          height: 300,
                                                          width: 300,
                                                          color: Colors.grey[200],
                                                          child: const Center(child: CircularProgressIndicator()),
                                                        ),
                                                        errorWidget: (context, url, error) => Container(
                                                          height: 300,
                                                          width: 300,
                                                          color: Colors.grey[200],
                                                          child: const Icon(Icons.error, color: Colors.red),
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                              );
                                            },
                                          );
                                        },
                                        child: ClipRRect(
                                          borderRadius: BorderRadius.circular(16),
                                          child: CachedNetworkImage(
                                            imageUrl: data['imageUrl'],
                                            fit: BoxFit.contain,
                                            height: 200,
                                            placeholder: (context, url) => Container(
                                              height: 100,
                                              width: 100,
                                              color: Colors.grey[200],
                                              child: const Center(child: CircularProgressIndicator()),
                                            ),
                                            errorWidget: (context, url, error) => Container(
                                              height: 300,
                                              width: 300,
                                              color: Colors.grey[200],
                                              child: const Icon(Icons.error, color: Colors.red),
                                            ),
                                          ),
                                        ),
                                      ),
                                    if (data['imageUrl'] == null)
                                      Row(
                                        children: [
                                          const Icon(Icons.image_not_supported, color: Colors.grey, size: 22),
                                          const SizedBox(width: 6),
                                          const Text(
                                            'لا يوجد صورة',
                                            style: TextStyle(fontFamily: 'JannaR', color: Colors.grey),
                                          ),
                                        ],
                                      ),
                                    const SizedBox(height: 12),
                                    // تغيير الحالة
                                    Row(
                                      children: [
                                        const Icon(Icons.edit, color: Colors.deepPurple, size: 20),
                                        const SizedBox(width: 8),
                                        const Text(
                                          'تغيير الحالة:',
                                          style: TextStyle(fontFamily: 'JannaR', fontWeight: FontWeight.bold),
                                        ),
                                        const SizedBox(width: 8),
                                        DropdownButton<String>(
                                          value: data['status'],
                                          items: [
                                            DropdownMenuItem(
                                              value: 'pending',
                                              child: Text('قيد المراجعة', style: TextStyle(fontFamily: 'JannaR')),
                                            ),
                                            DropdownMenuItem(
                                              value: 'rejected',
                                              child: Text('مرفوض', style: TextStyle(fontFamily: 'JannaR')),
                                            ),
                                            DropdownMenuItem(
                                              value: 'waiting_payment',
                                              child: Text('بانتظار الدفع', style: TextStyle(fontFamily: 'JannaR')),
                                            ),
                                            DropdownMenuItem(
                                              value: 'paid',
                                              child: Text('مدفوع', style: TextStyle(fontFamily: 'JannaR')),
                                            ),
                                            DropdownMenuItem(
                                              value: 'complete',
                                              child: Text('مكتمل', style: TextStyle(fontFamily: 'JannaR')),
                                            ),
                                          ],
                                          onChanged: (newStatus) {
                                            if (newStatus != null) {
                                              FirebaseFirestore.instance.collection('special_requests').doc(doc.id).update({'status': newStatus});
                                            }
                                          },
                                        ),
                                      ],
                                    ),
                                    // بيانات المستخدم وتاريخ الإنشاء
                                    Row(
                                      children: [
                                        Icon(Icons.access_time, color: Colors.grey, size: 18),
                                        const SizedBox(width: 3),
                                        Text(
                                          data['createdAt'] != null && data['createdAt'] is Timestamp ? _formatDate(data['createdAt']) : '',
                                          style: TextStyle(fontFamily: 'JannaR', color: Colors.grey[700], fontSize: 13),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 8),
                                    // ...يمكنك إضافة المزيد من الحقول أو الأزرار هنا حسب الحاجة...
                                  ],
                                ),
                              ),
                            );
                          }).toList(),
                        ],
                      ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  String _lastStatus = '';

  void _handleFocus(String status) {
    if (status == 'paid' && _lastStatus != 'paid') {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _costPriceFocusNode.requestFocus();
      });
    }
    _lastStatus = status;
  }

  final TextEditingController _costPriceController = TextEditingController();
  final FocusNode _costPriceFocusNode = FocusNode();
  Widget _buildCostPriceInputRow(Map<String, dynamic> order, String specialRequestId, pho) {
    _handleFocus(order['status'] ?? '');
    return Align(
      alignment: Alignment.center,
      child: Row(
        children: [
          Expanded(
            child: TextField(
              onChanged: (value) => setState(() {}),
              controller: _costPriceController,
              focusNode: _costPriceFocusNode,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                hintStyle: TextStyle(fontFamily: 'JannaR', fontSize: 14, color: Colors.black54),
                hintText: 'إدخال اجمالي التكلفة لكل المنتجات',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              ),
              minLines: 1,
              maxLines: 3,
            ),
          ),
          SizedBox(width: 12),
          if (_costPriceController.text.isNotEmpty)
            ElevatedButton.icon(
              icon: const Icon(Icons.check, color: Colors.white),
              label: const Text(
                'تأكيد الشحن',
                style: TextStyle(fontFamily: 'JannaR', color: Colors.white, fontSize: 16),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: () async {
                final costPrice = double.tryParse(_costPriceController.text) ?? 0.65;
                await FirebaseFirestore.instance.collection('special_requests').doc(specialRequestId).update({'costPrice': costPrice, 'status': 'complete'});
                setState(() {
                  _costPriceController.clear();
                  _costPriceFocusNode.unfocus();
                  UserData.updateUser(pho, {'hasSpecialOrder': false, 'specialOrderId': '', 'specialOrderStatus': 'completed'});
                  _lastStatus = '';
                });
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم تأكيد الشحن وتحديث التكلفة'), backgroundColor: Colors.green));
                Navigator.pop(context);
              },
            ),
        ],
      ),
    );
  }

  String _formatDate(Timestamp ts) {
    final dt = ts.toDate();
    return '${dt.day}/${dt.month}/${dt.year} - ${dt.hour}:${dt.minute.toString().padLeft(2, '0')}';
  }
}

class _TransferImageExpansionTile extends StatefulWidget {
  final String imageUrl;
  const _TransferImageExpansionTile({required this.imageUrl});

  @override
  State<_TransferImageExpansionTile> createState() => _TransferImageExpansionTileState();
}

class _TransferImageExpansionTileState extends State<_TransferImageExpansionTile> {
  final FocusNode _focusNode = FocusNode();

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ExpansionTile(
      title: Text(
        'صورة التحويل',
        style: TextStyle(fontFamily: 'JannaR', fontWeight: FontWeight.bold, fontSize: 16, color: Colors.black),
      ),
      leading: Icon(Icons.image, color: Colors.teal),
      onExpansionChanged: (expanded) {
        if (expanded) {
          Future.delayed(const Duration(milliseconds: 200), () {
            if (mounted) _focusNode.requestFocus();
          });
        }
      },
      children: [
        SizedBox(
          height: 300,
          child: GestureDetector(
            onTap: () {
              showDialog(
                context: context,
                builder: (context) => MediaQuery(
                  data: MediaQuery.of(context).copyWith(textScaleFactor: .9),
                  child: Dialog(
                    backgroundColor: Colors.transparent,
                    child: InteractiveViewer(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: CachedNetworkImage(
                          imageUrl: widget.imageUrl,
                          fit: BoxFit.contain,
                          placeholder: (context, url) => Container(
                            height: 300,
                            width: 300,
                            color: Colors.grey[200],
                            child: const Center(child: CircularProgressIndicator()),
                          ),
                          errorWidget: (context, url, error) => Container(
                            height: 300,
                            width: 300,
                            color: Colors.grey[200],
                            child: const Icon(Icons.error, color: Colors.red),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: CachedNetworkImage(
                imageUrl: widget.imageUrl,
                height: 80,
                fit: BoxFit.fitHeight,
                placeholder: (context, url) => Container(
                  height: 80,
                  color: Colors.grey[200],
                  child: const Center(child: CircularProgressIndicator()),
                ),
                errorWidget: (context, url, error) => Container(
                  height: 80,
                  color: Colors.grey[200],
                  child: const Icon(Icons.error, color: Colors.red),
                ),
              ),
            ),
          ),
        ),

        // Example: Add a TextField that will be focused when expanded
      ],
    );
  }
}
