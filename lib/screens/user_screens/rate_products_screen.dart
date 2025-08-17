import 'dart:ui';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:gateofgames/global/app_colors.dart';
import 'package:gateofgames/global/constarcts.dart';
import 'package:gateofgames/global/user_data.dart';
import 'package:flutter/material.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:flutter_rating_stars/flutter_rating_stars.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:tutorial_coach_mark/tutorial_coach_mark.dart';

class RateProductsScreen extends StatefulWidget {
  final List productIds;
  const RateProductsScreen({super.key, required this.productIds});

  @override
  State<RateProductsScreen> createState() => _RateProductsScreenState();
}

class _RateProductsScreenState extends State<RateProductsScreen> {
  List<Map<String, dynamic>> products = [];
  Map<String, double> ratings = {};
  bool isSubmitting = false;
  late List<FocusNode> feedbackFocusNodes;
  List<String> ratedProductIds = [];

  @override
  void initState() {
    super.initState();
    _fetchProducts();
    feedbackFocusNodes = List.generate(widget.productIds.length, (index) => FocusNode());
  }

  Future<void> _fetchProducts() async {
    if (widget.productIds.isEmpty) {
      setState(() {
        products = [];
      });
      return;
    }
    final snapshot = await FirebaseFirestore.instance.collection('products').where(FieldPath.documentId, whereIn: widget.productIds).get();
    final userPhone = await _getUserPhone();
    List<String> alreadyRated = [];
    List<Map<String, dynamic>> loadedProducts = [];
    for (var doc in snapshot.docs) {
      final data = doc.data();
      final ratingsSnap = await doc.reference.collection('ratings').where('userPhone', isEqualTo: userPhone).get();
      if (ratingsSnap.docs.isNotEmpty) {
        alreadyRated.add(doc.id);
      }
      loadedProducts.add({'id': doc.id, 'name': data['name'] ?? '---', 'imageUrl': data['imageUrl']});
    }
    products = loadedProducts;
    ratedProductIds = alreadyRated;
    if (mounted) {
      setState(() {
        products = loadedProducts;
        ratedProductIds = alreadyRated;
      });
    }
  }

  Future<String?> _getUserPhone() async {
    // You may need to adjust this to your auth logic
    // Example for FirebaseAuth:
    // import 'package:firebase_auth/firebase_auth.dart';
    // return FirebaseAuth.instance.currentUser?.phoneNumber;
    return null;
  }

  Future<void> _submitRating(String productId, double rating, [String? feedback]) async {
    setState(() {
      isSubmitting = true;
    });
    final userPhone = await UserData.data?['phone'];
    await FirebaseFirestore.instance.collection('products').doc(productId).collection('ratings').add({'rating': rating, 'feedback': feedback ?? '', 'timestamp': FieldValue.serverTimestamp(), 'userPhone': userPhone});
    setState(() {
      isSubmitting = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(9.h),
        child: AppBar(
          automaticallyImplyLeading: false,
          flexibleSpace: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [AppColors.primary, Colors.deepPurple.shade700], begin: Alignment.topLeft, end: Alignment.bottomRight),
            ),
          ),
          backgroundColor: Colors.transparent,
          elevation: 6,
          title: Row(
            children: [
              CircleAvatar(
                radius: 4.w,
                backgroundColor: Colors.white,
                child: Icon(Icons.videogame_asset, color: AppColors.primary, size: 5.w),
              ),
              SizedBox(width: 3.w),
              Text(
                'رايك يهمنا',
                style: TextStyle(color: Colors.white, fontSize: 5.w, fontFamily: 'JannaR'),
              ),
              const Spacer(),
              Text(
                'G.O.G',
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontFamily: 'JannaR', fontSize: 4.w),
              ),
            ],
          ),
        ),
      ),

      body: Padding(
        padding: EdgeInsets.all(2.h),
        child: products.isEmpty
            ? Center(child: CircularProgressIndicator())
            : ListView.builder(
                itemCount: products.length,
                itemBuilder: (context, index) {
                  final product = products[index];
                  final rating = ratings[product['id']] ?? 0;
                  final alreadyRated = ratedProductIds.contains(product['id']);
                  return Opacity(
                    opacity: alreadyRated ? 0.6 : 1.0,
                    child: Column(
                      children: [
                        Card(
                          margin: EdgeInsets.symmetric(vertical: 0.8.h, horizontal: 1.w),
                          elevation: 7,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(2.5.h)),
                          child: Container(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(colors: [Colors.white, Colors.deepPurple.shade50], begin: Alignment.topLeft, end: Alignment.bottomRight),
                              borderRadius: BorderRadius.circular(2.5.h),
                              boxShadow: [BoxShadow(color: Colors.deepPurple.withOpacity(0.08), blurRadius: 2.5.h, offset: Offset(0, 1.2.h))],
                            ),
                            child: Padding(
                              padding: EdgeInsets.all(2.2.h),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                mainAxisAlignment: MainAxisAlignment.end,

                                children: [
                                  Row(
                                    crossAxisAlignment: CrossAxisAlignment.center,
                                    children: [
                                      Container(
                                        decoration: BoxDecoration(
                                          border: Border.all(color: Colors.deepPurple.shade100, width: 0.4.w),
                                          borderRadius: BorderRadius.circular(1.5.h),
                                        ),
                                        child: ClipRRect(
                                          borderRadius: BorderRadius.circular(1.5.h),
                                          child: product['imageUrl'] != null
                                              ? CachedNetworkImage(
                                                  imageUrl: product['imageUrl'],
                                                  width: 8.h,
                                                  height: 8.h,
                                                  fit: BoxFit.cover,
                                                  placeholder: (context, url) => Container(
                                                    width: 8.h,
                                                    height: 8.h,
                                                    color: Colors.grey[200],
                                                    child: Icon(Icons.image, size: 4.h, color: Colors.grey[400]),
                                                  ),
                                                  errorWidget: (context, url, error) => Container(
                                                    width: 8.h,
                                                    height: 8.h,
                                                    color: Colors.grey[200],
                                                    child: Icon(Icons.broken_image, size: 4.h, color: Colors.grey[400]),
                                                  ),
                                                )
                                              : Container(
                                                  width: 8.h,
                                                  height: 8.h,
                                                  color: Colors.grey[200],
                                                  child: Icon(Icons.image, size: 4.h, color: Colors.grey[400]),
                                                ),
                                        ),
                                      ),
                                      SizedBox(width: 3.w),
                                      Flexible(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              product['name'],
                                              style: TextStyle(fontSize: 2.4.h, fontWeight: FontWeight.bold, color: Colors.deepPurple.shade700, fontFamily: 'JannaR'),
                                            ),
                                            SizedBox(height: 2.h),
                                            Center(
                                              child: AnimatedScale(
                                                scale: rating > 0 ? 1.1 : 1.0,
                                                duration: Duration(milliseconds: 200),
                                                child: RatingStars(
                                                  key: ValueKey(rating),
                                                  value: rating,
                                                  onValueChanged: alreadyRated
                                                      ? null
                                                      : (v) {
                                                          setState(() {
                                                            ratings[product['id']] = v;
                                                            if (v < 4) {
                                                              FocusScope.of(context).requestFocus(feedbackFocusNodes[index]);
                                                            }
                                                          });
                                                        },
                                                  starSize: 3.5.h,
                                                  maxValue: 5,
                                                  starColor: Colors.amber,
                                                  starSpacing: 1.2.w,
                                                  starOffColor: Colors.grey[300]!,
                                                ),
                                              ),
                                            ),
                                            SizedBox(height: 1.5.h),
                                            if (alreadyRated)
                                              Center(
                                                child: Text(
                                                  'لقد قمت بتقييم هذا المنتج بالفعل',
                                                  style: TextStyle(fontSize: 1.8.h, color: Colors.deepPurple, fontWeight: FontWeight.w600),
                                                ),
                                              )
                                            else if (rating > 0 && rating < 4)
                                              Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  SizedBox(height: 1.5.h),
                                                  Divider(thickness: 0.18.h, color: Colors.deepPurple.shade100),
                                                  SizedBox(height: 1.5.h),
                                                  Container(
                                                    decoration: BoxDecoration(
                                                      color: Colors.deepPurple.shade50,
                                                      borderRadius: BorderRadius.circular(1.5.h),
                                                      border: Border.all(color: Colors.deepPurple.shade100, width: 0.2.w),
                                                    ),
                                                    child: TextField(
                                                      focusNode: feedbackFocusNodes[index],
                                                      decoration: InputDecoration(
                                                        labelText: 'سبب التقييم المنخفض',
                                                        hintText: 'يرجى كتابة سبب التقييم المنخفض هنا...',
                                                        labelStyle: TextStyle(fontSize: 1.8.h, color: Colors.deepPurple),
                                                        border: InputBorder.none,
                                                        contentPadding: EdgeInsets.symmetric(horizontal: 2.2.w, vertical: 1.5.h),
                                                      ),
                                                      style: TextStyle(fontSize: 1.8.h),
                                                      maxLines: 2,
                                                      onChanged: (val) {
                                                        setState(() {
                                                          products[index]['feedback'] = val;
                                                        });
                                                      },
                                                    ),
                                                  ),
                                                ],
                                              )
                                            else if (!alreadyRated)
                                              SizedBox(height: 1.5.h),
                                            if (!alreadyRated && rating >= 4)
                                              Text(
                                                'شكراً لتقييمك الإيجابي!',
                                                style: TextStyle(fontSize: 2.h, color: Colors.green, fontWeight: FontWeight.w600),
                                              ),
                                          ],
                                        ),
                                      ),
                                      SizedBox(height: 2.w),
                                    ],
                                  ),
                                  SizedBox(height: 2.w),
                                  Material(
                                    color: Colors.transparent,
                                    child: InkWell(
                                      borderRadius: BorderRadius.circular(1.5.h),
                                      onTap: (!alreadyRated && rating > 0 && !isSubmitting && (rating >= 4 || (products[index]['feedback'] ?? '').isNotEmpty))
                                          ? () async {
                                              String? feedback = products[index]['feedback'];
                                              await _submitRating(
                                                product['id'],
                                                rating,
                                                rating == 5
                                                    ? 'خدمة ممتازة'
                                                    : rating == 4
                                                    ? 'خدمة جيدة'
                                                    : feedback,
                                              );
                                              showDialog(
                                                context: context,
                                                builder: (ctx) => MediaQuery(
                                                  data: MediaQuery.of(context).copyWith(textScaleFactor: .9),
                                                  child: AlertDialog(
                                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(2.h)),
                                                    backgroundColor: Colors.white,
                                                    title: Text(
                                                      'شكرًا لمشاركتك رأيك!',
                                                      style: TextStyle(fontSize: 2.h, color: AppColors.primary),
                                                    ),
                                                    content: Text('تم إرسال تقييمك بنجاح. نحن نقدر ملاحظاتك!', style: TextStyle(fontSize: 1.7.h)),
                                                    actions: [
                                                      TextButton(
                                                        onPressed: () => Navigator.of(ctx).pop(),
                                                        child: Text(
                                                          'حسناً',
                                                          style: TextStyle(fontSize: 1.7.h, color: AppColors.primary),
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              );
                                              setState(() {
                                                ratedProductIds.add(product['id']);
                                              });
                                            }
                                          : null,
                                      child: Ink(
                                        decoration: BoxDecoration(
                                          gradient: (!alreadyRated && rating > 0 && (rating >= 4 || (products[index]['feedback'] ?? '').isNotEmpty))
                                              ? LinearGradient(colors: [Colors.deepPurple, AppColors.primary])
                                              : null,
                                          color: (!alreadyRated && rating > 0 && (rating >= 4 || (products[index]['feedback'] ?? '').isNotEmpty)) ? null : Colors.grey,
                                          borderRadius: BorderRadius.circular(1.7.h),
                                          boxShadow: [if (rating > 0) BoxShadow(color: Colors.deepPurple.withOpacity(0.15), blurRadius: 1.5.h, offset: Offset(0, 0.7.h))],
                                        ),
                                        child: Padding(
                                          padding: EdgeInsets.symmetric(horizontal: 3.5.w, vertical: 1.7.h),
                                          child: isSubmitting
                                              ? SizedBox(
                                                  width: 2.7.h,
                                                  height: 2.7.h,
                                                  child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                                                )
                                              : Text(
                                                  alreadyRated ? 'تم التقييم' : 'إرسال',
                                                  style: TextStyle(fontSize: 2.2.h, fontWeight: FontWeight.bold, color: Colors.white),
                                                ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        if (index < products.length - 1)
                          Padding(
                            padding: EdgeInsets.symmetric(vertical: 0.5.h),
                            child: Divider(thickness: 0.2.h, color: Colors.deepPurple.shade100),
                          ),
                      ],
                    ),
                  );
                },
              ),
      ),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key});

  @override
  MyHomePageState createState() => MyHomePageState();
}

class MyHomePageState extends State<MyHomePage> {
  late TutorialCoachMark tutorialCoachMark;

  GlobalKey keyButton = GlobalKey();
  GlobalKey keyButton1 = GlobalKey();
  GlobalKey keyButton2 = GlobalKey();
  GlobalKey keyButton3 = GlobalKey();
  GlobalKey keyButton4 = GlobalKey();
  GlobalKey keyButton5 = GlobalKey();

  GlobalKey keyBottomNavigation1 = GlobalKey();
  GlobalKey keyBottomNavigation2 = GlobalKey();
  GlobalKey keyBottomNavigation3 = GlobalKey();

  @override
  void initState() {
    createTutorial();
    Future.delayed(Duration.zero, showTutorial);
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        actions: <Widget>[
          IconButton(
            // key: keyButton1,
            icon: const Icon(Icons.add),
            onPressed: () {},
          ),
          PopupMenuButton(
            key: keyButton1,
            icon: const Icon(Icons.view_list, color: Colors.black),
            itemBuilder: (context) => [const PopupMenuItem(child: Text("Is this")), const PopupMenuItem(child: Text("What")), const PopupMenuItem(child: Text("You Want?"))],
          ),
        ],
      ),
      body: Container(
        color: Colors.white,
        child: Stack(
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.only(top: 100.0),
              child: Align(
                alignment: Alignment.topCenter,
                child: Container(
                  key: keyButton,
                  color: Colors.blue,
                  height: 100,
                  width: MediaQuery.of(context).size.width - 50,
                  child: Align(
                    alignment: Alignment.center,
                    child: ElevatedButton(
                      child: const Icon(Icons.remove_red_eye),
                      onPressed: () {
                        Future.delayed(Duration.zero, showTutorial);
                      },
                    ),
                  ),
                ),
              ),
            ),
            Align(
              alignment: Alignment.center,
              child: SizedBox(
                width: 50,
                height: 50,
                child: ElevatedButton(key: keyButton2, onPressed: () {}, child: Container()),
              ),
            ),
            Align(
              alignment: Alignment.bottomCenter,
              child: Padding(
                padding: const EdgeInsets.all(50.0),
                child: SizedBox(
                  width: 50,
                  height: 50,
                  child: ElevatedButton(key: keyButton3, onPressed: () {}, child: Container()),
                ),
              ),
            ),
            Align(
              alignment: Alignment.centerRight,
              child: Padding(
                padding: const EdgeInsets.all(50.0),
                child: SizedBox(
                  width: 50,
                  height: 50,
                  child: ElevatedButton(key: keyButton4, onPressed: () {}, child: Container()),
                ),
              ),
            ),
            Align(
              alignment: Alignment.centerLeft,
              child: Padding(
                padding: const EdgeInsets.all(50.0),
                child: SizedBox(
                  width: 50,
                  height: 50,
                  child: ElevatedButton(key: keyButton5, onPressed: () {}, child: Container()),
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Stack(
        children: [
          SizedBox(
            height: 50,
            child: Row(
              children: [
                Expanded(
                  child: Center(child: SizedBox(key: keyBottomNavigation1, height: 40, width: 40)),
                ),
                Expanded(
                  child: Center(child: SizedBox(key: keyBottomNavigation2, height: 40, width: 40)),
                ),
                Expanded(
                  child: Center(child: SizedBox(key: keyBottomNavigation3, height: 40, width: 40)),
                ),
              ],
            ),
          ),
          BottomNavigationBar(
            items: const <BottomNavigationBarItem>[
              BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
              BottomNavigationBarItem(icon: Icon(Icons.business), label: 'Business'),
              BottomNavigationBarItem(icon: Icon(Icons.school), label: 'School'),
            ],
            // currentIndex: _selectedIndex,
            selectedItemColor: Colors.amber[800],
            onTap: (index) {},
          ),
        ],
      ),
    );
  }

  void showTutorial() {
    tutorialCoachMark.show(context: context);
  }

  void createTutorial() {
    tutorialCoachMark = TutorialCoachMark(
      targets: _createTargets(),
      colorShadow: Colors.red,
      textSkip: "SKIP",
      paddingFocus: 10,
      opacityShadow: 0.5,
      imageFilter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
      onFinish: () {
        Constarcts.myLoggingF("finish");
      },
      onClickTarget: (target) {
        Constarcts.myLoggingF('onClickTarget: $target');
      },
      onClickTargetWithTapPosition: (target, tapDetails) {
        Constarcts.myLoggingF("target: $target");
        Constarcts.myLoggingF("clicked at position local: ${tapDetails.localPosition} - global: ${tapDetails.globalPosition}");
      },
      onClickOverlay: (target) {
        Constarcts.myLoggingF('onClickOverlay: $target');
      },
      onSkip: () {
        Constarcts.myLoggingF("skip");
        return true;
      },
    );
  }

  List<TargetFocus> _createTargets() {
    List<TargetFocus> targets = [];
    targets.add(
      TargetFocus(
        identify: "keyBottomNavigation1",
        keyTarget: keyBottomNavigation1,
        alignSkip: Alignment.topRight,
        enableOverlayTab: true,
        contents: [
          TargetContent(
            align: ContentAlign.top,
            builder: (context, controller) {
              return const Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[Text("Titulo lorem ipsum", style: TextStyle(color: Colors.white))],
              );
            },
          ),
        ],
      ),
    );

    targets.add(
      TargetFocus(
        identify: "keyBottomNavigation2",
        keyTarget: keyBottomNavigation2,
        alignSkip: Alignment.topRight,
        contents: [
          TargetContent(
            align: ContentAlign.top,
            builder: (context, controller) {
              return const Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[Text("Titulo lorem ipsum", style: TextStyle(color: Colors.white))],
              );
            },
          ),
        ],
      ),
    );

    targets.add(
      TargetFocus(
        identify: "keyBottomNavigation3",
        keyTarget: keyBottomNavigation3,
        alignSkip: Alignment.topRight,
        contents: [
          TargetContent(
            align: ContentAlign.top,
            builder: (context, controller) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  const Text("Titulo lorem ipsum", style: TextStyle(color: Colors.white)),
                  const SizedBox(height: 10),
                  ElevatedButton(
                    onPressed: () {
                      tutorialCoachMark.goTo(0);
                    },
                    child: const Text('Go to index 0'),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
    targets.add(
      TargetFocus(
        identify: "Target 0",
        keyTarget: keyButton1,
        contents: [
          TargetContent(
            align: ContentAlign.bottom,
            builder: (context, controller) {
              return const Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    "Titulo lorem ipsum",
                    style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 20.0),
                  ),
                  Padding(
                    padding: EdgeInsets.only(top: 10.0),
                    child: Text("Lorem ipsum dolor sit amet, consectetur adipiscing elit. Proin pulvinar tortor eget maximus iaculis.", style: TextStyle(color: Colors.white)),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
    targets.add(
      TargetFocus(
        identify: "Target 1",
        keyTarget: keyButton,
        color: Colors.purple,
        contents: [
          TargetContent(
            align: ContentAlign.bottom,
            builder: (context, controller) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  const Text(
                    "Titulo lorem ipsum",
                    style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 20.0),
                  ),
                  const Padding(
                    padding: EdgeInsets.only(top: 10.0),
                    child: Text("Lorem ipsum dolor sit amet, consectetur adipiscing elit. Proin pulvinar tortor eget maximus iaculis.", style: TextStyle(color: Colors.white)),
                  ),
                  ElevatedButton(
                    onPressed: () {
                      controller.previous();
                    },
                    child: const Icon(Icons.chevron_left),
                  ),
                ],
              );
            },
          ),
        ],
        shape: ShapeLightFocus.RRect,
        radius: 5,
      ),
    );
    targets.add(
      TargetFocus(
        identify: "Target 2",
        keyTarget: keyButton4,
        contents: [
          TargetContent(
            align: ContentAlign.left,
            child: const Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  "Multiples content",
                  style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 20.0),
                ),
                Padding(
                  padding: EdgeInsets.only(top: 10.0),
                  child: Text("Lorem ipsum dolor sit amet, consectetur adipiscing elit. Proin pulvinar tortor eget maximus iaculis.", style: TextStyle(color: Colors.white)),
                ),
              ],
            ),
          ),
          TargetContent(
            align: ContentAlign.top,
            child: const Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  "Multiples content",
                  style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 20.0),
                ),
                Padding(
                  padding: EdgeInsets.only(top: 10.0),
                  child: Text("Lorem ipsum dolor sit amet, consectetur adipiscing elit. Proin pulvinar tortor eget maximus iaculis.", style: TextStyle(color: Colors.white)),
                ),
              ],
            ),
          ),
        ],
        shape: ShapeLightFocus.RRect,
      ),
    );
    targets.add(
      TargetFocus(
        identify: "Target 3",
        keyTarget: keyButton5,
        contents: [
          TargetContent(
            align: ContentAlign.right,
            child: const Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  "Title lorem ipsum",
                  style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 20.0),
                ),
                Padding(
                  padding: EdgeInsets.only(top: 10.0),
                  child: Text("Lorem ipsum dolor sit amet, consectetur adipiscing elit. Proin pulvinar tortor eget maximus iaculis.", style: TextStyle(color: Colors.white)),
                ),
              ],
            ),
          ),
        ],
        shape: ShapeLightFocus.RRect,
      ),
    );
    targets.add(
      TargetFocus(
        identify: "Target 4",
        keyTarget: keyButton3,
        contents: [
          TargetContent(
            align: ContentAlign.top,
            child: Column(
              children: <Widget>[
                InkWell(
                  onTap: () {
                    tutorialCoachMark.previous();
                  },
                  child: Padding(padding: const EdgeInsets.all(10.0), child: Image.network("https://juststickers.in/wp-content/uploads/2019/01/flutter.png", height: 200)),
                ),
                const Padding(
                  padding: EdgeInsets.only(bottom: 20.0),
                  child: Text(
                    "Image Load network",
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 20.0),
                  ),
                ),
                const Text("Lorem ipsum dolor sit amet, consectetur adipiscing elit. Proin pulvinar tortor eget maximus iaculis.", style: TextStyle(color: Colors.white)),
              ],
            ),
          ),
        ],
        shape: ShapeLightFocus.Circle,
      ),
    );
    targets.add(
      TargetFocus(
        identify: "Target 5",
        keyTarget: keyButton2,
        shape: ShapeLightFocus.Circle,
        contents: [
          TargetContent(
            align: ContentAlign.top,
            child: const Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Padding(
                  padding: EdgeInsets.only(bottom: 20.0),
                  child: Text(
                    "Multiples contents",
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 20.0),
                  ),
                ),
                Text("Lorem ipsum dolor sit amet, consectetur adipiscing elit. Proin pulvinar tortor eget maximus iaculis.", style: TextStyle(color: Colors.white)),
              ],
            ),
          ),
          TargetContent(
            align: ContentAlign.bottom,
            child: const Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Padding(
                  padding: EdgeInsets.only(bottom: 20.0),
                  child: Text(
                    "Multiples contents",
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 20.0),
                  ),
                ),
                Text("Lorem ipsum dolor sit amet, consectetur adipiscing elit. Proin pulvinar tortor eget maximus iaculis.", style: TextStyle(color: Colors.white)),
              ],
            ),
          ),
        ],
      ),
    );

    return targets;
  }
}
