import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:gateofgames/global/constarcts.dart';
import 'package:gateofgames/global/user_data.dart';
import 'package:gateofgames/screens/user_screens/my_ads/ads_packages_perview_screen.dart';
import 'package:gateofgames/widgets/showdate.dart';
import 'package:intl/intl.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:cached_network_image/cached_network_image.dart';

class UserAdsPreview extends StatefulWidget {
  const UserAdsPreview({super.key});

  @override
  State<UserAdsPreview> createState() => _UserAdsPreviewState();
}

class _UserAdsPreviewState extends State<UserAdsPreview> {
  bool isLoading = true;
  String? errorMsg;
  List<DocumentSnapshot> userAds = [];

  @override
  void initState() {
    super.initState();
    initializeDateFormatting('ar_SA', null).then((_) {
      fetchUserAds();
    });
  }

  Future<void> fetchUserAds() async {
    isLoading = true;
    errorMsg = null;
    try {
      final userId = UserData.data?['phone'];
      final snapshot = await FirebaseFirestore.instance.collection('ads').where('owner', isEqualTo: userId).orderBy('created_at', descending: true).get();
      userAds = snapshot.docs;
    } catch (e) {
      errorMsg = e.toString();
    }
    await AdsData.fetchAds();

    setState(() {
      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    return MediaQuery(
      data: MediaQuery.of(context).copyWith(textScaleFactor: .9),
      child: Scaffold(
        appBar: AppBar(
          title: const Text(
            'إعلاناتي',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, fontFamily: 'JannaR', color: Colors.white),
          ),
          backgroundColor: colorScheme.secondary,
          elevation: 4,
          shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(bottom: Radius.circular(18))),
          actions: [
            IconButton(
              icon: const Icon(Icons.refresh, color: Colors.white),
              onPressed: fetchUserAds,
              tooltip: 'تحديث الإعلانات',
            ),
          ],
        ),
        backgroundColor: colorScheme.background,
        floatingActionButton: MediaQuery(
          data: MediaQuery.of(context).copyWith(textScaleFactor: .5),
          child: ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              shadowColor: Colors.black,
              backgroundColor: colorScheme.secondary,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
              padding: EdgeInsets.symmetric(horizontal: 30, vertical: 12),
            ),
            onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (context) => AdPackagesPage())),
            icon: const Icon(Icons.campaign, color: Colors.white),
            label: const Text(
              'إضافة إعلان',
              style: TextStyle(color: Colors.white, fontSize: 16, fontFamily: 'JannaR'),
            ),
          ),
        ),

        body: isLoading
            ? Center(child: CircularProgressIndicator())
            : errorMsg != null
            ? Center(
                child: Text('خطأ في تحميل الإعلانات: $errorMsg', style: TextStyle(color: Colors.red)),
              )
            : userAds.isEmpty
            ? Center(
                child: Text(
                  'لا توجد إعلانات مضافة بعد',
                  style: TextStyle(color: colorScheme.primary, fontWeight: FontWeight.bold, fontSize: 18),
                ),
              )
            : ListView.builder(
                padding: EdgeInsets.all(16),
                itemCount: userAds.length,
                itemBuilder: (context, index) {
                  final ad = userAds[index];
                  final data = ad.data() as Map<String, dynamic>;

                  DateTime? expireDate;
                  final expireRaw = data['expire_date'];
                  if (expireRaw != null) {
                    if (expireRaw is Timestamp) {
                      expireDate = expireRaw.toDate();
                    } else if (expireRaw is String) {
                      expireDate = DateTime.tryParse(expireRaw);
                    }
                  }
                  final status = data['status'] ?? 'pending';
                  var isExpired = (expireDate != null && expireDate.isBefore(DateTime.now()) && status == 'active');
                  if (isExpired) {
                    Constarcts.myLoggingF('Ad status expired: $isExpired');
                    WidgetsBinding.instance.addPostFrameCallback((_) async {
                      try {
                        await FirebaseFirestore.instance.collection('ads').doc(ad.id.toString()).update({'status': 'expired'});
                        Constarcts.myLoggingF('Ad status updated to expired: ${ad.id}');
                        fetchUserAds();
                      } catch (e) {
                        Constarcts.myLoggingF('Error updating ad status to expired: $e');
                      }
                    });
                  }
                  return Card(
                    margin: EdgeInsets.only(bottom: 18),
                    color: colorScheme.surface,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                    elevation: 4,
                    shadowColor: colorScheme.primary.withOpacity(0.12),
                    child: Padding(
                      padding: const EdgeInsets.all(18.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(16),
                                child: CachedNetworkImage(
                                  imageUrl: data['image_url'] ?? '',
                                  width: 110,
                                  height: 110,
                                  fit: BoxFit.cover,
                                  placeholder: (context, url) => Container(width: 110, height: 110, alignment: Alignment.center, child: CircularProgressIndicator()),
                                  errorWidget: (context, url, error) => Container(
                                    width: 110,
                                    height: 110,
                                    color: colorScheme.surfaceVariant,
                                    child: Icon(Icons.broken_image, size: 44, color: colorScheme.primary),
                                  ),
                                ),
                              ),
                              SizedBox(width: 20),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      data['title'] ?? 'بدون عنوان',
                                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20, color: colorScheme.primary, fontFamily: 'JannaR'),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    SizedBox(height: 8),
                                    Text(
                                      data['description'] ?? '',
                                      style: TextStyle(fontSize: 16, color: colorScheme.onSurface.withOpacity(0.85), fontFamily: 'JannaR'),
                                      maxLines: 5,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 20),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Container(
                                padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                decoration: BoxDecoration(
                                  color: status == 'active'
                                      ? Colors.green[100]
                                      : status == 'expired'
                                      ? Colors.red[100]
                                      : Colors.orange[100],
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  status == 'active'
                                      ? 'نشط'
                                      : status == 'expired'
                                      ? 'منتهي'
                                      : 'قيد المراجعة',
                                  style: TextStyle(
                                    color: status == 'active'
                                        ? Colors.green[800]
                                        : status == 'expired'
                                        ? Colors.red[800]
                                        : Colors.orange[800],
                                    fontWeight: FontWeight.bold,
                                    fontFamily: 'JannaR',
                                    fontSize: 15,
                                  ),
                                ),
                              ),
                              SizedBox(width: 14),
                              if (expireDate != null && expireDate.isAfter(DateTime.now()) && status == 'active')
                                Expanded(
                                  child: CountdownTimerWidget(expiryDate: expireDate, expiryDateColor: Colors.lightBlue, type: 'ad', fun: fetchUserAds),
                                ),
                              if (status == 'pending' && data['renewal_requested_at'] != null) Text('جاري مراجعة طلب إعادة التجديد', style: TextStyle(fontFamily: 'JannaR')),
                              if (status == 'expired')
                                ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.green,
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                  ),
                                  onPressed: () {
                                    showDialog(
                                      context: context,
                                      builder: (context) {
                                        return MediaQuery(
                                          data: MediaQuery.of(context).copyWith(textScaleFactor: .9),
                                          child: AlertDialog(
                                            title: Text('طلب تجديد الإعلان', style: TextStyle(fontFamily: 'JannaR')),
                                            content: Text('هل ترغب في إرسال طلب لتجديد هذا الإعلان؟', style: TextStyle(fontFamily: 'JannaR')),
                                            actions: [
                                              TextButton(
                                                onPressed: () => Navigator.of(context).pop(),
                                                child: Text('إلغاء', style: TextStyle(fontFamily: 'JannaR')),
                                              ),
                                              ElevatedButton(
                                                style: ElevatedButton.styleFrom(
                                                  backgroundColor: Colors.green,
                                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                                ),
                                                onPressed: () async {
                                                  await FirebaseFirestore.instance.collection('ads').doc(ad.id).update({'status': 'pending', 'renewal_requested_at': FieldValue.serverTimestamp()});
                                                  fetchUserAds();
                                                  Navigator.of(context).pop();
                                                  ScaffoldMessenger.of(context).showSnackBar(
                                                    SnackBar(
                                                      content: Text('تم إرسال طلب التجديد بنجاح', style: TextStyle(fontFamily: 'JannaR')),
                                                      duration: Duration(seconds: 2),
                                                    ),
                                                  );
                                                },
                                                child: Text('تأكيد', style: TextStyle(fontFamily: 'JannaR')),
                                              ),
                                            ],
                                          ),
                                        );
                                      },
                                    );
                                  },
                                  child: Text(
                                    'إرسال طلب تجديد',
                                    style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w500, fontFamily: 'JannaR'),
                                  ),
                                ),
                            ],
                          ),
                          SizedBox(height: 12),
                          Divider(color: colorScheme.onSurface.withOpacity(0.2), thickness: 1),
                          SizedBox(height: 12),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  Icon(Icons.info_outline, color: colorScheme.primary, size: 20),
                                  SizedBox(width: 4),
                                  Text(
                                    'رقم الإعلان:',

                                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: colorScheme.primary, fontFamily: 'JannaR'),
                                  ),
                                ],
                              ),

                              Expanded(
                                child: Text(
                                  ad.id,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(fontSize: 16, color: colorScheme.onSurface, fontFamily: 'JannaR'),
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  Icon(Icons.date_range, color: colorScheme.secondary, size: 20),
                                  SizedBox(width: 4),
                                  Text(
                                    'تاريخ الإضافة:',
                                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: colorScheme.secondary, fontFamily: 'JannaR'),
                                  ),
                                ],
                              ),
                              Text(
                                DateFormat('yyyy-MM-dd – kk:mm', 'ar_SA').format((data['created_at'].toDate())),
                                style: TextStyle(fontSize: 16, color: colorScheme.secondary, fontFamily: 'JannaR'),
                              ),
                            ],
                          ),
                          SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  Icon(Icons.date_range, color: colorScheme.error, size: 20),
                                  SizedBox(width: 4),
                                  Text(
                                    'تاريخ الانتهاء:',
                                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: colorScheme.error, fontFamily: 'JannaR'),
                                  ),
                                ],
                              ),

                              Text(
                                expireDate != null ? DateFormat('yyyy-MM-dd', 'ar_SA').format(expireDate) : 'غير محدد',
                                style: TextStyle(fontSize: 16, color: colorScheme.error, fontFamily: 'JannaR'),
                              ),
                            ],
                          ),
                          SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  Icon(Icons.remove_red_eye, color: colorScheme.primary, size: 20),
                                  SizedBox(width: 4),
                                  Text(
                                    'المشاهدات',
                                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: colorScheme.primary, fontFamily: 'JannaR'),
                                  ),
                                ],
                              ),
                              Text(
                                "مشاهدة ${data['views'] ?? 0}",
                                style: TextStyle(fontSize: 16, color: Colors.green, fontWeight: FontWeight.bold, fontFamily: 'JannaR'),
                              ),
                            ],
                          ),
                          SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  Icon(Icons.touch_app, color: colorScheme.primary, size: 20),
                                  SizedBox(width: 4),
                                  Text(
                                    'الضغطات',
                                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: colorScheme.primary, fontFamily: 'JannaR'),
                                  ),
                                ],
                              ),
                              Text(
                                "${data['clicks'] ?? 0} ضغطة",
                                style: TextStyle(fontSize: 16, color: Colors.green, fontWeight: FontWeight.bold, fontFamily: 'JannaR'),
                              ),
                            ],
                          ),
                          SizedBox(height: 12),
                        ],
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }
}
