import 'dart:developer';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:gateofgames/global/app_colors.dart';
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

class _LoginScreenState extends State<LoginScreen> with SingleTickerProviderStateMixin {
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

  bool _privacyChecked = false;

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final TextEditingController phoneController = TextEditingController();
  String phoneNumber = '';
  final TextEditingController inviteCodeController = TextEditingController();
  bool _isCheckingCode = false;
  bool _isSubmitted = false;
  bool _isPhoneNumberValid = false;

  // Use a getter for _isSkippingCode

  Future<bool> isCodeValid(String code) async {
    ///setState(() => _isCheckingCode = true);
    final snapshot = await FirebaseFirestore.instance.collection('users').where('inviteCode', isEqualTo: code).limit(1).get();
    //setState(() => _isCheckingCode = false);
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

  var scrollController = ScrollController();

  var _currentPage = 1;
  ColorScheme? scheme;
  bool get _isSkippingCode => inviteCodeController.text.isEmpty;
  @override
  Widget build(BuildContext context) {
    scheme = Theme.of(context).colorScheme;

    return MediaQuery(
      data: MediaQuery.of(context).copyWith(textScaleFactor: 1.0),
      child: Scaffold(
        body: WillPopScope(
          onWillPop: () async {
            getStepBack();
            setState(() => _isSubmitted = false);
            return false;
          },
          child: Stack(
            children: [
              // خلفية بتدرج وضبابية
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: [scheme!.primary.withOpacity(0.9), scheme!.background], begin: Alignment.topCenter, end: Alignment.bottomCenter),
                ),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
                  child: Container(color: scheme!.background.withOpacity(0.05)),
                ),
              ),
              SafeArea(
                child: AbsorbPointer(
                  absorbing: _isCheckingCode || _isSubmitted,
                  child: ResponsiveSizer(
                    builder: (context, orientation, screenType) {
                      return Center(
                        child: SingleChildScrollView(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              SizedBox(height: 1.h),
                              // شعار التطبيق
                              ScaleTransition(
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
                              ),
                              SizedBox(height: 1.h),
                              Text(
                                'مرحباً بك في',
                                style: TextStyle(fontFamily: 'JannaR', fontWeight: FontWeight.w600, fontSize: 4.5.w, color: scheme!.onSurface),
                              ),
                              SizedBox(height: .51.h),
                              Text(
                                'G.O.G | Gate of Games',
                                style: TextStyle(fontFamily: 'JannaR', fontWeight: FontWeight.bold, fontSize: 6.5.w, color: scheme!.primary),
                              ),
                              SizedBox(height: 1.h),
                              Text(
                                'أدخل رقم هاتفك لتسجيل الدخول أو إنشاء حساب جديد في G.O.G | Gate of Games',
                                textAlign: TextAlign.center,
                                style: TextStyle(fontFamily: 'JannaR', fontSize: 3.8.w, color: scheme!.onSurface.withOpacity(0.85)),
                              ),
                              /*  TextButton(
                                onPressed: () {
                                  setState(() {
                                    /* _isSkippingCode =*/
                                    inviteCodeController.clear();
                                  });
                                },
                                child: Text('_isSkippingCode: $_isSkippingCode'),
                              ), */
                              SizedBox(height: 2.h),
                              // Glassmorphism Card
                              Card(
                                elevation: 8,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5.w)),
                                margin: EdgeInsets.symmetric(horizontal: 5.w),
                                //color: scheme!.surface.withOpacity(0.7),
                                shadowColor: scheme!.primary.withOpacity(0.15),
                                child: Padding(
                                  padding: EdgeInsets.all(5.w),
                                  child: Column(
                                    children: [
                                      /* Column(
children: [
 
Divider(height: 2, color: scheme!.onSurface.withOpacity(0.30), thickness: 1),
SizedBox(height: 2.h),
],
), */
                                      Container(
                                        color: Colors.transparent,
                                        height: 15.sw,
                                        width: double.infinity,
                                        child: ListView(
                                          controller: scrollController,
                                          scrollDirection: Axis.horizontal,

                                          children: [
                                            _stepCircle(1, 'إدخال رقم الهاتف', _isPhoneNumberValid),
                                            _stepLine(),
                                            _stepCircle(2, 'قراءة سياسة الخصوصية', _privacyChecked),
                                            _stepLine(),
                                            _stepCircle(3, 'كود دعوه ( اختياري )', _currentPage >= 3 && (!_isSkippingCode ? isCodeValidd : true)),
                                            _stepLine(),
                                            _stepCircle(4, 'ارسال الكود', _isSubmitted),
                                          ],
                                        ),
                                      ),

                                      if (_currentPage > 1)
                                        Row(
                                          children: [
                                            Padding(
                                              padding: const EdgeInsets.all(8.0),
                                              child: Container(
                                                // width: 130,
                                                height: 40,
                                                decoration: BoxDecoration(color: Colors.amber, borderRadius: BorderRadius.all(Radius.circular(2.w))),
                                                child: Padding(
                                                  padding: const EdgeInsets.all(5.0),
                                                  child: TextButton.icon(
                                                    // tooltip: 'رجوع',
                                                    onPressed: getStepBack,
                                                    icon: Icon(Icons.arrow_back_ios, size: 3.w, color: Colors.white),

                                                    label: Text(
                                                      'الرجوع لصفحة ${_currentPage - 1 == 1
                                                          ? 'إدخال رقم الهاتف'
                                                          : _currentPage - 1 == 2
                                                          ? 'سياسة الخصوصية'
                                                          : _currentPage - 1 == 3
                                                          ? 'كود الدعوة'
                                                          : _currentPage - 1 == 4
                                                          ? 'سياسة الخصوصية'
                                                          : 'الصفحة السابقة'}',
                                                      maxLines: 2,
                                                      overflow: TextOverflow.ellipsis,
                                                      softWrap: true,
                                                      textDirection: TextDirection.rtl,
                                                      textAlign: TextAlign.center,
                                                      style: TextStyle(fontFamily: 'JannaR', fontSize: 2.5.w, color: Colors.white),
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      SizedBox(height: 2.h),
                                      Divider(height: 2, color: scheme!.onSurface.withOpacity(0.30), thickness: 1),
                                      SizedBox(height: 2.h),
                                      showRightPage(_currentPage),
                                      SizedBox(height: 2.h),
                                      Divider(height: 2, color: scheme!.onSurface.withOpacity(0.15), thickness: 1),
                                      SizedBox(height: 2.h),
                                      showRightButton(_currentPage),
                                      SizedBox(height: 2.h),
                                    ],
                                  ),
                                ),
                              ),
                              SizedBox(height: 2.h),
                              Text(
                                '© G.O.G | Gate of Games',
                                style: TextStyle(fontFamily: 'JannaR', fontSize: 3.2.w, color: scheme!.onSurface.withOpacity(0.5)),
                              ),
                              SizedBox(height: 2.h),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
              if (_isCheckingCode || _isSubmitted)
                Container(
                  color: scheme!.surface.withOpacity(0.15),
                  child: Center(child: CircularProgressIndicator(color: scheme!.primary)),
                ),
            ],
          ),
        ),
      ),
    );
  }

  void getStepBack() {
    setState(() {
      _currentPage != 1 ? _currentPage-- : null;
    });
  }

  phoneNumberFormWidget() {
    return Column(
      children: [
        Row(
          children: [
            Text(
              'أدخل رقم هاتفك',
              style: TextStyle(fontFamily: 'JannaR', fontSize: 4.5.w, color: scheme!.primary, fontWeight: FontWeight.bold),
            ),
          ],
        ),
        SizedBox(height: 2.h),
        Directionality(
          textDirection: TextDirection.ltr,
          child: InternationalPhoneNumberInput(
            validator: (phoneNumber) {
              // Validate if the phone number is empty or too short
              if (phoneNumber == null || phoneNumber.isEmpty || phoneNumber.length < 10) {
                _isPhoneNumberValid = false; // Set the validation flag to false
                return 'يرجى إدخال رقم صحيح'; // Return error message in Arabic
              }

              // If valid, update the state and return null (no error)
              _isPhoneNumberValid = true; // Set the validation flag to true
              return null; // No validation error
            },
            onInputChanged: (PhoneNumber number) {
              phoneNumber = number.phoneNumber ?? ''; // Update the phone number state
              setState(() {});
            },
            onInputValidated: (bool isValid) {
              _isPhoneNumberValid = isValid; // Update validation flag
            },
            selectorConfig: const SelectorConfig(trailingSpace: false, selectorType: PhoneInputSelectorType.DIALOG),
            ignoreBlank: false,
            autoValidateMode: AutovalidateMode.onUserInteraction,
            initialValue: PhoneNumber(dialCode: '+20', isoCode: 'EG'),
            selectorTextStyle: TextStyle(color: scheme!.onSurface, fontFamily: 'JannaR'),
            textStyle: TextStyle(color: scheme!.onSurface, fontFamily: 'JannaR'),
            textFieldController: phoneController,
            formatInput: false,
            keyboardType: TextInputType.phone,
            errorMessage: 'يرجى إدخال رقم صحيح',
            inputDecoration: InputDecoration(
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(2.w)),
              labelText: 'رقم الهاتف',
              labelStyle: TextStyle(fontFamily: 'JannaR', fontSize: 4.w, color: scheme!.primary),
              prefixIcon: Icon(Icons.phone, color: scheme!.primary),
              filled: true,
              fillColor: scheme!.surface.withOpacity(0.5),
              hintText: 'أدخل رقم الهاتف مع رمز الدولة',
              hintStyle: TextStyle(fontFamily: 'JannaR', fontSize: 3.5.w, color: scheme!.onSurface.withOpacity(0.5)),
              errorText: !_isPhoneNumberValid ? 'يرجى إدخال رقم صحيح' : null,
            ),
          ),
        ),
      ],
    );
  }

  readPolicywidget() {
    return Column(
      children: [
        Container(
          decoration: BoxDecoration(
            color: scheme!.surface.withOpacity(0.5),
            borderRadius: BorderRadius.circular(2.w),
            border: Border.all(color: scheme!.primary.withOpacity(0.12)),
          ),
          child: CheckboxListTile(
            value: _privacyChecked,
            controlAffinity: ListTileControlAffinity.leading,
            contentPadding: EdgeInsets.symmetric(horizontal: 2.w),
            checkboxScaleFactor: 4.sp, // Adjust the checkbox size
            activeColor: scheme!.primary,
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
                    style: TextStyle(fontFamily: 'JannaR', fontSize: 3.7.w, color: scheme!.onSurface, fontWeight: FontWeight.w500),
                  ),
                ),
                TextButton(
                  style: TextButton.styleFrom(
                    padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 0.5.h),
                    foregroundColor: scheme!.primary,
                  ),
                  onPressed: () => launchUrl(Uri.parse('https://ahmedsphinx.github.io/privacy-policy/privacy-policy.html'), mode: LaunchMode.externalApplication),
                  child: Text(
                    'عرض',
                    style: TextStyle(fontFamily: 'JannaR', fontSize: 3.7.w, color: scheme!.primary, decoration: TextDecoration.underline),
                  ),
                ),
              ],
            ),
          ),
        ),
        SizedBox(height: 2.5.h),
      ],
    );
  }

  var isCodeValidd = false;

  che(text, contex) async {
    log('_isSkippingCoasaasasassasde: $_isSkippingCode');
    if (text.isNotEmpty && text.length >= 10) {
      isCodeValidd = await isCodeValid(text.trim().toUpperCase());
      if (!isCodeValidd) {
        setState(() => _isCheckingCode = true);

        ScaffoldMessenger.of(contex).showSnackBar(SnackBar(content: Text('كود الدعوة غير صحيح')));
        return;
      } else {
        ScaffoldMessenger.of(contex).showSnackBar(SnackBar(content: Text('كود الدعوة صحيح'), backgroundColor: Colors.green));
        setState(() => _isCheckingCode = false);
      }
    }
    setState(() {});
  }

  refcodewidget() {
    //_isCheckingCode = false;
    /* ASDASDADD */
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            Expanded(
              child: Text(
                'هل تمت دعوتك من قبل؟ أدخل كود الدعوة هنا 👇',
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontFamily: 'JannaR', fontSize: 4.2.w, color: scheme!.primary, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        SizedBox(height: 2.h),
        TextField(
          controller: inviteCodeController,
          textAlign: TextAlign.center,
          onChanged: (text) => che(text, context),
          onSubmitted: (text) => che(text, context),
          style: TextStyle(color: scheme!.onSurface, fontFamily: 'JannaR'),
          decoration: InputDecoration(
            labelText: 'كود الدعوة (اختياري)',
            labelStyle: TextStyle(fontFamily: 'JannaR', fontSize: 4.w, color: scheme!.primary),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(2.5.w)),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(2.5.w),
              borderSide: BorderSide(color: scheme!.primary, width: 2),
            ),
            prefixIcon: Icon(Icons.card_giftcard, color: scheme!.primary),
            filled: true,
            fillColor: scheme!.surface.withOpacity(0.5),
            hintText: 'أدخل كود الدعوة إذا توفر لديك',
            hintStyle: TextStyle(fontFamily: 'JannaR', fontSize: 3.5.w, color: scheme!.onSurface.withOpacity(0.5)),
          ),
        ),
        SizedBox(height: 2.h),
      ],
    );
  }

  showRightPage(currentPage) {
    switch (currentPage) {
      case 1:
        return phoneNumberFormWidget();
      case 2:
        return readPolicywidget();
      case 3:
        return refcodewidget();
      case 4:
        return Text(
          "خطوة التحقق - إرسال الكود إلى رقمك",
          style: TextStyle(fontFamily: 'JannaR', fontSize: 4.5.w, color: scheme!.primary, fontWeight: FontWeight.bold),
        );

      default:
        return SizedBox.shrink();
    }
  }

  showRightButton(currentPage) {
    switch (currentPage) {
      case 1:
        return SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: _isPhoneNumberValid ? scheme!.primary : scheme!.primary.withOpacity(0.5),
              padding: EdgeInsets.symmetric(vertical: 2.5.h),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4.w)),
              elevation: 6,
              shadowColor: scheme!.primary.withOpacity(0.22),
            ),
            onPressed: !_isPhoneNumberValid
                ? null
                : () async {
                    if (!_isPhoneNumberValid) {
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('يرجى إدخال رقم هاتف صحيح'), backgroundColor: Colors.red));
                      return;
                    }
                    await scrollController.animateTo(100, duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
                    if (!mounted) return;

                    setState(() {
                      _currentPage = 2;
                    });
                  },
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'التالي',
                  style: TextStyle(fontFamily: 'JannaR', fontSize: 4.5.w, color: Colors.white),
                ),
                SizedBox(width: 5),
                Icon(Icons.navigate_next, color: Colors.white, size: 5.w, semanticLabel: 'التالي'),
              ],
            ),
          ),
        );
      case 2:
        return SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: _privacyChecked ? scheme!.primary : scheme!.primary.withOpacity(0.5),
              padding: EdgeInsets.symmetric(vertical: 2.5.h),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4.w)),
              elevation: 6,
              shadowColor: scheme!.primary.withOpacity(0.22),
            ),
            onPressed: !_privacyChecked
                ? null
                : () async {
                    if (!_privacyChecked) {
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('يجب عليك قراءة والموافقة على سياسة الخصوصية أولاً'), backgroundColor: Colors.red));
                      return;
                    }
                    await scrollController.animateTo(200, duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
                    if (!mounted) return;

                    setState(() {
                      _currentPage = 3;
                    });
                  },
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'التالي',
                  style: TextStyle(fontFamily: 'JannaR', fontSize: 4.5.w, color: Colors.white),
                ),
                SizedBox(width: 5),
                Icon(Icons.navigate_next, color: Colors.white, size: 5.w, semanticLabel: 'التالي'),
              ],
            ),
          ),
        );
      case 3:
        return SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            label: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'التالي',
                  style: TextStyle(fontFamily: 'JannaR', fontSize: 4.5.w, color: Colors.white),
                ),
                SizedBox(width: 5),
                Icon(Icons.navigate_next, color: Colors.white, size: 5.w, semanticLabel: 'التالي'),
              ],
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: !_isSkippingCode ? (isCodeValidd ? scheme!.primary : scheme!.primary.withOpacity(0.5)) : scheme!.primary,
              padding: EdgeInsets.symmetric(vertical: 2.5.h),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4.w)),
              elevation: 6,
              shadowColor: scheme!.primary.withOpacity(0.22),
            ),
            onPressed: () async {
              if (_isSkippingCode) {
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  setState(() {
                    _currentPage = 4;
                  });
                });
                return;
              } else {
                if (!_isCheckingCode && !isCodeValidd) {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('يجب عليك قراءة والموافقة على سياسة الخصوصية أولاً'), backgroundColor: Colors.red));
                  return;
                }
                await scrollController.animateTo(scrollController.position.maxScrollExtent, duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
                if (!mounted) return;

                setState(() {
                  _currentPage = 4;
                });
              }
            },
          ),
        );
      case 4:
        return Column(
          children: [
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

                    Icon(Icons.send, color: Colors.white, size: 5.w, semanticLabel: 'إرسال الكود'),
                  ],
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: _privacyChecked ? scheme!.primary : scheme!.primary.withOpacity(0.5),
                  padding: EdgeInsets.symmetric(vertical: 2.5.h),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4.w)),
                  elevation: 10,
                  shadowColor: scheme!.primary.withOpacity(0.22),
                ),
                onPressed: _isSubmitted
                    ? null
                    : () async {
                        setState(() => _isSubmitted = true);
                        //await Future.delayed(const Duration(milliseconds: 100)); // For UI feedback
                        _verifyPhone();
                      },
              ),
            ),
            SizedBox(height: 2.5.h),
            Text(
              'سوف يصلك كود التحقق عبر رسالة نصية',
              style: TextStyle(fontFamily: 'JannaR', fontSize: 3.5.w, color: scheme!.onSurface.withOpacity(0.7)),
            ),
          ],
        );
      default:
        return SizedBox.shrink();
    }
  }

  Widget _stepCircle(int step, String label, bool done) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        AnimatedContainer(
          key: ValueKey('stepCircle_$step'),
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: done
                ? LinearGradient(colors: [Colors.green.shade400, Colors.green.shade700], begin: Alignment.topLeft, end: Alignment.bottomRight)
                : LinearGradient(colors: [Colors.grey.shade200, Colors.grey.shade400], begin: Alignment.topLeft, end: Alignment.bottomRight),

            boxShadow: done ? [BoxShadow(color: Colors.green.withOpacity(0.18), blurRadius: 8, offset: Offset(0, 2))] : [],
            // color: Colors.red,
          ),
          width: 7.w,
          height: 7.w,
          child: Center(
            child: done
                ? Icon(Icons.check, color: Colors.white, size: 5.w)
                : Text(
                    '$step',
                    style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold, fontFamily: 'JannaR', fontSize: 3.5.w),
                  ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          label,
          style: TextStyle(fontSize: 2.w, fontFamily: 'JannaR', color: done ? Colors.green.shade700 : scheme!.onPrimary, fontWeight: done ? FontWeight.bold : FontWeight.normal),
        ),
      ],
    );
  }

  Widget _stepLine() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [Container(height: 2, width: 6.w, color: scheme!.onPrimary, alignment: Alignment.topCenter, margin: EdgeInsets.symmetric(horizontal: 10))],
    );
  }
}
