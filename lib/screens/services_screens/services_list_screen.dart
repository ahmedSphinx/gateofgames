import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:gateofgames/widgets/user_ads_banner_widget.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:gateofgames/screens/services_screens/services_products_list.dart';

class ServicesListScreen extends StatefulWidget {
  const ServicesListScreen({super.key});

  @override
  State<ServicesListScreen> createState() => _ServicesListScreenState();
}

class _ServicesListScreenState extends State<ServicesListScreen> {
  String searchText = '';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    return ResponsiveSizer(
      builder: (context, orientation, screenType) {
        return Scaffold(
          backgroundColor: colorScheme.background,
          body: SingleChildScrollView(
            child: Column(
              children: [
                StreamBuilder<QuerySnapshot>(
                  stream: FirebaseFirestore.instance.collection('services').snapshots(),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return ListView.builder(
                        shrinkWrap: true,
                        physics: NeverScrollableScrollPhysics(),
                        padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
                        itemCount: 10,
                        itemBuilder: (context, index) {
                          return Card(
                            elevation: 8,
                            color: colorScheme.surface,
                            margin: EdgeInsets.only(bottom: 2.h),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(2.h)),
                            child: Padding(
                              padding: EdgeInsets.all(2.h),
                              child: Row(
                                children: [
                                  Container(
                                    width: 12.w,
                                    height: 12.w,
                                    decoration: BoxDecoration(color: colorScheme.surfaceVariant, borderRadius: BorderRadius.circular(2.h)),
                                  ),
                                  SizedBox(width: 4.w),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Container(width: 20.w, height: 2.h, color: colorScheme.surfaceVariant),
                                        SizedBox(height: 1.h),
                                        Container(width: 16.w, height: 1.8.h, color: colorScheme.surfaceVariant),
                                        SizedBox(height: 2.h),
                                        Container(
                                          width: double.infinity,
                                          height: 5.h,
                                          decoration: BoxDecoration(color: colorScheme.primary.withOpacity(0.18), borderRadius: BorderRadius.circular(1.5.h)),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      );
                    }

                    if (snapshot.hasError) {
                      return Center(
                        child: Text(
                          'حدث خطأ في تحميل الخدمات',
                          style: TextStyle(fontFamily: 'JannaR', fontSize: 18.sp, color: colorScheme.error),
                        ),
                      );
                    }

                    if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                      return Center(
                        child: Text(
                          'لا توجد خدمات متاحة حالياً',
                          style: TextStyle(fontFamily: 'JannaR', fontSize: 18.sp, color: colorScheme.onSurface.withOpacity(0.7)),
                        ),
                      );
                    }

                    final services = snapshot.data!.docs.where((doc) {
                      final data = doc.data() as Map<String, dynamic>;
                      return searchText.isEmpty || (data['name']?.toString().contains(searchText) ?? false);
                    }).toList();

                    if (services.isEmpty) {
                      return Center(
                        child: Text(
                          'لا توجد نتائج مطابقة',
                          style: TextStyle(fontFamily: 'JannaR', fontSize: 18.sp, color: colorScheme.onSurface.withOpacity(0.7)),
                        ),
                      );
                    }

                    return services_list_preview_widget(services, colorScheme);
                  },
                ),
                SizedBox(height: 2.h),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget services_list_preview_widget(List<QueryDocumentSnapshot<Object?>> services, ColorScheme colorScheme) {
    return ListView.separated(
      shrinkWrap: true,
      physics: NeverScrollableScrollPhysics(),
      padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
      itemCount: services.length,
      separatorBuilder: (context, index) {
        if (index.isEven) {
          return UnifiedAdsBannerWidget(width: 90.w, height: 150, styleName: 'services');
        }
        return SizedBox(height: 2.h);
      },
      itemBuilder: (context, index) {
        final service = services[index].data() as Map<String, dynamic>;
        final hasOffer = service['hasOffer'] == true || (service['offerOn'] == true);
        final isNew = service['isNew'] == true;
        return Stack(
          children: [
            Card(
              elevation: 8,
              // color: colorScheme.surface,
              margin: EdgeInsets.only(bottom: 2.h),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(2.h)),
              child: Padding(
                padding: EdgeInsets.all(2.h),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    service['imageUrl'] != null && service['imageUrl'].toString().isNotEmpty
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(1.5.h),
                            child: CachedNetworkImage(
                              imageUrl: service['imageUrl'],
                              width: 14.w,
                              height: 14.w,
                              fit: BoxFit.cover,
                              placeholder: (context, url) => SizedBox(
                                width: 14.w,
                                height: 14.w,
                                child: const Center(child: CircularProgressIndicator(strokeWidth: 2)),
                              ),
                              errorWidget: (context, url, error) => Container(
                                decoration: BoxDecoration(color: colorScheme.surfaceVariant, borderRadius: BorderRadius.circular(1.5.h)),
                                child: Icon(Icons.broken_image, color: colorScheme.onSurface.withOpacity(0.5), size: 6.w),
                              ),
                            ),
                          )
                        : Container(
                            width: 14.w,
                            height: 14.w,
                            decoration: BoxDecoration(color: colorScheme.surfaceVariant, borderRadius: BorderRadius.circular(1.5.h)),
                            child: Icon(Icons.miscellaneous_services, color: colorScheme.primary, size: 6.w),
                          ),

                    SizedBox(width: 4.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            service['name'] ?? 'بدون اسم',
                            textAlign: TextAlign.start,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(fontFamily: 'JannaR', fontWeight: FontWeight.bold, fontSize: 20.sp, color: colorScheme.onSurface),
                          ),
                          SizedBox(height: 1.h),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.start,
                            children: [
                              Text(
                                'ابتداءً من ',
                                style: TextStyle(fontFamily: 'JannaR', color: Colors.green, fontWeight: FontWeight.bold, fontSize: 18.sp),
                              ),
                              FutureBuilder<QuerySnapshot>(
                                future: FirebaseFirestore.instance.collection('products').where('serviceId', isEqualTo: services[index].id).orderBy('price').limit(1).get(),
                                builder: (context, priceSnapshot) {
                                  if (priceSnapshot.connectionState == ConnectionState.waiting) {
                                    return SizedBox();
                                  }
                                  if (priceSnapshot.hasError) {
                                    return Text(
                                      'خطأ',
                                      style: TextStyle(fontFamily: 'JannaR', color: colorScheme.error, fontSize: 13.sp),
                                    );
                                  }
                                  final priceDocs = priceSnapshot.data?.docs ?? [];
                                  if (priceDocs.isNotEmpty) {
                                    final productData = priceDocs.first.data() as Map<String, dynamic>;
                                    if (productData['offerOn'] == true) {
                                      return Text(
                                        '${productData['offerPrice']} ${productData['currency'] ?? ''}  فقط. ',
                                        textAlign: TextAlign.end,
                                        style: TextStyle(fontFamily: 'JannaR', color: Colors.green, fontWeight: FontWeight.bold, fontSize: 18.sp),
                                      );
                                    }
                                    return Text(
                                      '${productData['price']} ${productData['currency'] ?? ''}',
                                      textAlign: TextAlign.end,
                                      style: TextStyle(fontFamily: 'JannaR', color: Colors.green, fontWeight: FontWeight.bold, fontSize: 18.sp),
                                    );
                                  } else {
                                    return const SizedBox.shrink();
                                  }
                                },
                              ),
                            ],
                          ),
                          SizedBox(height: 5),
                          SizedBox(
                            width: double.infinity,
                            // height: 40,
                            child: InkWell(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => ServiceProductsList(serviceId: services[index].id, serviceName: service['name']),
                                  ),
                                );
                              },
                              child: Ink(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(colors: [colorScheme.primary, colorScheme.primary]),
                                  borderRadius: BorderRadius.circular(1.2.h),
                                  boxShadow: [BoxShadow(color: colorScheme.primary.withOpacity(0.12), blurRadius: 2.h, offset: Offset(0, 1.h))],
                                ),
                                child: Padding(
                                  padding: EdgeInsets.symmetric(vertical: 1.3.h),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    crossAxisAlignment: CrossAxisAlignment.center,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(Icons.subscriptions_outlined, color: Colors.white, size: 3.5.h),
                                      SizedBox(width: 2.w),
                                      Text(
                                        'اشترك الآن',
                                        style: TextStyle(color: Colors.white, fontFamily: 'JannaR', fontSize: 2.2.h, fontWeight: FontWeight.bold, letterSpacing: 1.2),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (isNew || hasOffer)
              Positioned(
                top: 10,
                left: 10,
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 0.5.h),
                  decoration: BoxDecoration(color: isNew ? Colors.red : Colors.green, borderRadius: BorderRadius.circular(2.h)),
                  child: Text(
                    isNew ? 'جديد' : 'عرض',
                    style: TextStyle(fontFamily: 'JannaR', fontSize: 16.sp, color: Colors.white, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
/* 
















95:36:6C:50:DA:BA:8C:DA:1B:39:04:C0:A7:29:B8:9A:95:03:EF:89
29:AB:59:B7:C1:F7:DD:34:D0:94:B8:22:13:E4:66:A9:59:F4:FB:35
29:AB:59:B7:C1:F7:DD:34:D0:94:B8:22:13:E4:66:A9:59:F4:FB:35
29:AB:59:B7:C1:F7:DD:34:D0:94:B8:22:13:E4:66:A9:59:F4:FB:35
29:AB:59:B7:C1:F7:DD:34:D0:94:B8:22:13:E4:66:A9:59:F4:FB:35
29:AB:59:B7:C1:F7:DD:34:D0:94:B8:22:13:E4:66:A9:59:F4:FB:35
29:AB:59:B7:C1:F7:DD:34:D0:94:B8:22:13:E4:66:A9:59:F4:FB:35
29:AB:59:B7:C1:F7:DD:34:D0:94:B8:22:13:E4:66:A9:59:F4:FB:35

 */