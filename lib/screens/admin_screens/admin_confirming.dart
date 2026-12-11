import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:gateofgames/global/app_colors.dart';
import 'package:gateofgames/global/app_data.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

class AdminConfirming extends StatefulWidget {
  final String orderId;
  const AdminConfirming({super.key, required this.orderId});
  @override
  State<AdminConfirming> createState() => _AdminConfirmingState();
}

class _AdminConfirmingState extends State<AdminConfirming> {
  Map<String, dynamic>? userData = {};
  bool userDataLoading = true;
  Map<String, dynamic>? productData = {};
  bool productDataLoading = true;
  Map<String, dynamic>? orderData;
  Map<String, dynamic>? gameOrServiceId = {};
  bool orderLoading = true;
  final TextEditingController _costPriceController = TextEditingController();
  /*   final FocusNode _costPriceFocusNode = FocusNode();
  String _lastStatus = ''; */
  List<Map<String, dynamic>> _productsData = [];
  bool _productsLoading = true;
  var usedCoins = 0;
  var useCoins = false;
  var coinPrice = 0;
  var coinValue = 0;
  final _resultsController = TextEditingController();
  @override
  void initState() {
    super.initState();
    _fetchOrderAndProducts();
  }

  // --- Data Fetching ---
  Future<List<Map<String, dynamic>>> _fetchProducts(List products) async {
    try {
      return await Future.wait(
        products.map((prod) async {
          try {
            final doc = await FirebaseFirestore.instance.collection('products').doc(prod['productId']).get();
            return doc.data() ?? {};
          } catch (e) {
            debugPrint('Error fetching product: [31m$e[0m');
            return {};
          }
        }),
      );
    } catch (e) {
      debugPrint('Error in _fetchProducts: [31m$e[0m');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('خطأ في تحميل المنتجات'), backgroundColor: Colors.red));
      }
      return [];
    }
  }

  Future<void> _fetchOrderAndProducts() async {
    setState(() {
      orderLoading = true;
      _productsLoading = true;
    });
    try {
      final orderDoc = await FirebaseFirestore.instance.collection('orders').doc(widget.orderId).get();
      final order = orderDoc.data();
      if (order == null) {
        setState(() {
          orderData = null;
          orderLoading = false;
          _productsLoading = false;
          _productsData = [];
        });
        return;
      }
      final products = order['products'] ?? [];
      final productsData = await _fetchProducts(products);
      final isService = order['isService'] ?? false;
      setState(() {
        orderData = order;
        orderLoading = false;
        _productsData = productsData;
        gameOrServiceId = {'id': isService ? order['serviceId'] : order['gameId'], 'isService': isService};
        useCoins = order['useCoins'] ?? false;
        usedCoins = order['usedCoins'] ?? 0;
        _productsLoading = false;
      });
      final payInfoSnap = await FirebaseFirestore.instance.collection('settings').doc('payinfo').get();
      if (payInfoSnap.exists) {
        final payInfoData = payInfoSnap.data()!;
        setState(() {
          coinPrice = payInfoData['coinPrice'] ?? coinPrice;
          coinValue = payInfoData['coinValue'] ?? coinValue;
        });
      }
    } catch (e) {
      debugPrint('Error in _fetchOrderAndProducts: \x1B[31m$e\x1B[0m');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('خطأ في تحميل بيانات الطلب'), backgroundColor: Colors.red));
      }
      setState(() {
        orderLoading = false;
        _productsLoading = false;
      });
    }
  }

  Future<void> applyCoinsOnPurchase(String phone, int usedCoins) async {
    try {
      final db = FirebaseFirestore.instance;
      final userRef = db.collection('users').doc(phone);
      await userRef.update({'coins': FieldValue.increment(-usedCoins)});
      UserData.fetchUser(phone);
    } catch (e) {
      debugPrint('Error applying coins: [31m$e[0m');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('خطأ في تحديث العملات'), backgroundColor: Colors.red));
      }
    }
  }

  Widget _iconWithLabel(IconData icon, String label, {Color? color, double? size}) {
    return Semantics(
      label: label,
      child: Icon(icon, color: color, size: size),
    );
  }

  Widget _copyButton(String value, {String? tooltip}) {
    return Tooltip(
      message: tooltip ?? 'نسخ',
      child: IconButton(
        icon: const Icon(Icons.copy, color: Colors.blueGrey, size: 18),
        onPressed: () {
          Clipboard.setData(ClipboardData(text: value));
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم النسخ'), backgroundColor: Colors.blue));
        },
      ),
    );
  }

  Widget _buildStatusBadge(String status) {
    Color badgeColor;
    String label;
    switch (status) {
      case 'pending_review':
        badgeColor = Colors.orange;
        label = 'قيد المراجعة';
        break;
      case 'confirmed':
        badgeColor = Colors.blue;
        label = 'تم تأكيد الدفع';
        break;
      case 'complete':
        badgeColor = Colors.green;
        label = 'تم تأكيد الشحن';
        break;
      case 'notConfirmed':
        badgeColor = Colors.red;
        label = '❌ خطأ في الدفع';
        break;
      default:
        badgeColor = Colors.grey;
        label = '---';
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: badgeColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: badgeColor, width: 1.5),
      ),
      child: Text(
        label,
        style: TextStyle(fontFamily: 'JannaR', fontSize: 14, color: badgeColor, fontWeight: FontWeight.bold),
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

  Widget _buildCostPriceInputRow(Map<String, dynamic> order) {
    return Column(
      children: [
        if (gameOrServiceId!['isService'])
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.list_alt, color: AppColors.primary, size: 22, semanticLabel: 'بيانات النتائج'),
                    const SizedBox(width: 8),
                    Text(
                      'بيانات النتائج',
                      style: TextStyle(fontFamily: 'JannaR', fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.primary),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                TextField(
                  controller: _resultsController,
                  decoration: InputDecoration(
                    hintText: 'أدخل بيانات النتائج هنا',
                    hintStyle: TextStyle(fontFamily: 'JannaR', color: Colors.grey[500]),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                  ),
                  style: TextStyle(fontFamily: 'JannaR', fontSize: 15, color: Theme.of(context).colorScheme.onSurface),
                  maxLines: 5,
                ),
              ],
            ),
          ),
        SizedBox(height: 16),
        Align(
          alignment: Alignment.center,
          child: Column(
            children: [
              Divider(),
              Row(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Text(
                      'إدخال اجمالي التكلفة لكل المنتجات',
                      style: TextStyle(fontFamily: 'JannaR', fontWeight: FontWeight.bold, fontSize: 16, color: Theme.of(context).colorScheme.primary),
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      onChanged: (value) => setState(() {}),
                      controller: _costPriceController,
                      //  focusNode: _costPriceFocusNode,
                      keyboardType: TextInputType.number,
                      style: TextStyle(fontFamily: 'JannaR', fontSize: 14, color: Theme.of(context).colorScheme.onSurface),
                      decoration: InputDecoration(
                        prefixIcon: Icon(Icons.attach_money_outlined, color: Colors.amber),
                        hintStyle: TextStyle(fontFamily: 'JannaR', fontSize: 14, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5)),
                        hintText: 'التكلفة',
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      ),
                      minLines: 1,
                      maxLines: 3,
                    ),
                  ),
                  const SizedBox(width: 12),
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
                        try {
                          await FirebaseFirestore.instance.collection('orders').doc(widget.orderId).update({'costPrice': costPrice, 'status': 'complete', 'results': _resultsController.text});
                          setState(() {
                            _fetchOrderAndProducts();
                          });
                          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم تأكيد الشحن وتحديث التكلفة'), backgroundColor: Colors.green));
                          Navigator.pop(context);
                        } catch (e) {
                          debugPrint('Error updating cost price: [31m$e[0m');
                          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('خطأ في تحديث التكلفة'), backgroundColor: Colors.red));
                        }
                      },
                    ),
                ],
              ),
              SizedBox(height: 100),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildAuditTrail(List<Map<String, dynamic>> history) {
    return ExpansionTile(
      leading: _iconWithLabel(Icons.history, 'سجل التحديثات', color: Colors.orange),
      title: Row(
        children: [
          Text(
            'سجل التحديثات',
            style: TextStyle(fontFamily: 'JannaR', fontWeight: FontWeight.bold, fontSize: 16, color: Colors.orange),
          ),
          if (history.any((h) => h['isNew'] == true))
            Container(
              margin: const EdgeInsets.only(left: 8),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(color: Colors.red, borderRadius: BorderRadius.circular(8)),
              child: const Text('جديد', style: TextStyle(color: Colors.white, fontSize: 12)),
            ),
        ],
      ),
      children: [
        SizedBox(
          height: history.length > 3 ? 120 : history.length * 40.0,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: history.length,
            itemBuilder: (context, idx) {
              final h = history[idx];
              return ListTile(
                leading: _iconWithLabel(Icons.update, 'تحديث'),
                title: Text(
                  h['status'],
                  style: TextStyle(fontFamily: 'JannaR', fontWeight: FontWeight.bold),
                ),
                subtitle: Text(
                  _formatDate(h['timestamp']),
                  style: TextStyle(fontFamily: 'JannaR', color: Colors.grey[700]),
                ),
                trailing: h['isNew'] == true ? const Icon(Icons.fiber_new, color: Colors.red) : null,
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _productCard(Map<String, dynamic> productData, Map<String, dynamic> prod) {
    return Card(
      elevation: 2,
      margin: EdgeInsets.symmetric(vertical: 0.5.h),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(1.2.h)),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 1.2.h, vertical: 0.7.h),
        child: Row(
          children: [
            Semantics(
              label: 'صورة المنتج',
              child: ClipRRect(
                borderRadius: BorderRadius.circular(1.2.h),
                child: productData['imageUrl'] != null
                    ? CachedNetworkImage(
                        imageUrl: productData['imageUrl'],
                        width: 4.2.h,
                        height: 4.2.h,
                        fit: BoxFit.cover,
                        placeholder: (context, url) => Container(
                          width: 4.2.h,
                          height: 4.2.h,
                          color: Theme.of(context).colorScheme.surfaceVariant,
                          child: const Center(child: CircularProgressIndicator()),
                        ),
                        errorWidget: (context, url, error) => Container(
                          width: 4.2.h,
                          height: 4.2.h,
                          color: Theme.of(context).colorScheme.surfaceVariant,
                          child: const Icon(Icons.error, color: Colors.red),
                        ),
                      )
                    : Container(
                        width: 4.2.h,
                        height: 4.2.h,
                        color: Theme.of(context).colorScheme.surfaceVariant,
                        child: Icon(Icons.image, size: 2.2.h, color: Colors.grey[400]),
                      ),
              ),
            ),
            SizedBox(width: 1.2.h),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        productData['name'] ?? '--',
                        style: TextStyle(fontFamily: 'JannaR', fontWeight: FontWeight.w700, fontSize: 1.7.h, color: AppColors.primary),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (productData['offerOn'] == true)
                        Container(
                          margin: const EdgeInsets.only(left: 6),
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(color: Colors.green, borderRadius: BorderRadius.circular(8)),
                          child: const Text(
                            'عرض',
                            style: TextStyle(fontFamily: 'JannaR', color: Colors.white, fontSize: 12),
                          ),
                        ),
                    ],
                  ),
                  Text(
                    'الكمية: ${prod['qty'] ?? 1}',
                    style: TextStyle(fontFamily: 'JannaR', fontSize: 1.5.h),
                  ),
                  Text(
                    'السعر: ${productData['offerOn'] == true ? productData['offerPrice'] ?? productData['price'] : productData['price'] ?? '--'} ج.م',
                    style: TextStyle(fontFamily: 'JannaR', fontSize: 1.5.h),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _accountInfoCard(Map<String, dynamic> info) {
    final theme = Theme.of(context);
    final surfaceColor = theme.colorScheme.surface;
    final onSurface = theme.colorScheme.onSurface;
    final accent = theme.colorScheme.secondary;
    final labelStyle = TextStyle(fontFamily: 'JannaR', fontWeight: FontWeight.bold, fontSize: 13, color: accent);
    final valueStyle = TextStyle(fontFamily: 'JannaR', fontSize: 13, color: onSurface);
    final cardMargin = EdgeInsets.symmetric(vertical: 4, horizontal: 0);
    final cardPadding = const EdgeInsets.symmetric(horizontal: 12, vertical: 10);
    if (info['isID'] == true && (info['playerId']?.toString().isNotEmpty ?? false)) {
      return Card(
        margin: cardMargin,
        color: surfaceColor,
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        child: Padding(
          padding: cardPadding,
          child: Row(
            children: [
              _iconWithLabel(Icons.person, 'ID اللاعب', color: accent, size: 18),
              SizedBox(width: 6),
              Text('ID اللاعب: ', style: labelStyle),
              Flexible(
                child: Text('${info['playerId']}', style: valueStyle, overflow: TextOverflow.ellipsis),
              ),
              _copyButton(info['playerId'].toString(), tooltip: 'نسخ ID اللاعب'),
            ],
          ),
        ),
      );
    }
    if ((info['email'] ?? '').toString().isNotEmpty && (info['password'] ?? '').toString().isNotEmpty) {
      return Card(
        margin: cardMargin,
        color: surfaceColor,
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        child: Padding(
          padding: cardPadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  _iconWithLabel(Icons.email, 'البريد الإلكتروني', color: accent, size: 18),
                  SizedBox(width: 6),
                  Text('Email: ', style: labelStyle),
                  Flexible(
                    child: Text('${info['email']}', style: valueStyle, overflow: TextOverflow.ellipsis),
                  ),
                  _copyButton(info['email'], tooltip: 'نسخ البريد الإلكتروني'),
                ],
              ),
              SizedBox(height: 6),
              Row(
                children: [
                  _iconWithLabel(Icons.lock, 'كلمة المرور', color: accent, size: 18),
                  SizedBox(width: 6),
                  Text('Password: ', style: labelStyle),
                  Flexible(
                    child: Text('${info['password']}', style: valueStyle, overflow: TextOverflow.ellipsis),
                  ),
                  _copyButton(info['password'], tooltip: 'نسخ كلمة المرور'),
                ],
              ),
            ],
          ),
        ),
      );
    }
    if ((info['email'] ?? '').toString().isNotEmpty) {
      return Card(
        margin: cardMargin,
        color: surfaceColor,
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        child: Padding(
          padding: cardPadding,
          child: Row(
            children: [
              _iconWithLabel(Icons.email, 'البريد الإلكتروني', color: accent, size: 18),
              SizedBox(width: 6),
              Text('Email: ', style: labelStyle),
              Flexible(
                child: Text('${info['email']}', style: valueStyle, overflow: TextOverflow.ellipsis),
              ),
              _copyButton(info['email'], tooltip: 'نسخ البريد الإلكتروني'),
            ],
          ),
        ),
      );
    }
    return Card(
      margin: cardMargin,
      color: surfaceColor,
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: Padding(
        padding: cardPadding,
        child: Row(
          children: [
            _iconWithLabel(Icons.info_outline, 'لا توجد بيانات حساب', color: Colors.grey, size: 18),
            SizedBox(width: 6),
            Text('لا توجد بيانات حساب', style: labelStyle.copyWith(color: Colors.grey)),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MediaQuery(
      data: MediaQuery.of(context).copyWith(textScaleFactor: .9),
      child: ResponsiveSizer(
        builder: (context, orientation, screenType) {
          return Scaffold(
            appBar: AppBar(
              centerTitle: true,
              surfaceTintColor: AppColors.primary,
              backgroundColor: AppColors.primary,
              leading: IconButton(
                icon: Icon(Icons.arrow_back_ios, color: Colors.white, size: 2.2.h),
                onPressed: () => Navigator.pop(context),
              ),
              title: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.verified, color: Colors.white, size: 2.2.h),
                  SizedBox(width: 8),
                  Text(
                    'اتمام الدفع',
                    style: TextStyle(color: Colors.white, fontSize: 2.5.h, fontFamily: 'JannaR', fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              actions: [
                PopupMenuButton<String>(
                  icon: Icon(Icons.more_vert, color: Colors.white),
                  onSelected: (value) {
                    if (value == 'help') {
                      showDialog(
                        context: context,
                        builder: (context) => MediaQuery(
                          data: MediaQuery.of(context).copyWith(textScaleFactor: .9),
                          child: AlertDialog(
                            title: Text('مساعدة', style: TextStyle(fontFamily: 'JannaR')),
                            content: StreamBuilder(
                              stream: FirebaseFirestore.instance.collection('settings').doc('urls').snapshots(),
                              builder: (context, asyncSnapshot) {
                                if (asyncSnapshot.connectionState == ConnectionState.waiting) {
                                  return CircularProgressIndicator();
                                }
                                if (asyncSnapshot.hasError) {
                                  return Text('Error: ${asyncSnapshot.error}');
                                }
                                final data = asyncSnapshot.data?.data()!['list'] ?? [];
                                return SizedBox(
                                  height: 300,
                                  width: double.maxFinite,
                                  child: ListView.builder(
                                    shrinkWrap: true,
                                    itemCount: data.length,
                                    itemBuilder: (context, index) {
                                      return ListTile(
                                        title: Text(
                                          data[index]['name'] ?? '',
                                          style: TextStyle(fontFamily: 'JannaR', color: Theme.of(context).colorScheme.onPrimary),
                                        ),
                                        trailing: Icon(Icons.link, color: Theme.of(context).colorScheme.onPrimary),
                                        onTap: () {
                                          launchUrl(Uri.parse(data[index]['url'] ?? ''), mode: LaunchMode.externalApplication);
                                          Navigator.pop(context);
                                        },
                                      );
                                    },
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                      );
                    } else if (value == 'delete') {
                      showDialog(
                        context: context,
                        builder: (context) => MediaQuery(
                          data: MediaQuery.of(context).copyWith(textScaleFactor: .9),
                          child: AlertDialog(
                            title: Text('تأكيد الحذف', style: TextStyle(fontFamily: 'JannaR')),
                            content: Text('هل أنت متأكد من حذف هذا الطلب؟ لا يمكن التراجع عن هذا الإجراء.', style: TextStyle(fontFamily: 'JannaR')),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(context),
                                child: Text(
                                  'إلغاء',
                                  style: TextStyle(fontFamily: 'JannaR', color: Colors.grey),
                                ),
                              ),
                              ElevatedButton(
                                style: ElevatedButton.styleFrom(backgroundColor: AppColors.red),
                                onPressed: () async {
                                  try {
                                    await FirebaseFirestore.instance.collection('orders').doc(widget.orderId).delete();
                                    if (mounted) {
                                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم حذف الطلب بنجاح'), backgroundColor: Colors.green));
                                      Navigator.pop(context); // Close dialog
                                      Navigator.pop(context); // Go back
                                    }
                                  } catch (e) {
                                    debugPrint('Error deleting order: [31m$e[0m');
                                    if (mounted) {
                                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('خطأ في حذف الطلب'), backgroundColor: Colors.red));
                                      Navigator.pop(context);
                                    }
                                  }
                                },
                                child: Text(
                                  'حذف',
                                  style: TextStyle(fontFamily: 'JannaR', color: Colors.white),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }
                  },
                  itemBuilder: (context) => [
                    PopupMenuItem(
                      value: 'delete',
                      child: Row(
                        children: [
                          Icon(Icons.delete_outline, color: AppColors.red),
                          SizedBox(width: 8),
                          Text('حذف الطلب', style: TextStyle(fontFamily: 'JannaR')),
                        ],
                      ),
                    ),

                    PopupMenuItem(
                      value: 'help',
                      child: Row(
                        children: [
                          Icon(Icons.help_outline, color: AppColors.primary),
                          SizedBox(width: 8),
                          Text('استخدام الروابط', style: TextStyle(fontFamily: 'JannaR')),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
            backgroundColor: Theme.of(context).colorScheme.background,
            body: orderLoading || _productsLoading
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CircularProgressIndicator(),
                        SizedBox(height: 2.h),
                        Text(
                          'جاري تحميل بيانات الطلب...',
                          style: TextStyle(fontFamily: 'JannaR', fontSize: 16, color: Colors.grey[700]),
                        ),
                      ],
                    ),
                  )
                : orderData == null
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.error_outline, color: Colors.red, size: 40),
                        SizedBox(height: 1.h),
                        Text('لا توجد بيانات للطلب', style: TextStyle(fontSize: 18, color: Colors.black)),
                      ],
                    ),
                  )
                : SingleChildScrollView(
                    child: Container(
                      padding: EdgeInsets.all(2.2.h),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.account_circle, color: Theme.of(context).colorScheme.primary, size: 2.6.h),
                              SizedBox(width: 1.2.h),
                              Text(
                                'بيانات المستخدم',
                                style: TextStyle(fontFamily: 'JannaR', fontWeight: FontWeight.bold, fontSize: 2.1.h, color: Theme.of(context).colorScheme.primary),
                              ),
                            ],
                          ),
                          SizedBox(height: 0.7.h),
                          FutureBuilder<DocumentSnapshot>(
                            future: FirebaseFirestore.instance.collection('users').doc(orderData!['userPhone']).get(),
                            builder: (context, userSnapshot) {
                              if (userSnapshot.connectionState == ConnectionState.waiting) {
                                return Center(child: CircularProgressIndicator());
                              }
                              if (userSnapshot.hasError || !userSnapshot.hasData || !userSnapshot.data!.exists) {
                                return Card(
                                  child: Padding(
                                    padding: EdgeInsets.all(1.2.h),
                                    child: Text(
                                      'تعذر تحميل بيانات المستخدم',
                                      style: TextStyle(fontFamily: 'JannaR', color: Colors.red),
                                    ),
                                  ),
                                );
                              }

                              final userData = userSnapshot.data?.data() as Map<String, dynamic>?;
                              return Card(
                                elevation: 3,
                                margin: EdgeInsets.only(bottom: 1.2.h),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(2.2.h)),
                                child: Padding(
                                  padding: EdgeInsets.all(2.2.h),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Row(
                                          children: [
                                            CircleAvatar(
                                              radius: 6.w,
                                              backgroundColor: Theme.of(context).colorScheme.brightness == Brightness.dark ? Theme.of(context).colorScheme.surface : Colors.grey,
                                              child: ClipOval(
                                                child: CachedNetworkImage(
                                                  imageUrl: userData?['profile'],
                                                  width: 10.w,
                                                  height: 10.w,
                                                  fit: BoxFit.cover,
                                                  placeholder: (context, url) => Center(child: CircularProgressIndicator()),
                                                  errorWidget: (context, url, error) => Icon(Icons.person, color: AppColors.primary, size: 8.w),
                                                ),
                                              ),
                                            ),
                                            SizedBox(width: 1.2.h),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    'الاسم: ${userData?['name'] ?? '--'}',
                                                    style: TextStyle(fontFamily: 'JannaR', fontSize: 1.8.h, color: Theme.of(context).colorScheme.onSurface),
                                                  ),
                                                  SelectableText(
                                                    'رقم الهاتف: ${userData?['phone'] ?? '--'}',
                                                    style: TextStyle(fontFamily: 'JannaR', fontSize: 1.8.h, color: Theme.of(context).colorScheme.onSurface),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      IconButton(
                                        icon: Icon(Icons.phone, color: Theme.of(context).colorScheme.secondary, size: 28),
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
                          Divider(thickness: 0.15.h, color: Colors.grey[300]),
                          Row(
                            children: [
                              Icon(Icons.shopping_bag, color: Theme.of(context).colorScheme.secondary, size: 2.2.h),
                              SizedBox(width: 1.2.h),
                              Text(
                                'المنتجات',
                                style: TextStyle(fontFamily: 'JannaR', fontWeight: FontWeight.bold, fontSize: 2.1.h, color: Theme.of(context).colorScheme.secondary),
                              ),
                            ],
                          ),
                          SizedBox(height: 0.7.h),
                          if (_productsData.isEmpty)
                            Center(
                              child: Text(
                                'لا توجد منتجات في هذا الطلب',
                                style: TextStyle(fontFamily: 'JannaR', color: Colors.grey, fontSize: 16),
                              ),
                            )
                          else
                            ListView.separated(
                              shrinkWrap: true,
                              physics: NeverScrollableScrollPhysics(),
                              itemCount: _productsData.length,
                              separatorBuilder: (context, idx) => Divider(thickness: 0.1.h, color: Colors.grey[200]),
                              itemBuilder: (context, idx) {
                                final productData = _productsData[idx];
                                final prod = orderData!['products'][idx];
                                return _productCard(productData, prod);
                              },
                            ),
                          SizedBox(height: 30),
                          Divider(thickness: 1.2, color: Colors.grey[300]),
                          Row(
                            children: [
                              Icon(Icons.info_outline, color: AppColors.secColor, size: 22, semanticLabel: 'معلومات الحسابات'),
                              const SizedBox(width: 8),
                              Text(
                                'بيانات الحسابات',
                                style: TextStyle(fontFamily: 'JannaR', fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.secColor),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          ...((orderData!['products'] as List).asMap().entries.map((entry) {
                                final prod = entry.value;
                                final List accountInfoList = prod['accountInfoList'] ?? [];
                                String productName = _productsData.length > entry.key && _productsData[entry.key]['name'] != null ? _productsData[entry.key]['name'] : prod['productId'] ?? '--';
                                return ExpansionTile(
                                  leading: Icon(Icons.shopping_cart, color: AppColors.primary),
                                  title: Text(
                                    'منتج: $productName',
                                    style: TextStyle(fontFamily: 'JannaR', fontWeight: FontWeight.bold, fontSize: 14, color: AppColors.primary),
                                  ),
                                  children: accountInfoList.isEmpty
                                      ? [
                                          Center(
                                            child: Padding(
                                              padding: EdgeInsets.all(12),
                                              child: Text(
                                                'لا توجد بيانات حسابات لهذا المنتج',
                                                style: TextStyle(fontFamily: 'JannaR', color: Colors.grey, fontSize: 15),
                                              ),
                                            ),
                                          ),
                                        ]
                                      : accountInfoList.map((info) => _accountInfoCard(info)).toList(),
                                );
                              }).toList()
                              as List<Widget>),
                          Divider(thickness: 1.2, color: Colors.grey[300]),
                          Row(
                            children: [
                              Icon(Icons.info, color: Colors.blue, size: 20),
                              const SizedBox(width: 6),
                              _buildStatusBadge(orderData!['status']),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Divider(thickness: 1.2, color: Colors.grey[300]),
                          Row(
                            children: [
                              Icon(Icons.videogame_asset, color: Colors.red, size: 20),
                              const SizedBox(width: 6),
                              if (gameOrServiceId!.isNotEmpty)
                                FutureBuilder<DocumentSnapshot>(
                                  future: FirebaseFirestore.instance.collection(gameOrServiceId!['isService'] ? 'services' : 'games').doc(gameOrServiceId!['id']).get(),
                                  builder: (context, gameSnapshot) {
                                    String gameName = '--';
                                    Color nameColor = Theme.of(context).colorScheme.onPrimary;
                                    if (gameSnapshot.hasData && gameSnapshot.data != null && gameSnapshot.data!.exists) {
                                      final gameData = gameSnapshot.data!.data() as Map<String, dynamic>?;
                                      gameName = gameData?['name'] ?? gameOrServiceId ?? '---';
                                      nameColor = AppColors.primary;
                                    } else if (gameOrServiceId != null) {
                                      gameName = gameOrServiceId!['id']?.toString() ?? '--!!!-';
                                      nameColor = Colors.grey;
                                    }
                                    return Row(
                                      children: [
                                        Icon(Icons.videogame_asset, color: AppColors.primary, size: 22),
                                        SizedBox(width: 8),
                                        Text(
                                          'اسم اللعبة: ',
                                          style: TextStyle(fontFamily: 'JannaR', fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.primary),
                                        ),
                                        Text(
                                          gameName,
                                          style: TextStyle(fontFamily: 'JannaR', fontSize: 16, color: nameColor, fontWeight: FontWeight.bold),
                                        ),
                                      ],
                                    );
                                  },
                                ),
                            ],
                          ),
                          if (orderData!['paymentMethod'] != null)
                            Padding(
                              padding: const EdgeInsets.only(top: 6),
                              child: Row(
                                children: [
                                  Icon(Icons.payment, color: Colors.purple, size: 20),
                                  const SizedBox(width: 6),
                                  Text(
                                    'طريقة الدفع: ${orderData!['paymentMethod']}',
                                    style: TextStyle(fontFamily: 'JannaR', fontSize: 16, color: Theme.of(context).colorScheme.onPrimary, fontWeight: FontWeight.bold),
                                  ),
                                ],
                              ),
                            ),
                          if (useCoins)
                            Builder(
                              builder: (context) {
                                var discount = 0.0;
                                try {
                                  discount = (usedCoins ~/ coinValue) * coinPrice.toDouble() ?? 0;
                                } on IntegerDivisionByZeroException catch (e) {
                                  discount = 0.0;
                                }
                                final onSurface = Theme.of(context).colorScheme.onPrimary;
                                return Padding(
                                  padding: const EdgeInsets.only(top: 6),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Row(
                                        children: [
                                          Icon(Icons.monetization_on_outlined, color: Colors.orange, size: 20),
                                          const SizedBox(width: 6),
                                          Text(
                                            'استخدمت: $usedCoins عملة',
                                            style: TextStyle(fontFamily: 'JannaR', fontSize: 16, color: onSurface, fontWeight: FontWeight.bold),
                                          ),
                                        ],
                                      ),
                                      Row(
                                        children: [
                                          Text(
                                            'الخصم: $discount ج.م',
                                            style: TextStyle(fontFamily: 'JannaR', fontSize: 16, color: onSurface, fontWeight: FontWeight.bold),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                          if (orderData!['totalAmount'] != null)
                            Padding(
                              padding: const EdgeInsets.only(top: 6),
                              child: Row(
                                children: [
                                  Icon(Icons.payment, color: Colors.purple, size: 20),
                                  const SizedBox(width: 6),
                                  Text(
                                    'المبلغ الإجمالي: ${orderData!['totalAmount'] ?? 0} ج.م',
                                    style: TextStyle(fontFamily: 'JannaR', fontSize: 16, color: Theme.of(context).colorScheme.onSurface, fontWeight: FontWeight.bold),
                                  ),
                                ],
                              ),
                            ),
                          Divider(thickness: 1.2, color: Colors.grey[300]),
                          const SizedBox(height: 16),
                          if (orderData!['createdAt'] != null)
                            Padding(
                              padding: const EdgeInsets.only(top: 6),
                              child: Row(
                                children: [
                                  Icon(Icons.calendar_today, color: Colors.teal, size: 20),
                                  const SizedBox(width: 6),
                                  Expanded(
                                    child: Text(
                                      'تاريخ الإنشاء: ${_formatDate(orderData!['createdAt'])}',
                                      style: TextStyle(fontFamily: 'JannaR', fontSize: 16, color: Theme.of(context).colorScheme.onPrimary),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          if (orderData!['transferImage'] != null)
                            Padding(
                              padding: const EdgeInsets.only(top: 12),
                              child: _TransferImageExpansionTile(imageUrl: orderData!['transferImage']),
                            ),
                          const SizedBox(height: 16),
                          if (orderData!['status'] == 'pending_review' || orderData!['status'] == 'notConfirmed')
                            Align(
                              alignment: Alignment.center,
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                children: [
                                  ElevatedButton.icon(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: AppColors.primary,
                                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                      elevation: 4,
                                    ),
                                    icon: Tooltip(
                                      message: 'تأكيد عملية الدفع',
                                      child: Icon(Icons.check, color: Colors.white),
                                    ),
                                    label: Text(
                                      'تأكيد عملية الدفع',
                                      style: TextStyle(fontFamily: 'JannaR', color: Colors.white, fontSize: 16),
                                    ),
                                    onPressed: () async {
                                      try {
                                        await FirebaseFirestore.instance.collection('orders').doc(widget.orderId).update({'status': 'confirmed'});
                                        if (useCoins) await applyCoinsOnPurchase(UserData.data!['phone'], usedCoins.toInt());
                                        setState(() {
                                          FirebaseFirestore.instance.collection('settings').doc('accounting').update({'capital': FieldValue.increment(orderData!['totalAmount'])});
                                          _fetchOrderAndProducts();
                                        });
                                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم تأكيد الطلب'), backgroundColor: Colors.green));
                                      } catch (e) {
                                        debugPrint('Error confirming order: [31m$e[0m');
                                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('خطأ في تأكيد الطلب'), backgroundColor: Colors.red));
                                      }
                                    },
                                  ),
                                  if (orderData!['status'] != 'notConfirmed')
                                    ElevatedButton.icon(
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: AppColors.red,
                                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                        elevation: 4,
                                      ),
                                      icon: Tooltip(
                                        message: 'خطأ في الدفع',
                                        child: Icon(Icons.warning, color: Colors.white),
                                      ),
                                      label: Text(
                                        'خطأ في الدفع',
                                        style: TextStyle(fontFamily: 'JannaR', color: Colors.white, fontSize: 16),
                                      ),
                                      onPressed: () async {
                                        try {
                                          await FirebaseFirestore.instance.collection('orders').doc(widget.orderId).update({'status': 'notConfirmed'});
                                          setState(() {
                                            _fetchOrderAndProducts();
                                          });
                                          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم رفض الطلب'), backgroundColor: Colors.red));
                                        } catch (e) {
                                          debugPrint('Error updating to notConfirmed: [31m$e[0m');
                                          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('خطأ في رفض الطلب'), backgroundColor: Colors.red));
                                        }
                                      },
                                    )
                                  else
                                    ElevatedButton.icon(
                                      icon: Tooltip(
                                        message: 'حذف الطلب',
                                        child: Icon(Icons.delete, color: Colors.white, size: 2.2.h),
                                      ),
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
                                          try {
                                            await FirebaseFirestore.instance.collection('orders').doc(widget.orderId).delete();
                                            Navigator.of(context).pop();
                                          } catch (e) {
                                            debugPrint('Error deleting order: [31m$e[0m');
                                            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('خطأ في حذف الطلب'), backgroundColor: Colors.red));
                                          }
                                        }
                                      },
                                    ),
                                ],
                              ),
                            ),
                          if (orderData!['status'] == 'confirmed') _buildCostPriceInputRow(orderData!),
                          if (orderData!['status'] == 'complete')
                            Center(
                              child: Text(
                                'تم تأكيد الشحن',
                                style: TextStyle(fontFamily: 'JannaR', color: Colors.green, fontSize: 30),
                              ),
                            ),
                          if (orderData!['history'] != null && orderData!['history'] is List) ...[
                            Padding(padding: const EdgeInsets.only(top: 6), child: _buildAuditTrail(List<Map<String, dynamic>>.from(orderData!['history']))),
                          ],
                        ],
                      ),
                    ),
                  ),
          );
        },
      ),
    );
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
        style: TextStyle(fontFamily: 'JannaR', fontWeight: FontWeight.bold, fontSize: 16, color: Theme.of(context).colorScheme.onSurface),
      ),
      leading: Icon(Icons.image, color: Theme.of(context).colorScheme.secondary, semanticLabel: 'صورة التحويل'),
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
                            color: Theme.of(context).colorScheme.surfaceVariant,
                            child: const Center(child: CircularProgressIndicator()),
                          ),
                          errorWidget: (context, url, error) => Container(
                            height: 300,
                            width: 300,
                            color: Theme.of(context).colorScheme.surfaceVariant,
                            child: Icon(Icons.error, color: Theme.of(context).colorScheme.error),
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
                  color: Theme.of(context).colorScheme.surfaceVariant,
                  child: const Center(child: CircularProgressIndicator()),
                ),
                errorWidget: (context, url, error) => Container(
                  height: 80,
                  color: Theme.of(context).colorScheme.surfaceVariant,
                  child: Icon(Icons.error, color: Theme.of(context).colorScheme.error),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
