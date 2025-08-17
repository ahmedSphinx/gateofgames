/* import 'dart:developer';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:gateofgames/global/app_colors.dart';
import 'package:gateofgames/global/user_data.dart';
import 'package:flutter/material.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:webview_flutter/webview_flutter.dart';

import 'package:gateofgames/service/paymob_service.dart';

class OrderConfirmationScreenn extends StatefulWidget {
  final List<String> paymentIds;
  final bool isHasService;
  const OrderConfirmationScreenn({super.key, required this.paymentIds, required this.isHasService});

  @override
  State<OrderConfirmationScreenn> createState() => _OrderConfirmationScreennState();
}

class _OrderConfirmationScreennState extends State<OrderConfirmationScreenn> {
  bool isLoading = true;
  List<Map<String, dynamic>> paymentsData = [];
  double totalAmount = 0.0;
  String? authToken;
  int? _paymentOrderId;
  String? paymentKeyToken;
  //String? integrationIdWW = PaymobService.integrationId; = PaymobService.integrationId;
  String? _selectedPaymobMethod;

  @override
  void initState() {
    super.initState();
    _fetchPaymentsAndProducts().then((value) => sums());
  }

  sums() async {
    authToken = await PaymobService.getAuthToken();
    if (authToken != null && authToken!.isNotEmpty && totalAmount > 0) {
      _paymentOrderId = await PaymobService.createOrder(authToken!, (totalAmount * 100).toInt(), [
        ...paymentsData.map((e) => {'name': e['name'], 'amount_cents': (e['price'] * 100).toString(), 'quantity': (e['qty'] ?? 1).toString(), 'description': e['description'] ?? 'description123'}),
      ]);
      Constarcts.myLoggingF(_paymentOrderId.toString());
    }
  }

  Future<void> _fetchPaymentsAndProducts() async {
    paymentsData.clear();
    totalAmount = 0.0;
    // جلب الطلب (واحد فقط)
    final orderSnap = await FirebaseFirestore.instance.collection('orders').doc(widget.paymentIds.first).get();
    if (orderSnap.exists) {
      final orderData = orderSnap.data()!;
      final List products = orderData['products'] ?? [];
      for (final prod in products) {
        final productSnap = await FirebaseFirestore.instance.collection('products').doc(prod['productId']).get();
        double price = 0.0;
        String? name;
        String? imageUrl;
        if (productSnap.exists) {
          final productData = productSnap.data()!;
          price = (productData['offerOn'] == true ? (productData['offerPrice'] ?? 0.0) : (productData['price'] ?? 0.0)).toDouble();
          name = productData['name'];
          imageUrl = productData['imageUrl'];
        }
        paymentsData.add({'productId': prod['productId'], 'qty': prod['qty'], 'accountInfoList': prod['accountInfoList'], 'price': price, 'name': name, 'imageUrl': imageUrl});
        totalAmount += price * ((prod['qty'] ?? 1).toDouble());
      }
    }
    setState(() {
      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    Future<bool> showExitWarning() async {
      bool shouldExit = false;
      await showDialog(
        context: context,
        builder: (context) => AlertDialog(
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
                for (String paymentId in widget.paymentIds) {
                  await FirebaseFirestore.instance.collection('orders').doc(paymentId).delete();
                }
                Navigator.of(context).pop(true); // Close dialog and allow pop
              },
            ),
          ],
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
        body: MediaQuery(
          data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(1.0)),
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // ملخص الطلب في GridView
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'عدد المنتجات: ${paymentsData.length}',
                        style: TextStyle(fontSize: 15, fontFamily: 'JannaR', color: AppColors.primary, fontWeight: FontWeight.bold),
                      ),
                      Text(
                        'ملخص الطلب',
                        style: TextStyle(fontSize: 16, fontFamily: 'JannaR', color: AppColors.primary, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Divider(thickness: 1, color: Colors.grey[200]),
                  ListView.separated(
                    shrinkWrap: true,
                    physics: NeverScrollableScrollPhysics(),
                    itemCount: paymentsData.length,
                    separatorBuilder: (context, idx) => Divider(thickness: 0.1.h, color: Colors.grey[200]),
                    itemBuilder: (context, idx) {
                      final p = paymentsData[idx];
                      return Card(
                        elevation: 2,
                        margin: EdgeInsets.symmetric(vertical: 0.5.h),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(1.2.h)),
                        child: Padding(
                          padding: EdgeInsets.symmetric(horizontal: 1.2.h, vertical: 0.7.h),
                          child: Row(
                            children: [
                              Stack(
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(1.2.h),
                                    child: p['imageUrl'] != null
                                        ? Image .network(p['imageUrl'], width: 4.2.h, height: 4.2.h, fit: BoxFit.cover)
                                        : Container(
                                            width: 4.2.h,
                                            height: 4.2.h,
                                            color: Colors.grey[200],
                                            child: Icon(Icons.image, size: 2.2.h, color: Colors.grey[400]),
                                          ),
                                  ),
                                  Positioned(
                                    right: -4,
                                    top: -4,
                                    child: Container(
                                      padding: EdgeInsets.symmetric(horizontal: 1.2.h, vertical: 0.3.h),
                                      decoration: BoxDecoration(color: Colors.green[700], borderRadius: BorderRadius.circular(1.h)),
                                      child: Text(
                                        'x${p['qty'] ?? 1}',
                                        style: TextStyle(fontSize: 1.1.h, color: Colors.white, fontWeight: FontWeight.bold),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(width: 1.2.h),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      p['name'] ?? '--',
                                      style: TextStyle(fontFamily: 'JannaR', fontWeight: FontWeight.w700, fontSize: 1.7.h, color: AppColors.primary),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    SizedBox(height: 0.3.h),
                                    Text(
                                      '${p['price']} ج',
                                      style: TextStyle(fontFamily: 'JannaR', fontSize: 1.3.h, color: Colors.blue[900], fontWeight: FontWeight.bold),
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
                  const SizedBox(height: 12),
                  Divider(thickness: 1, color: Colors.grey[200]),
                  const SizedBox(height: 4),
                  // Section title and subtitle
                  Padding(
                    padding: EdgeInsets.symmetric(vertical: 8.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Text(
                          'اختر طريقة الدفع عبر Paymob',
                          style: TextStyle(fontSize: 2.3.h, fontWeight: FontWeight.bold, color: AppColors.primary, fontFamily: 'JannaR'),
                        ),
                        SizedBox(height: 0.7.h),
                        Text(
                          'يمكنك الدفع عبر المحفظة الإلكترونية أو البطاقة البنكية/أونلاين',
                          style: TextStyle(fontSize: 1.6.h, color: Colors.grey[700], fontFamily: 'JannaR'),
                        ),
                      ],
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Expanded(
                        child: _paymobMethodCard(
                          label: 'محفظة إلكترونية',
                          value: PaymobService.walletIntegrationId,
                          icon: Icons.account_balance_wallet,
                          color: Colors.deepPurple,
                          description: 'ادفع عبر محفظتك الإلكترونية (فودافون، اتصالات، الخ)',
                        ),
                      ),
                      Container(
                        height: 7.h,
                        width: 1.2.w,
                        margin: EdgeInsets.symmetric(horizontal: 2.w),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(colors: [Colors.greenAccent, Colors.deepPurpleAccent], begin: Alignment.topCenter, end: Alignment.bottomCenter),
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      Expanded(
                        child: _paymobMethodCard(
                          label: 'بطاقة بنكية/أونلاين',
                          value: PaymobService.integrationId,
                          icon: Icons.credit_card,
                          color: Colors.green[700],
                          description: 'ادفع عبر بطاقة بنكية أو أونلاين (Visa/Mastercard)',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Card(
                    color: Colors.green[50],
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(2.h)),
                    child: Padding(
                      padding: EdgeInsets.all(2.h),
                      child: Column(
                        children: [
                          Icon(_selectedPaymobMethod == PaymobService.walletIntegrationId ? Icons.account_balance_wallet : Icons.credit_card, color: Colors.green, size: 4.h),
                          SizedBox(height: 1.h),
                          Text(
                            _selectedPaymobMethod == PaymobService.walletIntegrationId ? 'الدفع عبر المحفظة الإلكترونية' : 'الدفع عبر بطاقة بنكية/أونلاين',
                            style: TextStyle(fontSize: 2.2.h, fontFamily: 'JannaR'),
                          ),
                          SizedBox(height: 1.h),
                          Text(
                            _selectedPaymobMethod == PaymobService.walletIntegrationId
                                ? 'سيتم تحويلك لبوابة الدفع لإتمام الدفع عبر محفظتك الإلكترونية.'
                                : 'سيتم تحويلك لبوابة الدفع لإتمام الدفع عبر بطاقة بنكية أو أونلاين.',
                            style: TextStyle(fontSize: 2.1.h, fontFamily: 'JannaR', color: Colors.green[800]),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
                    margin: const EdgeInsets.only(bottom: 2),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(colors: [Colors.greenAccent.withOpacity(0.18), Colors.green[50]!, Colors.white], begin: Alignment.topLeft, end: Alignment.bottomRight),
                      borderRadius: BorderRadius.circular(18),
                      boxShadow: [BoxShadow(color: Colors.green.withOpacity(0.13), blurRadius: 10, offset: Offset(0, 4))],
                      border: Border.all(color: Colors.greenAccent, width: 1.2),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.attach_money, color: Colors.green[800], size: 28),
                            const SizedBox(width: 8),
                            Text(
                              'المجموع:',
                              style: TextStyle(fontSize: 17, fontFamily: 'JannaR', color: Colors.green[900], fontWeight: FontWeight.bold, letterSpacing: 0.2),
                            ),
                          ],
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          decoration: BoxDecoration(
                            color: Colors.green[100],
                            borderRadius: BorderRadius.circular(10),
                            boxShadow: [BoxShadow(color: Colors.green.withOpacity(0.08), blurRadius: 4, offset: Offset(0, 2))],
                          ),
                          child: Text(
                            '$totalAmount جنيه',
                            style: TextStyle(fontSize: 20, fontFamily: 'JannaR', color: Colors.green[800], fontWeight: FontWeight.bold, letterSpacing: 0.3),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      icon: Icon(Icons.credit_card, color: Colors.white),
                      label: Text(
                        'تأكيد الدفع عبر Paymob',
                        style: TextStyle(fontFamily: 'JannaR', fontSize: 19, fontWeight: FontWeight.bold, color: Colors.white),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        padding: const EdgeInsets.symmetric(horizontal: 36, vertical: 18),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                      onPressed: () async {
                        try {
                          //   await PaymobService.startPayment((totalAmount * 100).toInt(), userPhone); // Pass selected integrationId via global var

                          /*  */
                          PaymobService.getPaymentKey(token: authToken!, orderId: _paymentOrderId!, amountCents: (totalAmount * 100).toInt(), userdatas: UserData.data!, integrationIdWW: _selectedPaymobMethod!).then((
                            value,
                          ) {
                            paymentKeyToken = value;
                            var controller = WebViewController()
                              ..setJavaScriptMode(JavaScriptMode.unrestricted)
                              ..setNavigationDelegate(
                                NavigationDelegate(
                                  onProgress: (int progress) {
                                    // Update loading bar.
                                  },
                                  onPageStarted: (String url) {
                                    Constarcts.myLoggingF('onPageStarted $url');
                                  },
                                  onPageFinished: (String url) {
                                    Constarcts.myLoggingF('onPageFinished $url');
                                    if (url.contains('success')) {
                                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('تم الدفع بنجاح عبر Paymob')));
                                    } else if (url.contains('fail')) {
                                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('فشل الدفع عبر Paymob')));
                                    }
                                  },
                                  onHttpError: (HttpResponseError error) {
                                    Constarcts.myLoggingF('onHttpError $error');
                                    Constarcts.myLoggingINS(error);
                                    Constarcts.myLoggingF('onHttpError ${error.response}');
                                    Constarcts.myLoggingF('onHttpError ${error.request}');
                                  },
                                  onWebResourceError: (WebResourceError error) {
                                    Constarcts.myLoggingF('onWebResourceError ${error.errorCode}');
                                    Constarcts.myLoggingF('onWebResourceError ${error.errorType}');
                                    Constarcts.myLoggingF('onWebResourceError ${error.description}');
                                    Constarcts.myLoggingINS(error);
                                  },
                                  onNavigationRequest: (NavigationRequest request) {
                                    Constarcts.myLoggingF('onNavigationRequest ${request.url}');
                                    if (request.url.startsWith('https://www.youtube.com/')) {
                                      return NavigationDecision.prevent;
                                    }
                                    return NavigationDecision.navigate;
                                  },
                                ),
                              )
                              ..loadRequest(Uri.parse('https://accept.paymob.com/api/acceptance/iframes/${PaymobService.iframeId}?payment_token=$paymentKeyToken'));
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => Material(
                                  child: WebViewWidget(
                                    controller: controller,
                                    /*  initialUrl: 'https://accept.paymob.com/api/acceptance/iframes/${PaymobService.iframeId}?payment_token=$paymentKeyToken',
                                    javascriptMode: JavascriptMode.unrestricted,
                                    onPageFinished: (url) {
                                      if (url.contains('success')) {
                                        // نجح
                                      } else if (url.contains('fail')) {
                                        // فشل
                                      }
                                    }, */
                                  ),
                                ),
                              ),
                            );
                          });
                          try {
                            //https://accept.paymob.com/api/acceptance/iframes/$iframeId?payment_token=$paymentKey
                          } catch (e) {
                            Constarcts.myLoggingF(e.toString());
                          }
                        } catch (e) {
                          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('حدث خطأ أثناء بدء الدفع عبر Paymob: $e')));
                        }
                      },
                    ),
                  ),
                  /*    : (_transferImage == null && _selectedPaymentType != 'instapay')
                      ? SizedBox.shrink()
                      : SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            icon: Icon(Icons.check_circle, color: Colors.white),
                            label: Text(
                              'تأكيد الدفع',
                              style: TextStyle(fontFamily: 'JannaR', fontSize: 19, fontWeight: FontWeight.bold, color: Colors.white),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              padding: const EdgeInsets.symmetric(horizontal: 36, vertical: 18),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                            ),
                            onPressed: () async {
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
                              final userPhone = UserData.data?['phone'];
                              for (String paymentId in widget.paymentIds) {
                                await FirebaseFirestore.instance.collection('orders').doc(paymentId).update({
                                  'transferImage': imageUrl,
                                  'status': 'pending_review',
                                  'totalAmount': totalAmount,

                                  'confirmedAt': DateTime.now(),
                                  'paymentMethod': _selectedPaymentType == 'instapay' ? 'instapay' : _selectedWallet,
                                  'userPhone': userPhone,
                                  'costPrice': 0.0,
                                  'isService': widget.isHasService,
                                });
                              }
                              setState(() => _isSubmitting = false);
                              showDialog(
                                context: context,
                                barrierDismissible: false, // Prevent dismiss by tapping outside
                                builder: (context) => WillPopScope(
                                  onWillPop: () async => false, // Prevent back button
                                  child: AlertDialog(
                                    title: Row(
                                      children: [
                                        Icon(Icons.check_circle, color: Colors.green),
                                        const SizedBox(width: 8),
                                        Text(
                                          'تم إرسال بيانات الدفع',
                                          style: TextStyle(fontFamily: 'JannaR', fontSize: 22, color: Colors.green),
                                        ),
                                      ],
                                    ),
                                    content: Text(
                                      'سيتم مراجعة الدفع وتأكيد الطلبات قريباً.',
                                      style: TextStyle(fontFamily: 'JannaR', fontSize: 16, color: Colors.black38),
                                    ),
                                    actions: [
                                      TextButton(
                                        child: Text('حسناً', style: TextStyle(fontFamily: 'JannaR')),
                                        onPressed: () {
                                          Navigator.pop(context); // Only close the dialog, do not pop the screen
                                          Navigator.pop(context); // Only close the dialog, do not pop the screen
                                          Navigator.pop(context); // Only close the dialog, do not pop the screen
                                        },
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                       const SizedBox(height: 26),
              AnimatedContainer(
                duration: const Duration(milliseconds: 350),
                width: double.infinity,
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 18),
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: [Colors.greenAccent.withOpacity(0.18), Colors.green[50]!, Colors.white], begin: Alignment.topLeft, end: Alignment.bottomRight),
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: [BoxShadow(color: Colors.green.withOpacity(0.13), blurRadius: 10, offset: Offset(0, 4))],
                  border: Border.all(color: Colors.greenAccent, width: 1.2),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.numbers, color: Colors.green[800], size: 22),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'أرقام الدفع الخاصة بك: ${widget.paymentIds.join(', ')}',
                        style: TextStyle(fontSize: 16, color: Colors.green[800], fontFamily: 'JannaR', fontWeight: FontWeight.bold),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ],
                ),
              ), // End of AnimatedContainer for payment IDs
           */
                ], // End of main Column children
              ), // End of main Column
            ), // End of Padding
          ), // End of SingleChildScrollView
        ), // End of SingleChildScrollView
      ), // End of MediaQuery
    ); // End of Scaffold
  }

  Widget _paymobMethodCard({required String label, required String value, required IconData icon, required Color? color, required String description}) {
    final isSelected = _selectedPaymobMethod == value;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: () => setState(() => _selectedPaymobMethod = value),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeInOut,
          margin: EdgeInsets.symmetric(vertical: isSelected ? 0.5.h : 1.2.h, horizontal: 0.5.w),
          width: double.infinity,
          padding: EdgeInsets.symmetric(vertical: 2.2.h, horizontal: 2.2.h),
          decoration: BoxDecoration(
            gradient: isSelected ? LinearGradient(colors: [color ?? Colors.green, Colors.white], begin: Alignment.topLeft, end: Alignment.bottomRight) : null,
            color: isSelected ? color?.withOpacity(0.09) ?? Colors.green[50] : Colors.white,
            border: Border.all(color: isSelected ? AppColors.primary : Colors.grey[300]!, width: isSelected ? 2.2 : 1.2),
            borderRadius: BorderRadius.circular(2.h),
            boxShadow: [if (isSelected) BoxShadow(color: color?.withOpacity(0.13) ?? Colors.green.withOpacity(0.13), blurRadius: 8, offset: Offset(0, 4))],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Stack(
                alignment: Alignment.topRight,
                children: [
                  Icon(icon, size: 5.2.h, color: isSelected ? AppColors.primary : color ?? Colors.grey),
                  if (isSelected)
                    Container(
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle,
                        boxShadow: [BoxShadow(color: AppColors.primary.withOpacity(0.18), blurRadius: 6)],
                      ),
                      padding: EdgeInsets.all(0.7.h),
                      child: Icon(Icons.check, color: Colors.white, size: 2.2.h),
                    ),
                ],
              ),
              SizedBox(height: 1.2.h),
              Text(
                label,
                style: TextStyle(fontFamily: 'JannaR', fontSize: 2.1.h, color: isSelected ? AppColors.primary : Colors.black, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 0.7.h),
              Text(
                description,
                style: TextStyle(fontFamily: 'JannaR', fontSize: 1.5.h, color: Colors.grey[700]),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
 */
