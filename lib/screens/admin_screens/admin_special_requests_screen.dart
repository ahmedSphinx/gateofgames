import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:gateofgames/global/app_colors.dart';
import 'package:gateofgames/global/user_data.dart';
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
        appBar: AppBar(
          title: const Text(
            "طلبات خاصة",
            style: TextStyle(fontFamily: 'JannaR', fontWeight: FontWeight.bold, fontSize: 20, color: Colors.white),
          ),
          backgroundColor: Colors.deepPurple,
          elevation: 4,
          shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(bottom: Radius.circular(18))),
          centerTitle: true,
        ),
        body: MediaQuery(
          data: MediaQuery.of(context).copyWith(textScaleFactor: .9),
          child: Container(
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
                var userF = {};
                return ListView.separated(
                  itemCount: requests.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
                  itemBuilder: (context, index) {
                    final doc = requests[index];
                    final data = doc.data() as Map<String, dynamic>;
                    return Card(
                      elevation: 5,
                      margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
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
                                  await FirebaseFirestore.instance.collection('special_requests').doc(doc.id).delete();
                                }
                              },
                            ),

                            // User Info
                            FutureBuilder<DocumentSnapshot>(
                              future: FirebaseFirestore.instance.collection('users').doc(data['userPhone']).get(),
                              builder: (context, userSnapshot) {
                                if (userSnapshot.hasData && userSnapshot.data != null && userSnapshot.data!.exists) {
                                  final userData = userSnapshot.data?.data() as Map<String, dynamic>?;
                                  userF = userData ?? {'profile': ''};
                                  final userAvatar = userData!['profile'];
                                  return ListTile(
                                    leading: userAvatar != null
                                        ? CircleAvatar(backgroundImage: CachedNetworkImageProvider(userAvatar), radius: 2.5.h)
                                        : CircleAvatar(
                                            radius: 2.5.h,
                                            child: Icon(Icons.person, size: 2.5.h),
                                          ),
                                    contentPadding: EdgeInsets.zero,
                                    title: Text(
                                      userData['name'] ?? 'بدون اسم',
                                      style: TextStyle(fontFamily: 'JannaR', fontWeight: FontWeight.bold, fontSize: 16),
                                    ),
                                    subtitle: Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          userData['phone'] ?? '',
                                          textDirection: TextDirection.rtl,
                                          style: TextStyle(fontFamily: 'JannaR', fontSize: 14),
                                        ),
                                        Text(
                                          'حالة المستخدم: ${_statusText(userF['specialOrderStatus'] ?? '')}',
                                          style: TextStyle(fontFamily: 'JannaR', fontSize: 14, color: _statusColor(userF['specialOrderStatus'] ?? '')),
                                        ),
                                      ],
                                    ),
                                    trailing: IconButton(
                                      icon: Icon(Icons.phone, color: Colors.deepPurple, size: 28),
                                      onPressed: () {
                                        final phoneNumber = userData['phone'] ?? '';
                                        if (phoneNumber.isNotEmpty) {
                                          launch('tel:$phoneNumber');
                                        }
                                      },
                                    ),
                                  );
                                }
                                return SizedBox();
                              },
                            ),
                            const Divider(height: 24, thickness: 1),
                            // Offer Name
                            Row(
                              children: [
                                Icon(Icons.local_offer, color: Colors.amber, size: 22),
                                SizedBox(width: 6),
                                Text(
                                  'اسم العرض: ',
                                  style: TextStyle(fontFamily: 'JannaR', fontWeight: FontWeight.bold, fontSize: 16),
                                ),
                                Expanded(
                                  child: Text(
                                    data['offerName'] ?? '',
                                    style: TextStyle(fontFamily: 'JannaR', fontSize: 16, color: Colors.deepPurple),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            // Status
                            Row(
                              children: [
                                Icon(Icons.info_outline, color: Colors.blueGrey, size: 20),
                                SizedBox(width: 6),
                                Text(
                                  'الحالة: ',
                                  style: TextStyle(fontFamily: 'JannaR', fontWeight: FontWeight.bold),
                                ),
                                Container(
                                  padding: EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                  decoration: BoxDecoration(color: _statusColor(data['status']), borderRadius: BorderRadius.circular(8)),
                                  child: Text(
                                    _statusText(data['status']),
                                    style: TextStyle(fontFamily: 'JannaR', color: Colors.white, fontWeight: FontWeight.bold),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            // Description
                            Text(
                              'الوصف:',
                              style: TextStyle(fontFamily: 'JannaR', fontWeight: FontWeight.bold),
                            ),
                            Container(
                              width: double.infinity,
                              margin: EdgeInsets.symmetric(vertical: 4),
                              padding: EdgeInsets.all(10),
                              decoration: BoxDecoration(color: Colors.deepPurple.shade50, borderRadius: BorderRadius.circular(8)),
                              child: Text(data['details'] ?? '', style: TextStyle(fontFamily: 'JannaR', fontSize: 15)),
                            ),
                            const SizedBox(height: 8),
                            // Image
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
                                  Icon(Icons.image_not_supported, color: Colors.grey, size: 22),
                                  SizedBox(width: 6),
                                  Text(
                                    'لا يوجد صورة',
                                    style: TextStyle(fontFamily: 'JannaR', color: Colors.grey),
                                  ),
                                ],
                              ),
                            const SizedBox(height: 12),
                            // Status Dropdown
                            Row(
                              children: [
                                Icon(Icons.edit, color: Colors.deepPurple, size: 20),
                                SizedBox(width: 8),
                                Text(
                                  'تغيير الحالة:',
                                  style: TextStyle(fontFamily: 'JannaR', fontWeight: FontWeight.bold),
                                ),
                                SizedBox(width: 8),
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
                            // Payment input
                            if (!(data['status'] == 'paid') && !(data['status'] == 'complete') && !(data['status'] == 'rejected') && !(data['status'] == 'pending'))
                              Padding(
                                padding: const EdgeInsets.only(top: 8.0),
                                child: TextField(
                                  controller: TextEditingController(text: data['totalPrice'] != null ? data['totalPrice'].toString() : ''),
                                  decoration: InputDecoration(labelText: 'المبلغ المطلوب', border: OutlineInputBorder(), icon: Text('ج٫م'), counterText: 'ج٫م'),
                                  keyboardType: TextInputType.number,
                                  onSubmitted: (value) {
                                    final newPayment = int.tryParse(value);
                                    if (newPayment != null) {
                                      FirebaseFirestore.instance.collection('special_requests').doc(doc.id).update({'totalPrice': newPayment});
                                      setState(() {});
                                    }
                                  },
                                ),
                              ),
                            if (data['transferImage'] != null)
                              Padding(
                                padding: const EdgeInsets.only(top: 12),
                                child: _TransferImageExpansionTile(imageUrl: data['transferImage']),
                              ),
                            if (data['status'] == 'complete')
                              Center(
                                child: Text(
                                  'تم تأكيد الشحن',
                                  style: TextStyle(fontFamily: 'JannaR', color: Colors.green, fontSize: 30),
                                ),
                              ),
                            if (data['status'] == 'paid') _buildCostPriceInputRow(data, requests[index].id, data['userPhone'] ?? ''),

                            if (data['status'] == 'rejected')
                              Center(
                                child: Text(
                                  'تم رفض الطلب',
                                  style: TextStyle(fontFamily: 'JannaR', color: Colors.red, fontSize: 30),
                                ),
                              ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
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

  Color _statusColor(String? status) {
    switch (status) {
      case 'pending':
        return Colors.orange;
      case 'approved':
        return Colors.green;
      case 'rejected':
        return Colors.red;
      case 'waiting_payment':
        return Colors.blue;
      case 'paid':
        return Colors.teal;
      case 'completed':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  String _statusText(String? status) {
    switch (status) {
      case 'pending':
        return 'قيد المراجعة';
      case 'approved':
        return 'مقبول';
      case 'rejected':
        return 'مرفوض';
      case 'waiting_payment':
        return 'بانتظار الدفع';
      case 'paid':
        return 'مدفوع';
      case 'completed':
        return 'مكتمل';
      default:
        return status ?? '';
    }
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
