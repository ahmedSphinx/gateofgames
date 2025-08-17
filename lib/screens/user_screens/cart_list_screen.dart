import 'package:cached_network_image/cached_network_image.dart';
import 'package:gateofgames/global/app_colors.dart';
import 'package:gateofgames/global/user_data.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:gateofgames/screens/games_screens/payment_confirmation.dart';

class CartListScreen extends StatefulWidget {
  final bool isNeedAppBar;
  const CartListScreen({super.key, this.isNeedAppBar = false});

  @override
  State<CartListScreen> createState() => _CartListScreenState();
}

class _CartListScreenState extends State<CartListScreen> {
  @override
  Widget build(BuildContext context) {
    final userData = UserData.data;
    final cartList = userData?['cartList'] as List? ?? [];
    return Scaffold(
      appBar: !widget.isNeedAppBar
          ? null
          : PreferredSize(
              preferredSize: Size.fromHeight(60),
              child: AppBar(
                centerTitle: true,
                elevation: 6,
                backgroundColor: Colors.transparent,
                flexibleSpace: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(colors: [AppColors.primary, Colors.deepPurple.shade700], begin: Alignment.topLeft, end: Alignment.bottomRight),
                    borderRadius: const BorderRadius.vertical(bottom: Radius.circular(22)),
                  ),
                ),
                leading: IconButton(
                  icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
                  onPressed: () => Navigator.pop(context),
                ),
                title: Text(
                  'العربة',
                  style: const TextStyle(color: Colors.white, fontSize: 22, fontFamily: 'JannaR', fontWeight: FontWeight.bold),
                ),
                shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(bottom: Radius.circular(22))),
              ),
            ),
      body: cartList.isEmpty
          ? Center(
              child: Text('العربة فارغة', style: TextStyle(fontSize: 22, color: AppColors.primary)),
            )
          : FutureBuilder<List<Map<String, dynamic>>>(
              future: _fetchCartProducts(cartList),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                final productsData = snapshot.data ?? [];
                return ListView.builder(
                  itemCount: cartList.length + 1,
                  padding: EdgeInsets.zero,
                  itemBuilder: (context, i) {
                    if (i == 0) {
                      return Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                              padding: const EdgeInsets.symmetric(vertical: 14),
                            ),
                            onPressed: _checkoutCart,
                            child: const Text(
                              'إتمام الشراء',
                              style: TextStyle(fontSize: 20, color: Colors.white, fontFamily: 'JannaR'),
                            ),
                          ),
                        ),
                      );
                    }
                    final cartItem = cartList[i - 1];
                    final prod = productsData[i - 1];
                    if (prod.isEmpty) return const SizedBox.shrink();
                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      child: ListTile(
                        leading: prod['imageUrl'] != null
                            ? ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                child: CachedNetworkImage(
                                  imageUrl: prod['imageUrl'],
                                  width: 50,
                                  height: 50,
                                  fit: BoxFit.cover,
                                  placeholder: (context, url) => const CircularProgressIndicator(),
                                  errorWidget: (context, url, error) => Icon(Icons.broken_image, size: 40, color: Colors.grey),
                                ),
                              )
                            : Icon(Icons.image, size: 40, color: Colors.grey),
                        title: Text(
                          prod['name'] ?? '---',
                          style: TextStyle(fontFamily: 'JannaR', fontWeight: FontWeight.bold),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            prod['offerOn'] == true
                                ? Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        '${prod['offerPrice']} ${prod['currency'] ?? ''}',
                                        style: TextStyle(fontFamily: 'JannaR', color: Colors.green, fontWeight: FontWeight.bold, fontSize: 18),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        '${prod['price']} ${prod['currency'] ?? ''}',
                                        style: TextStyle(fontFamily: 'JannaR', color: Colors.red, decoration: TextDecoration.lineThrough, fontWeight: FontWeight.bold, fontSize: 14),
                                      ),
                                    ],
                                  )
                                : Text(
                                    '${prod['price']} ${prod['currency'] ?? ''}',
                                    style: TextStyle(fontFamily: 'JannaR', color: Colors.green[800], fontWeight: FontWeight.bold, fontSize: 18),
                                  ),
                          ],
                        ),
                        trailing: IconButton(
                          icon: Icon(Icons.delete, color: Colors.red),
                          onPressed: () => _removeCartItem(cartItem['productId']),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
    );
  }

  Future<List<Map<String, dynamic>>> _fetchCartProducts(List cartList) async {
    List<Map<String, dynamic>> productsData = [];
    for (var item in cartList) {
      final doc = await FirebaseFirestore.instance.collection('products').doc(item['productId']).get();
      productsData.add(doc.data() ?? {});
    }
    return productsData;
  }

  void _removeCartItem(String productId) async {
    final userPhone = UserData.data?['phone'];
    if (userPhone == null) return;
    final cartList = List<Map<String, dynamic>>.from(UserData.data!['cartList'] ?? []);
    cartList.removeWhere((item) => item['productId'] == productId);
    await UserData.updateUser(userPhone, {'cartList': cartList});
    setState(() {
      UserData.data!['cartList'] = cartList;
      UserData.fetchUser(userPhone);
    });
  }

  void _checkoutCart() async {
    final userPhone = UserData.data?['phone'];
    final cartList = List<Map<String, dynamic>>.from(UserData.data!['cartList'] ?? []);
    if (userPhone == null || cartList.isEmpty) return;

    // Fetch all product data before showing dialog
    List<Map<String, dynamic>> productsData = [];
    for (var item in cartList) {
      final doc = await FirebaseFirestore.instance.collection('products').doc(item['productId']).get();
      productsData.add(doc.data() ?? {});
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (context) {
        final formKey = GlobalKey<FormState>();
        final Map<String, TextEditingController> emailControllers = {};
        final Map<String, TextEditingController> passwordControllers = {};
        final Map<String, TextEditingController> idControllers = {};
        final Map<String, int> method = {};
        for (var item in cartList) {
          final pid = item['productId'];
          emailControllers[pid] = TextEditingController();
          passwordControllers[pid] = TextEditingController();
          idControllers[pid] = TextEditingController();
          method[pid] = 0;
        }
        return SafeArea(
          child: DraggableScrollableSheet(
            initialChildSize: 0.85,
            minChildSize: 0.5,
            maxChildSize: 0.95,
            expand: false,
            builder: (context, scrollController) {
              return StatefulBuilder(
                builder: (context, setState) {
                  return SingleChildScrollView(
                    controller: scrollController,
                    child: Padding(
                      padding: EdgeInsets.only(left: 16, right: 16, top: 24, bottom: MediaQuery.of(context).viewInsets.bottom),
                      child: Form(
                        key: formKey,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'معلومات الشحن لكل منتج',
                              style: TextStyle(fontFamily: 'JannaR', fontWeight: FontWeight.bold, fontSize: 20, color: AppColors.primary),
                            ),
                            SizedBox(height: 16),
                            ...List.generate(cartList.length, (i) {
                              final item = cartList[i];
                              final productId = item['productId'];
                              final productData = productsData[i];
                              if (productData.isEmpty) return SizedBox.shrink();
                              return Container(
                                margin: const EdgeInsets.symmetric(vertical: 8),
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: Colors.grey[100],
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: AppColors.primary.withOpacity(0.2)),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      productData['name'] ?? '',
                                      style: TextStyle(fontWeight: FontWeight.bold, fontFamily: 'JannaR', fontSize: 16, color: AppColors.primary),
                                    ),
                                    Text('الكمية: ${item['qty'] ?? 1}', style: TextStyle(fontFamily: 'JannaR')),
                                    if (productData['isService'] == true) ...[
                                      TextFormField(
                                        controller: emailControllers[productId],
                                        decoration: InputDecoration(labelText: 'البريد الإلكتروني', border: OutlineInputBorder()),
                                        style: TextStyle(fontFamily: 'JannaR'),
                                      ),
                                    ] else ...[
                                      RadioListTile<int>(
                                        activeColor: AppColors.primary,
                                        value: 0,
                                        groupValue: method[productId],
                                        onChanged: (val) => setState(() => method[productId] = val!),
                                        title: Text('البريد الإلكتروني وكلمة المرور', style: TextStyle(fontFamily: 'JannaR', fontSize: 14)),
                                      ),
                                      RadioListTile<int>(
                                        value: 1,
                                        activeColor: AppColors.primary,
                                        groupValue: method[productId],
                                        onChanged: (val) => setState(() => method[productId] = val!),
                                        title: Text('ID اللاعب', style: TextStyle(fontFamily: 'JannaR', fontSize: 14)),
                                      ),
                                      if (method[productId] == 0) ...[
                                        TextFormField(
                                          controller: emailControllers[productId],
                                          decoration: InputDecoration(labelText: 'البريد الإلكتروني', border: OutlineInputBorder()),
                                          style: TextStyle(fontFamily: 'JannaR'),
                                          validator: (v) {
                                            return null;
                                          },
                                        ),
                                        SizedBox(height: 8),
                                        TextFormField(
                                          controller: passwordControllers[productId],
                                          decoration: InputDecoration(labelText: 'كلمة المرور', border: OutlineInputBorder()),
                                          style: TextStyle(fontFamily: 'JannaR'),
                                          obscureText: true,
                                          validator: (v) {
                                            if (v == null || v.trim().isEmpty) return 'يرجى إدخال كلمة المرور';
                                            if (v.trim().length < 6) return 'كلمة المرور يجب أن تكون 6 أحرف على الأقل';
                                            return null;
                                          },
                                        ),
                                      ] else ...[
                                        TextFormField(
                                          controller: idControllers[productId],
                                          decoration: InputDecoration(labelText: 'ID اللاعب', border: OutlineInputBorder()),
                                          style: TextStyle(fontFamily: 'JannaR'),
                                          validator: (v) => (v == null || v.isEmpty) ? 'يرجى إدخال ID اللاعب' : null,
                                        ),
                                      ],
                                    ],
                                  ],
                                ),
                              );
                            }),
                            SizedBox(height: 24),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                TextButton(
                                  onPressed: () => Navigator.of(context).pop(),
                                  child: Text('إلغاء', style: TextStyle(fontFamily: 'JannaR')),
                                ),
                                ElevatedButton(
                                  style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
                                  onPressed: () async {
                                    if (!formKey.currentState!.validate()) return;
                                    final List<Map<String, dynamic>> products = [];
                                    for (var item in cartList) {
                                      final pid = item['productId'];
                                      final qty = item['qty'] ?? 1;
                                      final productData = productsData[cartList.indexOf(item)];
                                      final isService = productData['isService'] == true;
                                      List<Map<String, dynamic>> accountInfoList = [];
                                      for (int i = 0; i < qty; i++) {
                                        Map<String, dynamic> accountInfo = {'email': '', 'password': '', 'playerId': '', 'isID': false};
                                        if (isService) {
                                          accountInfo['email'] = emailControllers[pid]!.text;
                                        } else if (method[pid] == 0) {
                                          accountInfo['email'] = emailControllers[pid]!.text;
                                          accountInfo['password'] = passwordControllers[pid]!.text;
                                        } else {
                                          accountInfo['playerId'] = idControllers[pid]!.text;
                                          accountInfo['isID'] = true;
                                        }
                                        accountInfoList.add(accountInfo);
                                      }
                                      products.add({'productId': pid, 'qty': qty, 'accountInfoList': accountInfoList});
                                    }
                                    final orderData = {'userPhone': userPhone, 'products': products, 'status': 'delivered', 'createdAt': DateTime.now()};
                                    final orderRef = await FirebaseFirestore.instance.collection('orders').add(orderData);
                                    await FirebaseFirestore.instance.collection('users').doc(userPhone).update({'cartList': []});
                                    setState(() {
                                      UserData.data!['cartList'] = [];
                                    });
                                    if (mounted) {
                                      Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => OrderConfirmationScreen(paymentIds: [orderRef.id], isHasService: false, isSpecialRequests: false)));
                                    }
                                  },
                                  child: Text(
                                    'تأكيد الطلب',
                                    style: TextStyle(fontFamily: 'JannaR', color: Colors.white),
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 16),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              );
            },
          ),
        );
      },
    );
  }
}
