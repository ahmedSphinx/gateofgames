
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl_phone_number_input/intl_phone_number_input.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../global/constarcts.dart';
import 'otp_screen.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'dart:ui';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool _privacyChecked = false;
  /* 
  
  
  
  
  // Add this variable to your _LoginScreenState class:

// Update the build method, inside the Card widget, before the "إرسال الكود" button:
CheckboxListTile(
  value: _privacyChecked,
  onChanged: (val) {
    setState(() {
      _privacyChecked = val ?? false;
    });
  },
  title: Text(
    'قرأت سياسة الخصوصية وأوافق عليها',
    style: TextStyle(fontFamily: 'JannaR', fontSize: 3.5.w, color: Colors.black87),
  ),
  controlAffinity: ListTileControlAffinity.leading,
),

// Update the "إرسال الكود" button's onPressed:
onPressed: () {
  if (!_privacyChecked) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('يجب عليك قراءة والموافقة على سياسة الخصوصية أولاً')),
    );
    return;
  }
  if (phoneNumber.isNotEmpty) {
    _verifyPhone();
  }
},

  
  
  
  
   */
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final TextEditingController phoneController = TextEditingController();
  String phoneNumber = '';
  final TextEditingController inviteCodeController = TextEditingController();
  bool _showRefField = false;
  bool _isCheckingCode = false;
  bool _isSubmitted = false;

  Future<bool> isCodeValid(String code) async {
    setState(() => _isCheckingCode = true);
    final snapshot = await FirebaseFirestore.instance.collection('users').where('inviteCode', isEqualTo: code).limit(1).get();
    setState(() => _isCheckingCode = false);
    if (snapshot.docs.isNotEmpty) {
      // Check if the invite code belongs to the same phone number
      if (snapshot.docs[0].id == phoneNumber) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('لا يمكنك استخدام كود الدعوة الخاص بك')));
        return false;
      }
      return true;
    }
    return false;
  }

  Future<void> _verifyPhone() async {
    // تحقق من كود الدعوة قبل بدء التحقق من الرقم
    if (inviteCodeController.text.isNotEmpty) {
      final isValid = await isCodeValid(inviteCodeController.text.trim().toUpperCase());
      if (!isValid) {
        setState(() => _isSubmitted = false);
        setState(() => _isSubmitted = false);

        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('كود الدعوة غير صحيح')));
        return;
      }
    }
    /* 
    +201234567891
    +201094392994
     */
    await _auth.verifyPhoneNumber(
      phoneNumber: phoneNumber,
      timeout: const Duration(seconds: 60),
      verificationCompleted: (PhoneAuthCredential credential) {},
      verificationFailed: (FirebaseAuthException e) {
        if (!mounted) return;
        if (e.code == 'invalid-phone-number') {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('رقم الهاتف غير صالح')));
        } else {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('فشل التحقق: ${e.message}')));
        }
        Constarcts.myLoggingF('Verification failed: ${e.message}');
        setState(() => _isSubmitted = false);
        return;
      },
      codeSent: (String verificationId, int? resendToken) async {
        if (!mounted) return;
        if (inviteCodeController.text.isNotEmpty) {
          final isValid = await isCodeValid(inviteCodeController.text.trim());
          if (!isValid) {
            if (!mounted) return;
            setState(() => _isSubmitted = false);

            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('كود الدعوة غير صحيح'), backgroundColor: Colors.red));
            return;
          }
        }
        if (!mounted) return;
        setState(() => _isSubmitted = false);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('تم إرسال كود التحقق بنجاح'), backgroundColor: Colors.green));
        if (!mounted) return;
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => OtpScreen(verificationId: verificationId, phone: phoneNumber, refCode: {'isActive': inviteCodeController.text.isNotEmpty, 'invitedBy': inviteCodeController.text}),
          ),
        );
      },
      codeAutoRetrievalTimeout: (String verificationId) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('انتهت مهلة استرجاع الكود تلقائيًا. يرجى المحاولة مرة أخرى.')));
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      body: WillPopScope(
        onWillPop: () async {
          setState(() => _isSubmitted = false);
          return false;
        },
        child: MediaQuery(
          data: MediaQuery.of(context).copyWith(textScaleFactor: 1.0),
          child: Stack(
            children: [
              // خلفية بتدرج وضبابية
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: [scheme.primary.withOpacity(0.9), scheme.surface], begin: Alignment.topCenter, end: Alignment.bottomCenter),
                ),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
                  child: Container(color: scheme.surface.withOpacity(0.05)),
                ),
              ),
              AbsorbPointer(
                absorbing: _isCheckingCode || _isSubmitted,
                child: ResponsiveSizer(
                  builder: (context, orientation, screenType) {
                    return Center(
                      child: SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            SizedBox(height: 4.h),
                            // شعار التطبيق
                            Container(
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                boxShadow: [BoxShadow(color: scheme.primary.withOpacity(0.25), blurRadius: 18, offset: const Offset(0, 8))],
                              ),
                              child: CircleAvatar(
                                radius: 10.w,
                                backgroundColor: scheme.primary,
                                child: Icon(Icons.videogame_asset, color: scheme.onPrimary, size: 12.w),
                              ),
                            ),
                            SizedBox(height: 2.h),
                            Text(
                              'مرحباً بك في',
                              style: TextStyle(fontFamily: 'JannaR', fontWeight: FontWeight.w600, fontSize: 4.5.w, color: scheme.onSurface),
                            ),
                            SizedBox(height: 1.h),
                            Text(
                              'G.O.G | Gate of Games',
                              style: TextStyle(fontFamily: 'JannaR', fontWeight: FontWeight.bold, fontSize: 6.5.w, color: scheme.primary),
                            ),
                            SizedBox(height: 2.h),
                            Text(
                              'أدخل رقم هاتفك لتسجيل الدخول أو إنشاء حساب جديد في G.O.G | Gate of Games',
                              textAlign: TextAlign.center,
                              style: TextStyle(fontFamily: 'JannaR', fontSize: 3.8.w, color: scheme.onSurface.withOpacity(0.85)),
                            ),
                            SizedBox(height: 4.h),
                            // Glassmorphism Card
                            Card(
                              elevation: 8,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5.w)),
                              margin: EdgeInsets.symmetric(horizontal: 5.w),
                              color: scheme.surface.withOpacity(0.7),
                              shadowColor: scheme.primary.withOpacity(0.15),
                              child: Padding(
                                padding: EdgeInsets.all(5.w),
                                child: Column(
                                  children: [
                                    // رقم الهاتف
                                    Directionality(
                                      textDirection: TextDirection.ltr,
                                      child: InternationalPhoneNumberInput(
                                        onInputChanged: (PhoneNumber number) {
                                          setState(() {
                                            phoneNumber = number.phoneNumber ?? '';
                                          });
                                        },
                                        selectorConfig: const SelectorConfig(trailingSpace: false, selectorType: PhoneInputSelectorType.DIALOG),
                                        ignoreBlank: false,
                                        autoValidateMode: AutovalidateMode.onUserInteraction,
                                        initialValue: PhoneNumber(dialCode: '+20', isoCode: 'EG'),
                                        selectorTextStyle: TextStyle(color: scheme.onSurface, fontFamily: 'JannaR'),
                                        textStyle: TextStyle(color: scheme.onSurface, fontFamily: 'JannaR'),
                                        textFieldController: phoneController,
                                        formatInput: false,
                                        keyboardType: TextInputType.phone,
                                        inputDecoration: InputDecoration(
                                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(2.w)),
                                          labelText: 'رقم الهاتف',
                                          labelStyle: TextStyle(fontFamily: 'JannaR', fontSize: 4.w, color: scheme.primary),
                                          prefixIcon: Icon(Icons.phone, color: scheme.primary),
                                          filled: true,
                                          fillColor: scheme.surface.withOpacity(0.95),
                                          hintText: 'أدخل رقم الهاتف مع رمز الدولة',
                                          hintStyle: TextStyle(fontFamily: 'JannaR', fontSize: 3.5.w, color: scheme.onSurface.withOpacity(0.5)),
                                          errorText: phoneNumber.isEmpty || phoneNumber.length < 10 ? 'يرجى إدخال رقم صحيح' : null,
                                        ),
                                      ),
                                    ),
                                    SizedBox(height: 2.h),
                                    // سياسة الخصوصية

                                    // Checkbox للموافقة
                                    Container(
                                      decoration: BoxDecoration(
                                        color: scheme.surface.withOpacity(0.95),
                                        borderRadius: BorderRadius.circular(2.w),
                                        border: Border.all(color: scheme.primary.withOpacity(0.12)),
                                      ),
                                      child: CheckboxListTile(
                                        value: _privacyChecked,
                                        controlAffinity: ListTileControlAffinity.leading,
                                        contentPadding: EdgeInsets.symmetric(horizontal: 2.w),
                                        activeColor: scheme.primary,
                                        checkboxShape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(1.5.w)),
                                        onChanged: (val) {
                                          setState(() {
                                            _privacyChecked = val ?? false;
                                          });
                                        },
                                        title: Row(
                                          children: [
                                            Expanded(
                                              child: Text(
                                                'قرأت سياسة الخصوصية وأوافق عليها',
                                                maxLines: 2,
                                                overflow: TextOverflow.ellipsis,
                                                style: TextStyle(fontFamily: 'JannaR', fontSize: 3.7.w, color: scheme.onSurface, fontWeight: FontWeight.w500),
                                              ),
                                            ),
                                            TextButton(
                                              style: TextButton.styleFrom(
                                                padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 0.5.h),
                                                foregroundColor: scheme.primary,
                                              ),
                                              onPressed: () => launchUrl(Uri.parse('https://ahmedsphinx.github.io/privacy-policy/privacy-policy.html'), mode: LaunchMode.externalApplication),
                                              child: Text(
                                                'عرض',
                                                style: TextStyle(fontFamily: 'JannaR', fontSize: 3.7.w, color: scheme.primary, decoration: TextDecoration.underline),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                    SizedBox(height: 2.5.h),
                                    // زر الإرسال
                                    SizedBox(
                                      width: double.infinity,
                                      child: ElevatedButton.icon(
                                        label: Row(
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          children: [
                                            Text(
                                              _isSubmitted ? 'جاري الإرسال...' : 'إرسال الكود',
                                              style: TextStyle(fontFamily: 'JannaR', fontSize: 4.5.w, color: Colors.white),
                                            ),
                                            SizedBox(width: 5),
                                            /*     _isSubmitted
                                                ? SizedBox(width: 24, height: 24, child: CircularProgressIndicator(color: scheme.onPrimary, strokeWidth: 2))
                                                : */
                                            Icon(Icons.send, color: Colors.white, semanticLabel: 'إرسال الكود'),
                                          ],
                                        ),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: _privacyChecked ? scheme.primary : scheme.primary.withOpacity(0.5),
                                          padding: EdgeInsets.symmetric(vertical: 2.5.h),
                                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4.w)),
                                          elevation: 6,
                                          shadowColor: scheme.primary.withOpacity(0.22),
                                        ),
                                        onPressed: _isSubmitted
                                            ? null
                                            : () async {
                                                FocusScope.of(context).unfocus(); // Dismiss keyboard
                                                if (!_privacyChecked) {
                                                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('يجب عليك قراءة والموافقة على سياسة الخصوصية أولاً'), backgroundColor: Colors.red));
                                                  return;
                                                }
                                                if (phoneNumber.isEmpty || phoneNumber.length < 10) {
                                                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('يرجى إدخال رقم هاتف صحيح'), backgroundColor: Colors.red));
                                                  return;
                                                }
                                                setState(() => _isSubmitted = true);
                                                await Future.delayed(const Duration(milliseconds: 100)); // For UI feedback
                                                _verifyPhone();
                                              },
                                      ),
                                    ), // End of SizedBox for button
                                    SizedBox(height: 2.5.h),
                                    Text(
                                      'سوف يصلك كود التحقق عبر رسالة نصية',
                                      style: TextStyle(fontFamily: 'JannaR', fontSize: 3.5.w, color: scheme.onSurface.withOpacity(0.7)),
                                    ),
                                    SizedBox(height: 3.h),
                                    // كود الدعوة
                                    GestureDetector(
                                      onTap: () {
                                        setState(() {
                                          _showRefField = !_showRefField;
                                        });
                                      },
                                      child: Container(
                                        padding: EdgeInsets.symmetric(vertical: 1.2.h, horizontal: 3.w),
                                        decoration: BoxDecoration(
                                          color: scheme.primary.withOpacity(0.10),
                                          borderRadius: BorderRadius.circular(2.5.w),
                                          border: Border.all(color: scheme.primary.withOpacity(0.22)),
                                          boxShadow: [BoxShadow(color: scheme.primary.withOpacity(0.08), blurRadius: 6, offset: Offset(0, 2))],
                                        ),
                                        child: Row(
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          children: [
                                            Icon(_showRefField ? Icons.expand_less : Icons.expand_more, color: scheme.primary, size: 24),
                                            SizedBox(width: 1.5.w),
                                            Expanded(
                                              child: Text(
                                                'هل تمت دعوتك من قبل؟ أدخل كود الدعوة هنا',
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: TextStyle(fontFamily: 'JannaR', fontSize: 4.2.w, color: scheme.primary, fontWeight: FontWeight.bold),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                    AnimatedCrossFade(
                                      duration: const Duration(milliseconds: 350),
                                      crossFadeState: _showRefField ? CrossFadeState.showFirst : CrossFadeState.showSecond,
                                      firstChild: Column(
                                        children: [
                                          SizedBox(height: 2.h),
                                          TextField(
                                            controller: inviteCodeController,
                                            textAlign: TextAlign.center,
                                            style: TextStyle(color: scheme.onSurface, fontFamily: 'JannaR'),
                                            decoration: InputDecoration(
                                              labelText: 'كود الدعوة (اختياري)',
                                              labelStyle: TextStyle(fontFamily: 'JannaR', fontSize: 4.w, color: scheme.primary),
                                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(2.5.w)),
                                              focusedBorder: OutlineInputBorder(
                                                borderRadius: BorderRadius.circular(2.5.w),
                                                borderSide: BorderSide(color: scheme.primary, width: 2),
                                              ),
                                              prefixIcon: Icon(Icons.card_giftcard, color: scheme.primary),
                                              filled: true,
                                              fillColor: scheme.surface.withOpacity(0.95),
                                              hintText: 'أدخل كود الدعوة إذا توفر لديك',
                                              hintStyle: TextStyle(fontFamily: 'JannaR', fontSize: 3.5.w, color: scheme.onSurface.withOpacity(0.5)),
                                            ),
                                          ),
                                        ],
                                      ),
                                      secondChild: const SizedBox.shrink(),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            SizedBox(height: 5.h),
                            Text(
                              '© G.O.G | Gate of Games',
                              style: TextStyle(fontFamily: 'JannaR', fontSize: 3.2.w, color: scheme.onSurface.withOpacity(0.5)),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              if (_isCheckingCode || _isSubmitted)
                Container(
                  color: scheme.surface.withOpacity(0.15),
                  child: Center(child: CircularProgressIndicator(color: scheme.primary)),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
