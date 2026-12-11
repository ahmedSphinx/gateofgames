import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:gateofgames/global/app_colors.dart';
import 'package:gateofgames/screens/games_screens/payment_confirmation.dart';
import 'package:gateofgames/widgets/theme_screen.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

import '../../global/constants.dart';

class ConfirmSpecialOrderScreen extends StatefulWidget {
  final String orderId;

  const ConfirmSpecialOrderScreen({super.key, required this.orderId});
  @override
  State<ConfirmSpecialOrderScreen> createState() => _ConfirmSpecialOrderScreenState();
}

class _ConfirmSpecialOrderScreenState extends State<ConfirmSpecialOrderScreen> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final idController = TextEditingController();
  int method = 0;
  final formKey = GlobalKey<FormState>();

  bool isLoading = true;
  String? errorMsg;
  Map<String, dynamic>? orderData;

  @override
  void initState() {
    super.initState();
    fetchOrder();
  }

  Future<void> fetchOrder() async {
    setState(() {
      isLoading = true;
      errorMsg = null;
    });
    try {
      final doc = await FirebaseFirestore.instance.collection('special_requests').doc(widget.orderId).get();
      if (!doc.exists) {
        setState(() {
          errorMsg = 'تعذر جلب بيانات الطلب';
          isLoading = false;
        });
        return;
      }
      final data = doc.data() as Map<String, dynamic>;
      setState(() {
        orderData = data;
        isLoading = false;
        Constarcts.myLoggingF('Order Data: $orderData');
      });
    } catch (e) {
      setState(() {
        errorMsg = 'حدث خطأ أثناء جلب البيانات';
        isLoading = false;
      });
    }
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    idController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    Theme.of(context);
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.background,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: AppColors.primary,
        title: const Text(
          'تأكيد الطلب الخاص',
          style: TextStyle(fontFamily: 'JannaR', fontWeight: FontWeight.bold, fontSize: 20, color: Colors.white),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            key: const Key('ThemeToggleScreens'),
            onPressed: () {
              showModalBottomSheet(
                context: context,
                backgroundColor: Colors.transparent,
                isScrollControlled: true,
                shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
                builder: (context) {
                  return Material(
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
                    child: ThemeToggleScreen(),
                  );
                },
              );
            },
            icon: const Icon(Icons.dark_mode, size: 30, color: Colors.white),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              padding: EdgeInsets.symmetric(vertical: 2.h, horizontal: 4.w),
            ),
          ),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : errorMsg != null
          ? Center(
              child: Text(errorMsg!, style: const TextStyle(fontFamily: 'JannaR')),
            )
          : orderData == null
          ? const SizedBox.shrink()
          : SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
              child: Center(
                child: Card(
                  elevation: 6,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                  margin: const EdgeInsets.only(top: 16, bottom: 32),
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        // صورة الطلب
                        if ((orderData!['imageUrl'] ?? '').toString().isNotEmpty)
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 500),
                            curve: Curves.easeInOut,
                            margin: const EdgeInsets.only(bottom: 18),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              boxShadow: [BoxShadow(color: AppColors.primary.withOpacity(0.18), blurRadius: 18, offset: const Offset(0, 6))],
                            ),
                            child: Image.network(
                              orderData!['imageUrl'],
                              //height: 120,
                              width: double.infinity,
                              fit: BoxFit.fitWidth,
                              errorBuilder: (context, error, stackTrace) => const Icon(Icons.broken_image, size: 60, color: Colors.grey),
                              loadingBuilder: (context, child, loadingProgress) {
                                if (loadingProgress == null) return child;
                                return const SizedBox(height: 120, width: 120, child: Center(child: CircularProgressIndicator()));
                              },
                            ),
                          )
                        else
                          SizedBox(height: 120, width: 120, child: Center(child: CircularProgressIndicator())),
                        // عنوان الطلب
                        Text(
                          orderData!['offerName']?.toString() ?? '',
                          style: const TextStyle(fontFamily: 'JannaR', fontWeight: FontWeight.bold, fontSize: 22, color: Color(0xFF222B45)),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          orderData!['gameName']?.toString() ?? '',
                          style: TextStyle(fontFamily: 'JannaR', color: AppColors.primary, fontSize: 16),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 12),
                        Divider(thickness: 1.2, color: AppColors.primary.withOpacity(0.12)),
                        // تفاصيل الطلب
                        if (orderData!['details']?.toString().isNotEmpty ?? false)
                          Row(
                            children: [
                              _circleIcon(Icons.info_outline, AppColors.primary),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(orderData!['details']?.toString() ?? '', style: const TextStyle(fontFamily: 'JannaR', fontSize: 15)),
                              ),
                            ],
                          ),
                        const SizedBox(height: 10),

                        Row(
                          children: [
                            _circleIcon(Icons.date_range, Colors.orange),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'تاريخ الطلب: ${orderData!['createdAt'] != null ? orderData!['createdAt'].toDate().toString().substring(0, 16) : '---'}',
                                style: const TextStyle(fontFamily: 'JannaR', fontSize: 15),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 18),
                        // بيانات الشحن
                        Align(
                          alignment: Alignment.centerRight,
                          child: Text(
                            'بيانات الشحن',
                            style: TextStyle(fontFamily: 'JannaR', fontWeight: FontWeight.bold, fontSize: 17, color: Theme.of(context).brightness == Brightness.dark ? AppColors.secColor : AppColors.primary),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Card(
                          color: Theme.of(context).brightness == Brightness.dark ? Theme.of(context).colorScheme.surface.withOpacity(0.5) : const Color(0xFFF3F6FA),
                          elevation: 0,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                          child: Padding(
                            padding: const EdgeInsets.all(14),
                            child: Column(
                              children: [
                                RadioListTile<int>(
                                  activeColor: Theme.of(context).brightness == Brightness.dark ? AppColors.secColor : AppColors.primary,
                                  value: 0,
                                  groupValue: method,
                                  onChanged: (val) => setState(() => method = val!),
                                  title: Text(
                                    'البريد الإلكتروني وكلمة المرور',
                                    style: TextStyle(fontFamily: 'JannaR', fontSize: 14, color: Theme.of(context).colorScheme.onSurface),
                                  ),
                                ),
                                RadioListTile<int>(
                                  value: 1,
                                  activeColor: Theme.of(context).brightness == Brightness.dark ? AppColors.secColor : AppColors.primary,
                                  groupValue: method,
                                  onChanged: (val) => setState(() => method = val!),
                                  title: Text(
                                    'ID اللاعب',
                                    style: TextStyle(fontFamily: 'JannaR', fontSize: 14, color: Theme.of(context).colorScheme.onSurface),
                                  ),
                                ),
                                if (method == 0) ...[
                                  TextFormField(
                                    controller: emailController,
                                    decoration: InputDecoration(
                                      labelText: 'البريد الإلكتروني',
                                      border: const OutlineInputBorder(),
                                      prefixIcon: const Icon(Icons.email),
                                      filled: true,
                                      fillColor: Theme.of(context).colorScheme.surfaceVariant,
                                      labelStyle: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7)),
                                    ),
                                    style: TextStyle(fontFamily: 'JannaR', color: Theme.of(context).colorScheme.onSurface),
                                    validator: (v) => (v == null || v.isEmpty) ? 'يرجى إدخال البريد الإلكتروني' : null,
                                  ),
                                  const SizedBox(height: 8),
                                  TextFormField(
                                    controller: passwordController,
                                    decoration: InputDecoration(
                                      labelText: 'كلمة المرور',
                                      border: const OutlineInputBorder(),
                                      prefixIcon: const Icon(Icons.lock),
                                      filled: true,
                                      fillColor: Theme.of(context).colorScheme.surfaceVariant,
                                      labelStyle: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7)),
                                    ),
                                    style: TextStyle(fontFamily: 'JannaR', color: Theme.of(context).colorScheme.onSurface),
                                    obscureText: true,
                                    validator: (v) {
                                      if (v == null || v.trim().isEmpty) return 'يرجى إدخال كلمة المرور';
                                      if (v.trim().length < 6) return 'كلمة المرور يجب أن تكون 6 أحرف على الأقل';
                                      return null;
                                    },
                                  ),
                                ] else ...[
                                  TextFormField(
                                    controller: idController,
                                    decoration: InputDecoration(
                                      labelText: 'ID اللاعب',
                                      border: const OutlineInputBorder(),
                                      prefixIcon: const Icon(Icons.person),
                                      filled: true,
                                      fillColor: Theme.of(context).colorScheme.surfaceVariant,
                                      labelStyle: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7)),
                                    ),
                                    style: TextStyle(fontFamily: 'JannaR', color: Theme.of(context).colorScheme.onSurface),
                                    validator: (v) => (v == null || v.isEmpty) ? 'يرجى إدخال ID اللاعب' : null,
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                              textStyle: const TextStyle(fontSize: 18),
                            ),
                            onPressed: isLoading
                                ? null
                                : () async {
                                    FocusScope.of(context).unfocus();
                                    //   if (formKey.currentState == null || !formKey.currentState!.validate()) return;
                                    setState(() => isLoading = true);
                                    List<Map<String, dynamic>> accountInfoList = [];
                                    Map<String, dynamic> accountInfo = {'email': '', 'password': '', 'playerId': '', 'isID': false};
                                    if (method == 0) {
                                      accountInfo['email'] = emailController.text;
                                      accountInfo['password'] = passwordController.text;
                                    } else {
                                      accountInfo['playerId'] = idController.text;
                                      accountInfo['isID'] = true;
                                    }
                                    accountInfoList.add(accountInfo);
                                    final updatedProduct = {'accountInfoList': accountInfoList};
                                    try {
                                      await FirebaseFirestore.instance.collection('special_requests').doc(widget.orderId).update({
                                        'info': [updatedProduct],
                                      });
                                      if (mounted) {
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          const SnackBar(
                                            content: Text('تم تأكيد الطلب بنجاح', style: TextStyle(fontFamily: 'JannaR')),
                                          ),
                                        );
                                        Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => OrderConfirmationScreen(paymentId: widget.orderId, isHasService: false, isSpecialRequests: true)));
                                      }
                                    } catch (e) {
                                      setState(() => isLoading = false);
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(
                                          content: Text('حدث خطأ أثناء تأكيد الطلب', style: TextStyle(fontFamily: 'JannaR')),
                                        ),
                                      );
                                    }
                                  },
                            child: isLoading
                                ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                                : const Text(
                                    'تأكيد الطلب',
                                    style: TextStyle(fontFamily: 'JannaR', color: Colors.white),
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

  Widget _circleIcon(IconData icon, Color color) {
    return Container(
      decoration: BoxDecoration(color: color.withOpacity(0.12), shape: BoxShape.circle),
      padding: const EdgeInsets.all(8),
      child: Icon(icon, color: color, size: 22),
    );
  }
}
