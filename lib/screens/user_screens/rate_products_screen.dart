import 'package:cached_network_image/cached_network_image.dart';
import 'package:gateofgames/global/app_colors.dart';
import 'package:gateofgames/global/app_data.dart';
import 'package:flutter/material.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:flutter_rating_stars/flutter_rating_stars.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class RateProductsScreen extends StatefulWidget {
  final List productIds;
  const RateProductsScreen({super.key, required this.productIds});

  @override
  State<RateProductsScreen> createState() => _RateProductsScreenState();
}

class _RateProductsScreenState extends State<RateProductsScreen> {
  List<Map<String, dynamic>> products = [];
  Map<String, double> ratings = {};
  Map<String, String> feedbacks = {}; // Store feedback per product
  bool isSubmitting = false;
  late List<FocusNode> feedbackFocusNodes;
  List<String> ratedProductIds = [];

  @override
  void initState() {
    super.initState();
    feedbackFocusNodes = List.generate(widget.productIds.length, (index) => FocusNode());
    _fetchProducts();
  }

  Future<void> _fetchProducts() async {
    if (widget.productIds.isEmpty) {
      setState(() {
        products = [];
        ratedProductIds = [];
      });
      return;
    }
    final snapshot = await FirebaseFirestore.instance.collection('products').where(FieldPath.documentId, whereIn: widget.productIds).get();
    final userPhone = await _getUserPhone();
    List<String> alreadyRated = [];
    List<Map<String, dynamic>> loadedProducts = [];
    // تحقق من التقييمات في /reviews بدلاً من السابكولكشن القديم
    if (userPhone != null) {
      final reviewsSnap = await FirebaseFirestore.instance.collection('reviews').where('userPhone', isEqualTo: userPhone).where('productId', whereIn: widget.productIds).get();
      alreadyRated = reviewsSnap.docs.map((doc) => doc['productId'] as String).toList();
    }
    for (var doc in snapshot.docs) {
      final data = doc.data();
      loadedProducts.add({'id': doc.id, 'name': data['name'] ?? '---', 'imageUrl': data['imageUrl']});
    }
    if (mounted) {
      setState(() {
        products = loadedProducts;
        ratedProductIds = alreadyRated;
      });
    }
  }

  Future<String?> _getUserPhone() async {
    // استخدم بيانات المستخدم من UserData مباشرة
    return UserData.data?['phone'];
  }

  Future<void> _submitRating(String productId, String productName, double rating, [String? feedback]) async {
    setState(() {
      isSubmitting = true;
    });
    final userPhone = await UserData.data?['phone'];
    try {
      await FirebaseFirestore.instance.collection('reviews').add({
        'productId': productId,
        'rating': rating,
        'isfromStore': false,

        'feedback': feedback ?? '',
        'createdAt': FieldValue.serverTimestamp(),
        'productName': productName,
        'order': DateTime.now().microsecond,
        'userPhone': userPhone,
        'published': false,
      });
      setState(() {
        ratedProductIds.add(productId);
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('تم إرسال تقييمك بنجاح!', style: TextStyle(fontFamily: 'JannaR')),
        ),
      );
      await _fetchProducts(); // Refresh after submit
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('حدث خطأ أثناء إرسال التقييم', style: TextStyle(fontFamily: 'JannaR')),
        ),
      );
    } finally {
      setState(() {
        isSubmitting = false;
      });
    }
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
              gradient: LinearGradient(colors: [AppColors.primary, AppColors.secColor], begin: Alignment.topLeft, end: Alignment.bottomRight),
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

      body: RefreshIndicator(
        onRefresh: _fetchProducts,
        child: Padding(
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
                                                style: TextStyle(fontSize: 2.4.h, fontWeight: FontWeight.bold, color: AppColors.secColor, fontFamily: 'JannaR'),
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
                                                            feedbacks[product['id']] = val;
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
                                    SizedBox(
                                      width: double.infinity,
                                      height: 48,
                                      child: Material(
                                        color: Colors.transparent,
                                        child: InkWell(
                                          borderRadius: BorderRadius.circular(1.5.h),
                                          onTap: (!alreadyRated && rating > 0 && !isSubmitting && (rating >= 4 || (feedbacks[product['id']] ?? '').isNotEmpty))
                                              ? () async {
                                                  String? feedback = feedbacks[product['id']];
                                                  await _submitRating(
                                                    product['id'],
                                                    product['name'],
                                                    rating,
                                                    rating == 5
                                                        ? 'خدمة ممتازة'
                                                        : rating == 4
                                                        ? 'خدمة جيدة'
                                                        : feedback,
                                                  );
                                                }
                                              : null,
                                          child: Ink(
                                            decoration: BoxDecoration(
                                              boxShadow: [if (rating > 0) BoxShadow(color: Colors.deepPurple.withOpacity(0.15), blurRadius: 1.5.h, offset: Offset(0, 0.7.h))],
                                              color: AppColors.primary,
                                              borderRadius: BorderRadius.circular(1.5.h),
                                            ),
                                            child: Center(
                                              child: Text(
                                                alreadyRated ? 'تم التقييم' : 'إرسال التقييم',
                                                style: TextStyle(
                                                  color: Colors.white,
                                                  fontFamily: 'JannaR',
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 2.h,
                                                ),
                                              ),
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
      ),
    );
  }
}
