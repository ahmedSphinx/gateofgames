import 'dart:io';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:gateofgames/global/app_colors.dart';
import 'package:gateofgames/global/app_data.dart';
import 'package:flutter/material.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

import '../../global/constants.dart';
import '../../main.dart';

class OrderConfirmationScreen extends StatefulWidget {
  final String paymentId;
  final bool isHasService;
  final bool isSpecialRequests;
  const OrderConfirmationScreen({super.key, required this.paymentId, required this.isHasService, required this.isSpecialRequests});

  @override
  State<OrderConfirmationScreen> createState() => _OrderConfirmationScreenState();
}

class _OrderConfirmationScreenState extends State<OrderConfirmationScreen> {
  bool _isSubmitting = false;
  bool isLoading = true;
  List<Map<String, dynamic>> paymentsData = [];
  double totalAmount = 0.0;
  double totalAmountconst = 0.0;
  String vodafoneCashNumber = '+201030020158';
  String orangeNumber = '+201030020158';
  String etisalatNumber = '+201030020158';
  String _selectedPaymentType = 'wallet';
  String _selectedWallet = 'vodafone';
  String inst = 'ahmedabas1012@instapay';
  int usedCoins = 0;
  double discount = 0;
  File? _transferImage;
  var data = {};
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _fetchPaymentsAndProducts();
  }

  var coinValue = 1000; // Default fee if not provided
  var coinPrice = 100; // Default fee if not provided
  var feesOn = false; // Default fee if not provided
  var fee = {}; // Default fee if not provided
  Future<void> _fetchPaymentsAndProducts() async {
    paymentsData.clear();
    totalAmount = 0.0;
    FirebaseFirestore.instance.collection('settings').doc('payinfo').get().then((payInfoSnap) {
      if (payInfoSnap.exists) {
        final payInfoData = payInfoSnap.data()!;
        coinPrice = payInfoData['coinPrice'] ?? coinPrice;
        coinValue = payInfoData['coinValue'] ?? coinValue;
        vodafoneCashNumber = payInfoData['vodafoneCashNumber'] ?? vodafoneCashNumber;
        orangeNumber = payInfoData['orangeNumber'] ?? orangeNumber;
        etisalatNumber = payInfoData['etisalatNumber'] ?? etisalatNumber;
        inst = payInfoData['instapay'] ?? inst;
        // استخدام بيانات الدفع حسب الحاجة
      }
    });
    // جلب الطلب (واحد فقط)
    if (widget.isSpecialRequests) {
      isLoading = true;
      final orderSnap = await FirebaseFirestore.instance.collection('special_requests').doc(widget.paymentId).get();
      if (orderSnap.exists) {
        final orderData = orderSnap.data()!;
        var price = (orderData['totalPrice'] ?? 0.0).toDouble();
        var name = orderData['offerName'];
        var imageUrl = orderData['imageUrl'];

        paymentsData.add({'qty': 1, 'accountInfoList': orderData['accountInfoList'] ?? [], 'price': price, 'name': name, 'imageUrl': imageUrl});
        totalAmount += price * 1.0;
        totalAmountconst = totalAmount;
      }

      setState(() {
        isLoading = false;
      });
      return;
    } else {
      final orderSnap = await FirebaseFirestore.instance.collection('orders').doc(widget.paymentId).get();
      if (orderSnap.exists) {
        final orderData = orderSnap.data()!;
        data = {...orderData};
        final List products = orderData['products'] ?? [];
        for (final prod in products) {
          final productSnap = await FirebaseFirestore.instance.collection('products').doc(prod['productId']).get();
          double price = 0.0;
          String? name;
          String? imageUrl;
          Map<String, dynamic>? productData;
          if (productSnap.exists) {
            productData = productSnap.data()!;
            price = (productData['offerOn'] == true ? (productData['offerPrice'] ?? 0.0) : (productData['price'] ?? 0.0)).toDouble();
            name = productData['name'];
            imageUrl = productData['imageUrl'];
            Constarcts.myLoggingINS(productData);
            if (productData['feesOn'] == true && productData['fees'] != null) {
              if (prod['accountInfoList'] != null && prod['accountInfoList'].isNotEmpty && prod['accountInfoList'][0]['isID'] == productData['fees']['isId']) {
                fee = productData['fees'];
                feesOn = true;
              }
            }
            // Default fee if not provided
          }
          paymentsData.add({'productId': prod['productId'], 'qty': prod['qty'], 'accountInfoList': prod['accountInfoList'], 'price': price, 'name': name, 'imageUrl': imageUrl});
          totalAmount += price * ((prod['qty'] ?? 1).toDouble());
          if (productSnap.exists && productData != null && productData['feesOn'] == true && productData['fees'] != null && prod['accountInfoList'][0]['isID'] == productData['fees']['isId']) {
            totalAmount += (productData['fees']['price'] ?? 0.0).toDouble();
          }
          totalAmountconst = totalAmount;
        }
      }
      setState(() {
        isLoading = false;
      });
    }
  }

  var totalcoins = 0.0;
  @override
  Widget build(BuildContext context) {
    Future<bool> showExitWarning() async {
      bool shouldExit = false;

      await showDialog(
        context: context,
        builder: (context) => MediaQuery(
          data: MediaQuery.of(context).copyWith(textScaleFactor: .9),
          child: AlertDialog(
            title: Row(
              children: [
                Icon(Icons.warning, color: Colors.orange),
                const SizedBox(width: 8),
                Text(
                  'تحذير',
                  style: TextStyle(fontFamily: 'JannaR', color: Colors.orange, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            content: Text('إذا خرجت الآن سيتم حذف طلبك تلقائياً ولن يتم حفظ بيانات الدفع. هل أنت متأكد من الخروج؟', style: TextStyle(fontFamily: 'JannaR', fontSize: 16)),
            actions: [
              TextButton(
                child: Text('إلغاء', style: TextStyle(fontFamily: 'JannaR')),
                onPressed: () => Navigator.pop(context, false),
              ),
              TextButton(
                child: Text(
                  'خروج',
                  style: TextStyle(fontFamily: 'JannaR', color: Colors.red),
                ),
                onPressed: () async {
                  if (!widget.isSpecialRequests) {
                    await FirebaseFirestore.instance.collection('orders').doc(widget.paymentId).delete();
                  }
                  Navigator.of(context).pop(true); // Close dialog and allow pop
                },
              ),
            ],
          ),
        ),
      ).then((value) {
        if (value == true) shouldExit = true;
      });
      return shouldExit;
    }

    if (isLoading) {
      return WillPopScope(
        onWillPop: showExitWarning,
        child: Scaffold(
          appBar: AppBar(
            centerTitle: true,
            surfaceTintColor: AppColors.primary,
            backgroundColor: AppColors.primary,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
              onPressed: () async {
                if (await showExitWarning()) {
                  Navigator.of(context).pop();
                }
              },
            ),
            title: Text('اتمام الدفع', style: TextStyle(color: Colors.white, fontSize: 20)),
          ),
          body: const Center(child: CircularProgressIndicator()),
        ),
      );
    }
    Constarcts.myLoggingF(_selectedPaymentType == 'instapay' ? 'instapay' : _selectedWallet);
    Constarcts.myLoggingINS(data);

    return WillPopScope(
      onWillPop: showExitWarning,
      child: Scaffold(
        appBar: AppBar(
          centerTitle: true,
          surfaceTintColor: AppColors.primary,
          backgroundColor: AppColors.primary,

          title: Text(
            'اتمام الدفع',
            style: TextStyle(fontFamily: 'JannaR', color: Colors.white, fontSize: 20),
          ),
        ),
        body: MediaQuery(
          data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(1.0)),
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [_stepCircle(1, 'الدفع', true), _stepLine(), _stepCircle(2, 'رفع صورة التحويل', _transferImage != null), _stepLine(), _stepCircle(3, 'تأكيد', false)],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'ملخص الطلب',
                        style: TextStyle(fontSize: 14, fontFamily: 'JannaR', color: AppColors.primary, fontWeight: FontWeight.bold),
                      ),
                      Text(
                        'عدد المنتجات ${paymentsData.length}',
                        style: TextStyle(fontSize: 13, fontFamily: 'JannaR', color: AppColors.primary, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  Divider(thickness: 1, color: Colors.grey[200]),
                  if (!widget.isSpecialRequests)
                    ListView.separated(
                      shrinkWrap: true,
                      physics: NeverScrollableScrollPhysics(),
                      itemCount: paymentsData.length + (feesOn ? 1 : 0),
                      separatorBuilder: (context, idx) => Divider(thickness: 0.08.h, color: Colors.grey[200]),
                      itemBuilder: (context, idx) {
                        if (feesOn && idx == 0) {
                          return Card(
                            elevation: 1,
                            margin: EdgeInsets.symmetric(vertical: 0.3.h),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(1.h)),
                            child: Padding(
                              padding: EdgeInsets.symmetric(horizontal: 1.h, vertical: 0.5.h),
                              child: Row(
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(1.h),
                                    child: Container(
                                      width: 3.5.h,
                                      height: 3.5.h,
                                      color: Colors.amber[100],
                                      child: Icon(Icons.monetization_on_rounded, size: 1.8.h, color: Colors.amber[900]),
                                    ),
                                  ),
                                  SizedBox(width: 1.h),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          fee['isId'] ? 'رسموم إضافية علي الشحن بال ID' : 'رسموم إضافية علي الشحن بال Email ',
                                          style: TextStyle(fontFamily: 'JannaR', fontWeight: FontWeight.w700, fontSize: 1.3.h, color: AppColors.primary),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        SizedBox(height: 0.2.h),
                                        Text(
                                          '${fee['price'] ?? 0} ج.م',
                                          style: TextStyle(fontFamily: 'JannaR', fontSize: 1.1.h, color: Colors.blue[900], fontWeight: FontWeight.bold),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Container(
                                    padding: EdgeInsets.symmetric(horizontal: 0.8.h, vertical: 0.2.h),
                                    decoration: BoxDecoration(color: Colors.green[700], borderRadius: BorderRadius.circular(0.7.h)),
                                    child: Text(
                                      'x${1}',
                                      style: TextStyle(fontSize: 0.9.h, color: Colors.white, fontWeight: FontWeight.bold),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }
                        final p = paymentsData[idx - (feesOn ? 1 : 0)];
                        return Card(
                          elevation: 1,
                          margin: EdgeInsets.symmetric(vertical: 0.3.h),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(1.h)),
                          child: Padding(
                            padding: EdgeInsets.symmetric(horizontal: 1.h, vertical: 0.5.h),
                            child: Row(
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(1.h),
                                  child: p['imageUrl'] != null
                                      ? CachedNetworkImage(
                                          imageUrl: p['imageUrl'],
                                          width: 3.5.h,
                                          height: 3.5.h,
                                          fit: BoxFit.cover,
                                          placeholder: (context, url) => Container(
                                            width: 3.5.h,
                                            height: 3.5.h,
                                            color: Colors.grey[200],
                                            child: Icon(Icons.image, size: 1.8.h, color: Colors.grey[400]),
                                          ),
                                          errorWidget: (context, url, error) => Container(
                                            width: 3.5.h,
                                            height: 3.5.h,
                                            color: Colors.grey[200],
                                            child: Icon(Icons.broken_image, size: 1.8.h, color: Colors.grey[400]),
                                          ),
                                        )
                                      : Container(
                                          width: 3.5.h,
                                          height: 3.5.h,
                                          color: Colors.grey[200],
                                          child: Icon(Icons.image, size: 1.8.h, color: Colors.grey[400]),
                                        ),
                                ),
                                SizedBox(width: 1.h),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        p['name'] ?? '--',
                                        style: TextStyle(fontFamily: 'JannaR', fontWeight: FontWeight.w700, fontSize: 1.3.h, color: AppColors.primary),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      SizedBox(height: 0.2.h),
                                      Text(
                                        '${p['price']} ج',
                                        style: TextStyle(fontFamily: 'JannaR', fontSize: 1.1.h, color: Colors.blue[900], fontWeight: FontWeight.bold),
                                      ),
                                    ],
                                  ),
                                ),
                                Container(
                                  padding: EdgeInsets.symmetric(horizontal: 0.8.h, vertical: 0.2.h),
                                  decoration: BoxDecoration(color: Colors.green[700], borderRadius: BorderRadius.circular(0.7.h)),
                                  child: Text(
                                    'x${p['qty'] ?? 1}',
                                    style: TextStyle(fontSize: 0.9.h, color: Colors.white, fontWeight: FontWeight.bold),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    )
                  else
                    Column(
                      children: [
                        if ((paymentsData[0]['imageUrl'] ?? '').toString().isNotEmpty)
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 500),
                            curve: Curves.easeInOut,
                            margin: const EdgeInsets.only(bottom: 18),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              boxShadow: [BoxShadow(color: AppColors.primary.withOpacity(0.18), blurRadius: 18, offset: const Offset(0, 6))],
                            ),
                            child: Image.network(
                              paymentsData[0]['imageUrl'],
                              //height: 120,
                              width: double.infinity,
                              fit: BoxFit.fitWidth,
                              errorBuilder: (context, error, stackTrace) => const Icon(Icons.broken_image, size: 60, color: Colors.grey),
                              loadingBuilder: (context, child, loadingProgress) {
                                if (loadingProgress == null) return child;
                                return const SizedBox(height: 120, width: 120, child: Center(child: CircularProgressIndicator()));
                              },
                            ),
                          ),
                        // عنوان الطلب
                        Text(
                          paymentsData[0]['name']?.toString() ?? '',
                          style: const TextStyle(fontFamily: 'JannaR', fontWeight: FontWeight.bold, fontSize: 22, color: Color(0xFF222B45)),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  const SizedBox(height: 12),
                  Divider(thickness: 1, color: Colors.grey[200]),
                  const SizedBox(height: 2),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      Icon(Icons.payment, color: AppColors.primary, size: 18),
                      const SizedBox(width: 5),
                      Text(
                        'اختر نوع الدفع',
                        style: TextStyle(fontSize: 15, fontFamily: 'JannaR', fontWeight: FontWeight.bold, color: AppColors.primary),
                        textAlign: TextAlign.right,
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  AbsorbPointer(
                    absorbing: _isSubmitting,
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            _mainPaymentTypeCard('محفظة إلكترونية', 'wallet', Icons.account_balance_wallet, Colors.red[800]),
                            const SizedBox(width: 10),
                            _mainPaymentTypeCard('InstaPay', 'instapay', Icons.account_balance, Colors.blue),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (_selectedPaymentType == 'wallet') ...[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        Icon(Icons.account_balance_wallet, color: AppColors.primary, size: 16),
                        const SizedBox(width: 5),
                        Text(
                          'اختر المحفظة',
                          style: TextStyle(fontSize: 13, fontFamily: 'JannaR', color: AppColors.primary),
                          textAlign: TextAlign.right,
                        ),
                      ],
                    ),
                    const SizedBox(height: 7),
                    _isSubmitting
                        ? Center(child: CircularProgressIndicator())
                        : Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              _selectableWalletCard('فودافون كاش', 'vodafone', 'assets/images/vodafone-cash.png'),
                              const SizedBox(width: 7),
                              _selectableWalletCard('أورانج موني', 'orange', 'assets/images/orange-money.png'),
                              const SizedBox(width: 7),
                              _selectableWalletCard('اتصالات كاش', 'etisalat', 'assets/images/etisalat.webp'),
                            ],
                          ),
                    const SizedBox(height: 10),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 300),
                      child: Builder(
                        builder: (context) {
                          if (_selectedWallet == 'vodafone') {
                            return _walletDetailsCard('فودافون كاش', vodafoneCashNumber, 'assets/images/vodafone-cash.png', Colors.red[800]);
                          } else if (_selectedWallet == 'orange') {
                            return _walletDetailsCard('أورانج موني', orangeNumber, 'assets/images/orange-money.png', Colors.orange);
                          } else {
                            return _walletDetailsCard('اتصالات كاش', etisalatNumber, 'assets/images/etisalat.webp', Colors.green[800]);
                          }
                        },
                      ),
                    ),
                  ] else ...[
                    AnimatedSwitcher(duration: const Duration(milliseconds: 300), child: _instaPayDetailsCard()),
                  ],
                  const SizedBox(height: 12),
                  if (false)
                    IconButton(
                      onPressed: () {
                        UserData.fetchUser(UserData.data!['phone'] ?? '');
                        setState(() {});
                      },
                      icon: const Icon(Icons.edit),
                    ),
                  const SizedBox(height: 12),
                  if (!widget.isSpecialRequests)
                    if (!widget.isHasService)
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 400),
                        curve: Curves.easeInOut,
                        // height: useCoins ? 170 : 85,
                        width: double.infinity,
                        child: Column(
                          children: [
                            InkWell(
                              borderRadius: BorderRadius.circular(14),
                              onTap: () => _isSubmitting ? null : setState(() => useCoins = !useCoins),
                              child: Container(
                                padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 14),
                                margin: const EdgeInsets.only(bottom: 2),
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: Theme.of(context).colorScheme.brightness == Brightness.dark
                                        ? [Colors.orangeAccent.withOpacity(0.18), Colors.orange[200]!]
                                        : [Colors.orangeAccent.withOpacity(0.18), Colors.orange[50]!],

                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  ),
                                  borderRadius: BorderRadius.circular(14),
                                  boxShadow: [BoxShadow(color: Colors.orange.withOpacity(0.13), blurRadius: 7, offset: const Offset(0, 3))],
                                  border: Border.all(color: Colors.orangeAccent, width: 1),
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Row(
                                      children: [
                                        Icon(Icons.stars, color: Theme.of(context).colorScheme.brightness == Brightness.dark ? Colors.white : Colors.orange[900], size: 22),
                                        const SizedBox(width: 8),
                                        Text(
                                          'استخدم عملات الخصم',
                                          style: TextStyle(
                                            fontSize: 15,
                                            fontFamily: 'JannaR',
                                            color: Theme.of(context).colorScheme.brightness == Brightness.dark ? Colors.white : Colors.orange[900],
                                            fontWeight: FontWeight.bold,
                                            letterSpacing: 0.2,
                                          ),
                                        ),
                                      ],
                                    ),
                                    Switch(
                                      value: useCoins,
                                      activeColor: Colors.deepOrange,
                                      inactiveThumbColor: Colors.grey,
                                      inactiveTrackColor: Colors.grey[300],
                                      activeTrackColor: Colors.orange[400],
                                      onChanged: _isSubmitting
                                          ? null
                                          : (value) {
                                              setState(() {
                                                useCoins = value;
                                                // Calculate the discount based on coins: every coinValue coins = coinPrice EGP discount, minimum coinValue coins
                                                if (useCoins) {
                                                  int coins = UserData.data!['coins'] ?? 0;
                                                  if (coins >= coinValue) {
                                                    usedCoins = (coins ~/ coinValue) * coinValue;
                                                    discount = (usedCoins ~/ coinValue) * coinPrice.toDouble();
                                                    // إذا كان الخصم أكبر من المبلغ المستحق، يتم ضبط الخصم ليكون مساوي للمبلغ فقط
                                                    if (discount > totalAmountconst) {
                                                      discount = totalAmountconst;
                                                      usedCoins = ((discount / coinPrice) * coinValue).toInt();
                                                      totalcoins = usedCoins.toDouble();
                                                    }
                                                    totalAmount = (totalAmountconst - discount).clamp(0, double.infinity);
                                                    Constarcts.myLoggingF('coinValue: $coinValue');
                                                    Constarcts.myLoggingF('coinPrice: $coinPrice');
                                                    Constarcts.myLoggingF('discount: $discount');
                                                  } else {
                                                    totalcoins = 0.0;
                                                  }
                                                } else {
                                                  totalAmount = totalAmountconst;
                                                }
                                              });
                                            },
                                    ),
                                  ],
                                ),
                              ),
                            ),

                            AnimatedSwitcher(
                              duration: const Duration(milliseconds: 350),
                              child: useCoins
                                  ? Padding(
                                      padding: const EdgeInsets.only(top: 10),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.center,
                                        children: [
                                          Padding(
                                            padding: const EdgeInsets.only(top: 6, bottom: 2),
                                            child: Text(
                                              'الحد الأدنى للنقاط ليك يستخدم كا خصم هو $coinValue عملة + كل $coinValue = $coinPrice جنيه خصم من اجمالي الحساب',
                                              style: TextStyle(fontSize: 12, fontFamily: 'JannaR', color: Colors.orange[900], fontWeight: FontWeight.w500),
                                              textAlign: TextAlign.center,
                                            ),
                                          ),
                                          Row(
                                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                            children: [
                                              Row(
                                                children: [
                                                  Icon(Icons.account_balance_wallet, color: Colors.green[700], size: 20),
                                                  const SizedBox(width: 6),
                                                  Text(
                                                    'رصيد عملاتك المتاح',
                                                    style: TextStyle(fontSize: 14, fontFamily: 'JannaR', color: Colors.green[900], fontWeight: FontWeight.bold, letterSpacing: 0.2),
                                                  ),
                                                ],
                                              ),
                                              Container(
                                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                                decoration: BoxDecoration(
                                                  color: Colors.green[100],
                                                  borderRadius: BorderRadius.circular(8),
                                                  boxShadow: [BoxShadow(color: Colors.green.withOpacity(0.08), blurRadius: 3, offset: const Offset(0, 1))],
                                                ),
                                                child: Row(
                                                  children: [
                                                    Icon(Icons.stars, color: Colors.orange[800], size: 18),
                                                    const SizedBox(width: 3),
                                                    Text(
                                                      '${UserData.data!['coins']}',
                                                      style: TextStyle(fontSize: 16, fontFamily: 'JannaR', color: Colors.green[800], fontWeight: FontWeight.bold, letterSpacing: 0.3),
                                                    ),
                                                    const SizedBox(width: 3),
                                                    Text(
                                                      'عملة',
                                                      style: TextStyle(fontSize: 13, fontFamily: 'JannaR', color: Colors.green[800], fontWeight: FontWeight.bold),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 8),
                                          Container(
                                            width: double.infinity,
                                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                            decoration: BoxDecoration(
                                              color: Colors.green[100]!.withOpacity(0.6),
                                              borderRadius: BorderRadius.circular(8),
                                              boxShadow: [BoxShadow(color: Colors.green.withOpacity(0.02), blurRadius: 3, offset: Offset(0, 1))],
                                            ),
                                            child: Wrap(
                                              alignment: WrapAlignment.center,
                                              crossAxisAlignment: WrapCrossAlignment.center,
                                              spacing: 4,
                                              children: [
                                                Text(
                                                  'السعر الاجمالى $totalAmountconst - ',
                                                  textAlign: TextAlign.center,
                                                  style: TextStyle(fontSize: 16, fontFamily: 'JannaR', color: Colors.green[800], fontWeight: FontWeight.bold, letterSpacing: 0.3),
                                                ),
                                                Text(
                                                  '$discount جنيه خصم',
                                                  textAlign: TextAlign.center,
                                                  style: TextStyle(fontSize: 16, fontFamily: 'JannaR', color: Colors.orange[800], fontWeight: FontWeight.bold, letterSpacing: 0.3),
                                                ),
                                                Text(
                                                  ' = ',
                                                  textAlign: TextAlign.center,
                                                  style: TextStyle(fontSize: 16, fontFamily: 'JannaR', color: Colors.black, fontWeight: FontWeight.bold, letterSpacing: 0.3),
                                                ),
                                                Text(
                                                  ' ${totalAmountconst - discount} جنيه ',
                                                  textAlign: TextAlign.center,
                                                  style: TextStyle(fontSize: 16, fontFamily: 'JannaR', color: Colors.green[800], fontWeight: FontWeight.bold, letterSpacing: 0.3),
                                                ),
                                              ],
                                            ),
                                          ),
                                          Text(
                                            'سيتم خصم النقاط تلقائياً من قيمة الطلب عند التأكيد.',
                                            style: TextStyle(fontSize: 13, fontFamily: 'JannaR', color: Colors.grey[700]),
                                            textAlign: TextAlign.center,
                                          ),
                                        ],
                                      ),
                                    )
                                  : const SizedBox.shrink(),
                            ),
                          ],
                        ),
                      ),
                  const SizedBox(height: 10),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 14),
                    margin: const EdgeInsets.only(bottom: 2),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: Theme.of(context).colorScheme.brightness == Brightness.dark ? [Colors.greenAccent.withOpacity(0.18), Colors.green[200]!] : [Colors.greenAccent.withOpacity(0.18), Colors.green[50]!],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: [BoxShadow(color: Colors.green.withOpacity(0.13), blurRadius: 7, offset: Offset(0, 3))],
                      border: Border.all(color: Colors.greenAccent, width: 1),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.attach_money, color: Colors.green[800], size: 22),
                            const SizedBox(width: 6),
                            Text(
                              'المجموع',
                              style: TextStyle(fontSize: 14, fontFamily: 'JannaR', color: Colors.green[900], fontWeight: FontWeight.bold, letterSpacing: 0.2),
                            ),
                          ],
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.green[100],
                            borderRadius: BorderRadius.circular(8),
                            boxShadow: [BoxShadow(color: Colors.green.withOpacity(0.08), blurRadius: 3, offset: Offset(0, 1))],
                          ),
                          child: Text(
                            '$totalAmount جنيه',
                            style: TextStyle(fontSize: 16, fontFamily: 'JannaR', color: Theme.of(context).colorScheme.primary, fontWeight: FontWeight.bold, letterSpacing: 0.3),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'بعد الدفع، قم برفع صورة التحويل لتأكيد العملية',
                    style: TextStyle(fontSize: 1.3.h, fontFamily: 'JannaR', color: Theme.of(context).colorScheme.onSurface.withOpacity(0.8), fontWeight: FontWeight.w500),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 10),
                  Card(
                    elevation: 1,
                    color: Theme.of(context).colorScheme.surface,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        children: [
                          _transferImage == null
                              ? SizedBox(
                                  width: double.infinity,
                                  child: ElevatedButton.icon(
                                    icon: Icon(Icons.image, color: Colors.white),
                                    label: Text(
                                      'رفع صورة التحويل',
                                      style: TextStyle(fontFamily: 'JannaR', fontSize: 15, color: Colors.white),
                                    ),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: AppColors.primary,
                                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                    ),
                                    onPressed: _isSubmitting
                                        ? null
                                        : () async {
                                            showModalBottomSheet(
                                              context: context,
                                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
                                              builder: (context) => SafeArea(
                                                child: Column(
                                                  mainAxisSize: MainAxisSize.min,
                                                  children: [
                                                    ListTile(
                                                      leading: Icon(Icons.camera_alt, color: AppColors.primary),
                                                      title: Text('التقاط صورة بالكاميرا', style: TextStyle(fontFamily: 'JannaR')),
                                                      onTap: () async {
                                                        Navigator.pop(context);
                                                        final pickedFile = await _picker.pickImage(source: ImageSource.camera);
                                                        if (pickedFile != null) {
                                                          setState(() {
                                                            _transferImage = File(pickedFile.path);
                                                          });
                                                        }
                                                      },
                                                    ),
                                                    ListTile(
                                                      leading: Icon(Icons.photo_library, color: AppColors.primary),
                                                      title: Text('اختيار صورة من المعرض', style: TextStyle(fontFamily: 'JannaR')),
                                                      onTap: () async {
                                                        Navigator.pop(context);
                                                        final pickedFile = await _picker.pickImage(source: ImageSource.gallery);
                                                        if (pickedFile != null) {
                                                          setState(() {
                                                            _transferImage = File(pickedFile.path);
                                                          });
                                                        }
                                                      },
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            );
                                          },
                                  ),
                                )
                              : Column(
                                  children: [
                                    GestureDetector(
                                      onTap: () => showDialog(
                                        context: context,
                                        builder: (_) => Dialog(
                                          child: InteractiveViewer(
                                            child: ClipRRect(borderRadius: BorderRadius.circular(10), child: Image.file(_transferImage!, height: 250)),
                                          ),
                                        ),
                                      ),
                                      child: Hero(
                                        tag: 'transferImage',
                                        child: ClipRRect(borderRadius: BorderRadius.circular(10), child: Image.file(_transferImage!, height: 80)),
                                      ),
                                    ),
                                    if (!_isSubmitting)
                                      TextButton.icon(
                                        icon: Icon(Icons.delete, color: Colors.red),
                                        label: Text('حذف الصورة', style: TextStyle(fontFamily: 'JannaR', fontSize: 13)),
                                        onPressed: _isSubmitting ? null : () => setState(() => _transferImage = null),
                                      ),
                                  ],
                                ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 300),
                    child: _isSubmitting
                        ? Center(child: CircularProgressIndicator())
                        : _transferImage == null
                        ? SizedBox.shrink()
                        : SizedBox(
                            width: double.infinity,
                            child: AnimatedScale(
                              scale: 1.0,
                              duration: const Duration(milliseconds: 350),
                              child: ElevatedButton.icon(
                                icon: Icon(Icons.check_circle, color: Colors.white),
                                label: Text(
                                  'تأكيد الدفع',
                                  style: TextStyle(fontFamily: 'JannaR', fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.primary,
                                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                ),
                                onPressed: _isSubmitting
                                    ? null
                                    : () async {
                                        setState(() => _isSubmitting = true);
                                        String? imageUrl;
                                        try {
                                          final storageRef = FirebaseStorage.instance.ref().child('transfers/group_${DateTime.now().millisecondsSinceEpoch}.jpg');
                                          await storageRef.putFile(_transferImage!);
                                          imageUrl = await storageRef.getDownloadURL();
                                        } catch (e) {
                                          setState(() => _isSubmitting = false);
                                          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('حدث خطأ أثناء رفع الصورة: $e')));
                                          return;
                                        }
                                        if (!widget.isSpecialRequests) {
                                          final userPhone = UserData.data?['phone'];
                                          await FirebaseFirestore.instance.collection('orders').doc(widget.paymentId).update({
                                            'transferImage': imageUrl,
                                            'useCoins': useCoins,
                                            'usedCoins': useCoins ? usedCoins : 0,
                                            'status': 'pending_review',
                                            'totalAmount': totalAmount,
                                            'confirmedAt': DateTime.now(),
                                            'paymentMethod': _selectedPaymentType == 'instapay' ? 'instapay' : _selectedWallet,
                                            'userPhone': userPhone,
                                            'costPrice': 0.0,
                                            'isService': widget.isHasService,
                                          });
                                        } else {
                                          await FirebaseFirestore.instance.collection('special_requests').doc(widget.paymentId).update({
                                            'isService': widget.isHasService,
                                            'transferImage': imageUrl,
                                            'status': 'paid',
                                            'paymentMethod': _selectedPaymentType == 'instapay' ? 'instapay' : _selectedWallet,
                                            'costPrice': 0.0,
                                          });
                                        }
                                        setState(() => _isSubmitting = false);
                                        showDialog(
                                          context: context,
                                          barrierDismissible: false,
                                          builder: (context) => WillPopScope(
                                            onWillPop: () async => false,
                                            child: MediaQuery(
                                              data: MediaQuery.of(context).copyWith(textScaleFactor: .9),
                                              child: AlertDialog(
                                                backgroundColor: Theme.of(context).colorScheme.surface,
                                                title: Row(
                                                  children: [
                                                    Icon(Icons.check_circle, color: Theme.of(context).colorScheme.secondary),
                                                    const SizedBox(width: 8),
                                                    Text(
                                                      'تم إرسال بيانات الدفع',
                                                      style: TextStyle(fontFamily: 'JannaR', fontSize: 18, color: Theme.of(context).colorScheme.secondary),
                                                    ),
                                                  ],
                                                ),
                                                content: Text(
                                                  'سيتم مراجعة الدفع وتأكيد الطلبات قريباً.',
                                                  style: TextStyle(fontFamily: 'JannaR', fontSize: 14, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7)),
                                                ),
                                                actions: [
                                                  TextButton(
                                                    child: Text(
                                                      'حسناً',
                                                      style: TextStyle(fontFamily: 'JannaR', fontSize: 13, color: Theme.of(context).colorScheme.primary),
                                                    ),
                                                    onPressed: () async {
                                                      final db = FirebaseFirestore.instance;
                                                      final userRef = db.collection('users').doc(UserData.data!['phone']);
                                                      try {
                                                        await userRef.update({'ordersCount': FieldValue.increment(1)});
                                                        if (widget.isSpecialRequests) {
                                                          await userRef.update({'specialOrderStatus': 'paid'});
                                                        }
                                                        await UserData.fetchUser(UserData.data!['phone'] ?? '');
                                                        setState(() {});
                                                      } catch (e) {
                                                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('حدث خطأ أثناء تحديث بيانات المستخدم: $e')));
                                                      }
                                                      // Robust navigation: pop all dialogs/screens up to the main screen
                                                      if (widget.isSpecialRequests) {
                                                        Navigator.of(context).pushAndRemoveUntil(MaterialPageRoute(builder: (context) => MyApp()), (route) => false);
                                                      } else {
                                                        Navigator.of(context).popUntil((route) => route.isFirst);
                                                      }
                                                    },
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        );
                                      },
                              ),
                            ),
                          ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  var useCoins = false;
  Future<void> applyCoinsOnPurchase(String phone, int usedCoins) async {
    final db = FirebaseFirestore.instance;
    final userRef = db.collection('users').doc(phone);

    await userRef.update({'coins': FieldValue.increment(-usedCoins)});
  }

  Widget _mainPaymentTypeCard(String label, String value, IconData icon, Color? color) {
    final isSelected = _selectedPaymentType == value;
    return GestureDetector(
      onTap: () => setState(() => _selectedPaymentType = value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeInOut,
        decoration: BoxDecoration(
          border: Border.all(color: isSelected ? AppColors.primary : Colors.grey, width: isSelected ? 2.5 : 1),
          borderRadius: BorderRadius.circular(2.h),
          color: isSelected ? AppColors.primary.withOpacity(0.13) : Colors.white,
          boxShadow: isSelected ? [BoxShadow(color: AppColors.primary.withOpacity(0.08), blurRadius: 8, offset: Offset(0, 2))] : [],
        ),
        padding: EdgeInsets.symmetric(horizontal: 3.5.w, vertical: 2.h),
        child: Column(
          children: [
            Icon(icon, size: 5.h, color: isSelected ? AppColors.primary : color ?? Colors.grey),
            SizedBox(height: 0.7.h),
            Text(
              label,
              style: TextStyle(fontFamily: 'JannaR', fontSize: 2.h, color: isSelected ? AppColors.primary : Colors.black, fontWeight: isSelected ? FontWeight.bold : FontWeight.normal, letterSpacing: 0.1),
            ),
            if (isSelected)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Icon(Icons.check_circle, color: AppColors.primary, size: 2.2.h),
              ),
          ],
        ),
      ),
    );
  }

  Widget _selectableWalletCard(String label, String value, String asset) {
    final isSelected = _selectedWallet == value;
    return GestureDetector(
      onTap: () => setState(() => _selectedWallet = value),
      child: Container(
        decoration: BoxDecoration(
          border: Border.all(color: isSelected ? AppColors.primary : Colors.grey, width: isSelected ? 2 : 1),
          borderRadius: BorderRadius.circular(2.h),
          color: isSelected ? AppColors.primary.withOpacity(0.08) : Colors.white,
        ),
        padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 1.2.h),
        child: Column(
          children: [
            Image.asset(asset, width: 4.5.h, height: 4.5.h),
            SizedBox(height: 0.5.h),
            Text(
              label,
              style: TextStyle(fontFamily: 'JannaR', fontSize: 1.5.h, color: isSelected ? AppColors.primary : Colors.black),
            ),
          ],
        ),
      ),
    );
  }

  Widget _walletDetailsCard(String label, String number, String asset, Color? color) {
    return Card(
      color: color?.withOpacity(0.08) ?? Colors.grey[50],
      child: Padding(
        padding: EdgeInsets.all(2.h),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset(asset, width: 4.h, height: 4.h),
                SizedBox(width: 1.h),
                Text(
                  'رقم $label',
                  style: TextStyle(fontSize: 2.2.h, fontFamily: 'JannaR'),
                ),
              ],
            ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Builder(
                  builder: (context) => IconButton(
                    icon: Icon(Icons.copy, size: 3.5.h, color: Colors.white),
                    tooltip: 'نسخ الرقم',
                    onPressed: () async {
                      await Clipboard.setData(ClipboardData(text: number));
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('تم نسخ الرقم')));
                    },
                  ),
                ),
                SelectableText(
                  number,
                  textDirection: TextDirection.ltr,
                  style: TextStyle(
                    fontSize: 2.7.h,
                    color: asset.contains('orange') ? Theme.of(context).colorScheme.onSurface.withOpacity(0.8) : const Color.fromARGB(255, 38, 101, 40),
                    fontWeight: FontWeight.bold,
                    fontFamily: 'JannaR',
                  ),
                ),
              ],
            ),
            SizedBox(height: 1.h),
            Text(
              'المبلغ المطلوب: $totalAmount جنيه',
              style: TextStyle(fontSize: 2.1.h, fontFamily: 'JannaR', color: Theme.of(context).colorScheme.onSurface.withOpacity(0.8)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _instaPayDetailsCard() {
    var inst = 'ahmedabas1012@instapay';
    return Card(
      color: Colors.blue[50],
      child: Padding(
        padding: EdgeInsets.all(2.h),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.account_balance_wallet, color: Colors.blue, size: 4.h),
                SizedBox(width: 1.h),
                Text(
                  'InstaPay',
                  style: TextStyle(fontSize: 2.2.h, fontFamily: 'JannaR'),
                ),
              ],
            ),
            SizedBox(height: 1.h),
            Text(
              'ارسل المبلغ إلى رقم الحساب',
              style: TextStyle(fontSize: 2.1.h, fontFamily: 'JannaR', color: Colors.blue),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Builder(
                  builder: (context) => IconButton(
                    icon: Icon(Icons.copy, size: 3.5.h, color: Colors.black54),
                    tooltip: 'نسخ الرقم',
                    onPressed: () async {
                      await Clipboard.setData(ClipboardData(text: inst));
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('تم نسخ الرقم')));
                    },
                  ),
                ),
                Expanded(
                  child: Text(
                    inst,
                    textDirection: TextDirection.ltr,
                    maxLines: 3,
                    style: TextStyle(fontSize: 2.8.h, fontFamily: 'JannaR', color: Colors.blueAccent, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
            SizedBox(height: 1.h),
            Text(
              'المبلغ المطلوب: $totalAmount جنيه',
              style: TextStyle(fontSize: 2.1.h, fontFamily: 'JannaR', color: Colors.black),
            ),
          ],
        ),
      ),
    );
  }

  Widget _stepCircle(int step, String label, bool done) {
    return Column(
      children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: done
                ? LinearGradient(colors: [Colors.green.shade400, Colors.green.shade700], begin: Alignment.topLeft, end: Alignment.bottomRight)
                : LinearGradient(colors: [Colors.grey.shade200, Colors.grey.shade400], begin: Alignment.topLeft, end: Alignment.bottomRight),
            boxShadow: done ? [BoxShadow(color: Colors.green.withOpacity(0.18), blurRadius: 8, offset: Offset(0, 2))] : [],
          ),
          width: 38,
          height: 38,
          child: Center(
            child: done
                ? Icon(Icons.check, color: Colors.white, size: 22)
                : Text(
                    '$step',
                    style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold, fontFamily: 'JannaR', fontSize: 18),
                  ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          label,
          style: TextStyle(fontSize: 13, fontFamily: 'JannaR', color: done ? Colors.green.shade700 : Colors.grey[700], fontWeight: done ? FontWeight.bold : FontWeight.normal),
        ),
      ],
    );
  }

  Widget _stepLine() {
    return Container(width: 32, height: 2, color: Colors.grey[300], margin: EdgeInsets.symmetric(horizontal: 4));
  }
}
