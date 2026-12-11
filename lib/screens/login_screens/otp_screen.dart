import 'dart:math' as rrr;
import 'dart:async';

import 'package:gateofgames/global/app_data.dart' as user_data;
import 'package:gateofgames/main.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:sms_autofill/sms_autofill.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

import '../../global/app_colors.dart';
import '../../global/constants.dart';

class OtpScreen extends StatefulWidget {
  final String verificationId;
  final String phone;
  final Map<String, dynamic> refCode;

  const OtpScreen({super.key, required this.verificationId, required this.phone, required this.refCode});

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> with CodeAutoFill {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  String otpCode = '';
  bool isResending = false;
  int resendSeconds = 60;
  Timer? _resendTimer;
  bool _isSubmitting = false;

  void _startResendTimer() {
    setState(() {
      resendSeconds = 60;
      isResending = false;
      otpCode = '';
    });
    _resendTimer?.cancel();
    _resendTimer = Timer.periodic(Duration(seconds: 1), (timer) {
      if (resendSeconds > 0) {
        setState(() {
          resendSeconds--;
        });
      } else {
        timer.cancel();
      }
    });
  }

  Future<void> _resendCode() async {
    setState(() => isResending = true);
    await _auth.verifyPhoneNumber(
      timeout: Duration(seconds: 60),
      phoneNumber: widget.phone,
      verificationCompleted: (PhoneAuthCredential credential) {},
      verificationFailed: (FirebaseAuthException e) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('فشل إرسال الكود: ${e.message}')));
      },
      codeSent: (String verificationId, int? forceResendingToken) {
        setState(() {
          isResending = false;
          resendSeconds = 60;
        });
        _startResendTimer();
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('تم إرسال كود جديد')));
      },
      codeAutoRetrievalTimeout: (String verificationId) {
        _resendTimer?.cancel(); // إلغاء المؤقت في حالة انتهاء الوقت
      },
      forceResendingToken: null,
    );
  }

  String generateInviteCode(String name, String phone) {
    final prefix = name.trim().toUpperCase().padRight(3, 'X').substring(0, 3);

    final seconds = DateTime.now().second.toString().padLeft(2, '0');

    final numericPhone = phone.replaceAll(RegExp(r'\D'), '');

    final phonePart = numericPhone.length >= 5 ? numericPhone.substring(numericPhone.length - 5) : numericPhone.padLeft(5, '0'); // لو الرقم أقل من 5 أرقام نكمله بأصفار

    return '$prefix$seconds$phonePart';
  }

  Future<String> _showUserInfoDialog() async {
    String name = '';
    DateTime? birthday;
    if (!mounted) return name;
    bool finished = false;
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      isDismissible: false,
      enableDrag: false,
      builder: (context) {
        return WillPopScope(
          onWillPop: () async => finished, // Only allow pop if finished
          child: StatefulBuilder(
            builder: (context, setState) {
              return SingleChildScrollView(
                padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom, left: 20, right: 20, top: 24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Text(
                        'أدخل بياناتك الشخصية',
                        style: TextStyle(fontFamily: 'JannaR', fontWeight: FontWeight.bold, fontSize: 18),
                      ),
                    ),
                    SizedBox(height: 2.h),
                    TextField(
                      decoration: const InputDecoration(
                        labelText: 'الاسم',
                        labelStyle: TextStyle(fontFamily: 'JannaR'),
                      ),
                      onChanged: (val) => name = val,
                    ),
                    SizedBox(height: 2.h),
                    Row(
                      children: [
                        Expanded(
                          child: Text(birthday == null ? 'تاريخ الميلاد' : '${birthday!.year}/${birthday!.month}/${birthday!.day}', style: const TextStyle(fontFamily: 'JannaR')),
                        ),
                        IconButton(
                          icon: const Icon(Icons.date_range),
                          onPressed: () async {
                            final picked = await showDatePicker(context: context, initialDate: DateTime(2010), firstDate: DateTime(1950), lastDate: DateTime.now());
                            if (picked != null && mounted) setState(() => birthday = picked);
                          },
                        ),
                      ],
                    ),
                    SizedBox(height: 3.h),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () async {
                          if (name.isNotEmpty && birthday != null) {
                            final currentUser = FirebaseAuth.instance.currentUser;
                            if (currentUser != null) {
                              await user_data.UserData.updateUser(currentUser.phoneNumber!, {'name': name, 'birthday': birthday});
                            }
                            user_data.UserData.fetchUser(currentUser!.phoneNumber!);
                            finished = true;
                            if (mounted) Navigator.of(context).pop();
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.secColor,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        child: const Text(
                          'حفظ',
                          style: TextStyle(fontFamily: 'JannaR', color: Colors.white),
                        ),
                      ),
                    ),
                    SizedBox(height: MediaQuery.of(context).viewInsets.bottom),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
    return name;
  }

  @override
  void initState() {
    super.initState();
    listenForCode();
    _startResendTimer();
  }

  @override
  void codeUpdated() {
    setState(() {
      otpCode = code ?? '';
    });
    _submitOtp();
  }

  Future<void> _submitOtp() async {
    if (_isSubmitting) return;
    setState(() => _isSubmitting = true);
    try {
      final credential = PhoneAuthProvider.credential(verificationId: widget.verificationId, smsCode: otpCode);
      await _auth.signInWithCredential(credential).then((value) async {
        var phone = value.user!.phoneNumber;
        final userDoc = await FirebaseFirestore.instance.collection('users').doc(phone).get();
        if (!userDoc.exists) {
          var ppp = [
            'https://i.pinimg.com/736x/12/79/03/1279030f1f8523d0df4c7795e073ae4c.jpg',
            'https://i.pinimg.com/736x/1f/f8/9d/1ff89da147e487aa52c9ea5261753a89.jpg',
            'https://i.pinimg.com/736x/cc/2c/ca/cc2ccafcd108d98b82d8ab132c1cc465.jpg',
            'https://i.pinimg.com/736x/e1/69/c0/e169c05e92fc7dfc47174c14e023dd67.jpg',
            'https://i.pinimg.com/736x/8d/f2/1a/8df21aa481afde29812060467a45c40f.jpg',
          ];

          var pp = ppp[rrr.Random().nextInt(ppp.length)];

          await FirebaseFirestore.instance.collection('users').doc(phone).set({
            'phone': phone,
            'name': 'user',
            'role': 'user',
            'token': '',
            'profile': pp,
            'lastSeen': Timestamp.now(),
            'favList': [],
            'cartList': [],
            'ordersCount': 0,
            'adsCount': 0,
            'invitedCount': 0,
            'isOnline': false,
            'isVerified': false,
            'isBanned': false,
            'isRatedApp': false,
            "lastLoginDate": Timestamp.now(),
            "claimedDays": {},
            "consecutiveDays": 0,
            "hasSpecialOrder": false,
            "specialOrderStatus": 'none',
            "appVersion": null,
            'inviteCode': '',
            'invitedBy': '',
            'invitedUsers': [],
            'coins': widget.refCode['isActive'] ? 100 : 0,
            'needTutorial': true,
            'createdAt': Timestamp.now(),
          });

          if (!mounted) return;
          final name = await _showUserInfoDialog();
          if (!mounted) return;
          final enteredCode = widget.refCode['isActive'] ? widget.refCode['invitedBy'] : '';
          final myCode = generateInviteCode(name, phone!).toUpperCase();
          Constarcts.myLoggingF('Generated invite code: $myCode');
          await FirebaseFirestore.instance.collection('users').doc(phone).update({'inviteCode': myCode, 'invitedBy': enteredCode});
          if (enteredCode.isNotEmpty) {
            final inviterSnap = await FirebaseFirestore.instance.collection('users').where('inviteCode', isEqualTo: enteredCode).limit(1).get();
            if (inviterSnap.docs.isNotEmpty) {
              final inviterDoc = inviterSnap.docs.first;
              await inviterDoc.reference.update({
                'invitedUsers': FieldValue.arrayUnion([phone]),
                'invitedCount': FieldValue.increment(1),
                'coins': FieldValue.increment(25),
              });
            }
          }
        }
      });
      if (!mounted) return;
      setState(() => _isSubmitting = false);
      Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (context) => const MyApp()), (route) => false);
    } catch (e) {
      setState(() => _isSubmitting = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("رمز التحقق غير صحيح أو منتهي الصلاحية")));
      }
    } finally {
      _resendTimer?.cancel();
    }
  }

  @override
  void dispose() {
    cancel();
    _resendTimer?.cancel();

    super.dispose();
  }

  ColorScheme? scheme;
  @override
  Widget build(BuildContext context) {
    scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: MediaQuery(
        data: MediaQuery.of(context).copyWith(textScaleFactor: 1.0),
        child: ResponsiveSizer(
          builder: (context, orientation, screenType) {
            return Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: [scheme!.secondary.withOpacity(0.9), scheme!.background], begin: Alignment.topCenter, end: Alignment.bottomCenter),
              ),
              child: Center(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      SizedBox(height: 4.h),
                      FadeImagee(),
                      SizedBox(height: 3.h),
                      Text(
                        'G.O.G | Gate of Games',
                        style: TextStyle(fontFamily: 'JannaR', fontWeight: FontWeight.bold, fontSize: 6.w, color: isDark ? Colors.white : Theme.of(context).colorScheme.secondary),
                      ),
                      SizedBox(height: 2.h),
                      Text(
                        'أدخل رمز التحقق المرسل إلى رقمك المنتهي بـ ${widget.phone.substring(widget.phone.length - 3)}********',
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontFamily: 'JannaR', fontSize: 3.8.w, color: Theme.of(context).colorScheme.onPrimary),
                      ),
                      SizedBox(height: 4.h),
                      Card(
                        elevation: 6,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4.w)),
                        margin: EdgeInsets.symmetric(horizontal: 4.w),
                        child: Padding(
                          padding: EdgeInsets.all(4.w),
                          child: Column(
                            children: [
                              PinFieldAutoFill(
                                codeLength: 6,
                                currentCode: otpCode,
                                onCodeChanged: (code) {
                                  otpCode = code ?? '';
                                  if (otpCode.length == 6 && !_isSubmitting) _submitOtp();
                                },
                                decoration: BoxTightDecoration(
                                  radius: Radius.circular(14),
                                  textStyle: TextStyle(fontFamily: 'JannaR', fontWeight: FontWeight.bold, fontSize: 6.2.w, color: Theme.of(context).colorScheme.primary),
                                  bgColorBuilder: FixedColorBuilder(Theme.of(context).colorScheme.surface.withOpacity(0.98)),
                                ),
                                onCodeSubmitted: (code) => _submitOtp(),
                              ),
                              SizedBox(height: 3.h),
                              SizedBox(
                                width: double.infinity,
                                child: ElevatedButton.icon(
                                  icon: _isSubmitting
                                      ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                                      : const Icon(Icons.verified, color: Colors.white, semanticLabel: 'تأكيد الكود'),
                                  label: Text(
                                    _isSubmitting ? 'جاري التحقق...' : 'تأكيد الكود',
                                    style: TextStyle(fontFamily: 'JannaR', fontSize: 4.5.w, color: Colors.white),
                                  ),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.blue.shade700,
                                    padding: EdgeInsets.symmetric(vertical: 2.h),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(3.5.w)),
                                    elevation: 2,
                                    textStyle: TextStyle(fontFamily: 'JannaR'),
                                  ),
                                  onPressed: _isSubmitting ? null : _submitOtp,
                                ),
                              ),
                              SizedBox(height: 2.h),
                              SizedBox(
                                width: double.infinity,
                                child: ElevatedButton.icon(
                                  icon: Icon(Icons.refresh, color: Colors.white),
                                  label: resendSeconds > 0
                                      ? Text(
                                          'إعادة إرسال الكود (${resendSeconds}s)',
                                          style: TextStyle(fontFamily: 'JannaR', fontSize: 4.w, color: Colors.white),
                                        )
                                      : Text(
                                          'إعادة إرسال الكود',
                                          style: TextStyle(fontFamily: 'JannaR', fontSize: 4.w, color: Colors.white),
                                        ),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: resendSeconds > 0 ? Colors.grey[100] : AppColors.secColor,
                                    padding: EdgeInsets.symmetric(vertical: 2.h),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(3.5.w)),
                                    elevation: 2,
                                    textStyle: TextStyle(fontFamily: 'JannaR'),
                                  ),
                                  onPressed: resendSeconds > 0 || isResending ? null : _resendCode,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      SizedBox(height: 5.h),
                      Text(
                        '© G.O.G | Gate of Games',
                        style: TextStyle(fontFamily: 'JannaR', fontSize: 3.2.w, color: Colors.grey),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class FadeImagee extends StatefulWidget {
  const FadeImagee({super.key});

  @override
  State<FadeImagee> createState() => _FadeImageeState();
}

class _FadeImageeState extends State<FadeImagee> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _logoScale;
  late Animation<double> _titleOpacity;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(vsync: this, duration: const Duration(seconds: 2));
    _logoScale = Tween<double>(begin: 0.8, end: 1.0).animate(CurvedAnimation(parent: _controller, curve: Curves.elasticOut));
    _titleOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(CurvedAnimation(parent: _controller, curve: Curves.easeIn));
    _controller.forward();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    precacheImage(const AssetImage('assets/logo/logoF.png'), context);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: _logoScale,
      child: AnimatedOpacity(
        opacity: 1.0,
        duration: const Duration(seconds: 1),
        child: Container(
          decoration: BoxDecoration(
            shape: BoxShape.rectangle,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [BoxShadow(color: AppColors.primary.withOpacity(0.25), blurRadius: 3.h, offset: Offset(0, 1.5.h))],
            color: Colors.white,
          ),
          padding: EdgeInsets.all(1.h),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.asset('assets/logo/logoF.png', width: 25.w, height: 25.w, fit: BoxFit.contain),
          ),
        ),
      ),
    );
  }
}
