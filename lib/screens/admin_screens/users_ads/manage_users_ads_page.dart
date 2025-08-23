import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:gateofgames/global/app_colors.dart';
import 'package:gateofgames/global/constarcts.dart';
import 'package:gateofgames/global/app_data.dart';
import 'package:gateofgames/screens/admin_screens/review_orders_page.dart';
import 'package:gateofgames/screens/admin_screens/users_ads/manage_ads_packages_page.dart';
import 'package:gateofgames/widgets/showdate.dart';
import 'package:url_launcher/url_launcher.dart';

class AdminAdsPage extends StatefulWidget {
  const AdminAdsPage({super.key});
  @override
  State<AdminAdsPage> createState() => _AdminAdsPageState();
}

class _AdminAdsPageState extends State<AdminAdsPage> with TickerProviderStateMixin {
  TabController? _tabController;
  List<Map> _packages = [];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    FirebaseFirestore.instance.collection('adPackages').snapshots().listen((snapshot) {
      final pkgs = snapshot.docs.where((doc) => doc['package_id'] != null).map((doc) => doc.data()).toList();
      // Add 1 for 'All Ads' tab
      final tabCount = pkgs.length + 1;
      if (_tabController == null || _tabController!.length != tabCount) {
        _tabController?.dispose();
        setState(() {
          _tabController = TabController(length: tabCount, vsync: this);
          _packages = pkgs;
        });
      }
    });
    AdsData.fetchAds();
  }

  @override
  void dispose() {
    _tabController?.dispose();
    super.dispose();
  }

  void _updateStatus(String adId, String status) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => MediaQuery(
        data: MediaQuery.of(context).copyWith(textScaleFactor: .9),
        child: AlertDialog(
          title: Text(status == 'active' ? 'تأكيد القبول' : 'تأكيد الرفض'),
          content: Text(status == 'active' ? 'هل تريد قبول هذا الإعلان؟' : 'هل تريد رفض هذا الإعلان؟'),
          actions: [
            TextButton(child: Text('إلغاء'), onPressed: () => Navigator.pop(context, false)),
            ElevatedButton(child: Text('تأكيد'), onPressed: () => Navigator.pop(context, true)),
          ],
        ),
      ),
    );
    if (confirm != true) return;
    try {
      await FirebaseFirestore.instance.collection('ads').doc(adId).update({'status': status, 'approved_at': FieldValue.serverTimestamp()});
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('تم تحديث حالة الإعلان')));
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('حدث خطأ أثناء تحديث الحالة')));
    }
  }

  void _showAdDetails(Map<String, dynamic> ad, String id) {
    showDialog(
      context: context,
      builder: (context) => MediaQuery(
        data: MediaQuery.of(context).copyWith(textScaleFactor: .9),
        child: MediaQuery(
          data: MediaQuery.of(context).copyWith(textScaleFactor: .9),
          child: Dialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: CachedNetworkImage(
                          imageUrl: ad['image_url'] ?? '',
                          height: 200,
                          width: double.infinity,
                          fit: BoxFit.cover,
                          placeholder: (context, url) => SizedBox(height: 200, child: Center(child: CircularProgressIndicator())),
                          errorWidget: (context, url, error) => SizedBox(
                            height: 200,
                            child: Center(child: Icon(Icons.broken_image, size: 40, color: Colors.grey)),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: 16),
                    Text(ad['title'], style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                    SizedBox(height: 8),
                    Text("الباقة: ${ad['package_name']}", style: TextStyle(fontWeight: FontWeight.w600)),
                    Text("السعر: ${ad['price']} جنيه"),
                    Text("المدة: ${ad['duration_days']} يوم"),
                    if (ad['link'] != null && ad['link'].toString().isNotEmpty)
                      InkWell(
                        onTap: () => showDialog(
                          context: context,
                          builder: (context) => MediaQuery(
                            data: MediaQuery.of(context).copyWith(textScaleFactor: .9),
                            child: AlertDialog(
                              title: Text(
                                'الرابط',
                                style: TextStyle(fontFamily: 'JannaR', color: Colors.deepPurple),
                              ),
                              content: SelectableText(
                                ad['link'],
                                style: TextStyle(color: Colors.blue, fontWeight: FontWeight.bold, fontSize: 16),
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(context),
                                  child: Text('إغلاق', style: TextStyle(fontFamily: 'JannaR')),
                                ),
                              ],
                            ),
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.link, color: Colors.blue, size: 20),
                            SizedBox(width: 6),
                            Text(
                              "الرابط: ${ad['link']}",
                              style: TextStyle(color: Colors.blue, decoration: TextDecoration.underline, fontWeight: FontWeight.w600, fontSize: 15),
                            ),
                          ],
                        ),
                      ),
                    if (ad['renewal_requested_at'] != null)
                      Container(
                        margin: EdgeInsets.only(top: 6),
                        padding: EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(color: Colors.deepPurple[50], borderRadius: BorderRadius.circular(8)),
                        child: Row(
                          children: [
                            Icon(Icons.refresh, color: Colors.deepPurple, size: 18),
                            SizedBox(width: 6),
                            Text(
                              "طلب تجديد بتاريخ: ${CountdownTimerWidget.formatDate(ad['renewal_requested_at'], handm: true)}",
                              style: TextStyle(color: Colors.deepPurple, fontWeight: FontWeight.bold, fontSize: 15),
                            ),
                          ],
                        ),
                      ),
                    if (ad['status'] == 'pending' && ad['renewal_requested_at'] != null)
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.deepPurple,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                        icon: Icon(Icons.refresh, color: Colors.white),
                        label: Text(
                          'تجديد الإعلان',
                          style: TextStyle(color: Colors.white, fontFamily: 'JannaR', fontWeight: FontWeight.bold),
                        ),
                        onPressed: () async {
                          setState(() {});
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('تم إرسال طلب التجديد بنجاح', style: TextStyle(fontFamily: 'JannaR')),
                              duration: Duration(seconds: 2),
                            ),
                          );
                        },
                      ),
                    if (ad['owner'] != null)
                      Row(
                        children: [
                          Icon(Icons.person, color: Colors.grey[700], size: 18),
                          SizedBox(width: 6),
                          PopupMenuButton<String>(
                            child: Row(
                              children: [
                                Text(
                                  "المستخدم: ",
                                  style: TextStyle(color: Colors.grey[700], fontSize: 14, fontWeight: FontWeight.w500),
                                ),
                                Text(
                                  "  ${ad['owner']}",
                                  textDirection: TextDirection.ltr,
                                  style: TextStyle(color: Colors.blue[700], fontSize: 14, fontWeight: FontWeight.w500),
                                ),
                              ],
                            ),

                            onSelected: (value) {
                              if (value == 'call') {
                                final phoneNumber = ad['owner'] ?? '';
                                if (phoneNumber.isNotEmpty) {
                                  launch('tel:$phoneNumber');
                                }
                              } else if (value == 'info') {
                                // Handle info action
                                FirebaseFirestore.instance.collection('users').doc(ad['owner']).get().then((userDoc) {
                                  if (userDoc.exists) {
                                    Navigator.pop(context);
                                    showUserDataDialog(userDoc.data());
                                  } else {
                                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('المستخدم غير موجود')));
                                  }
                                });
                              }
                            },
                            itemBuilder: (context) => [
                              PopupMenuItem(
                                value: 'info',
                                child: Row(
                                  children: const [
                                    Icon(Icons.info_outline_rounded, color: Colors.blue),
                                    SizedBox(width: 8),
                                    Text('بيانات', style: TextStyle(fontFamily: 'JannaR')),
                                  ],
                                ),
                              ),
                              PopupMenuItem(
                                value: 'call',
                                child: Row(
                                  children: const [
                                    Icon(Icons.phone, color: Colors.green),
                                    SizedBox(width: 8),
                                    Text('اتصال', style: TextStyle(fontFamily: 'JannaR')),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          style: TextButton.styleFrom(
                            foregroundColor: Colors.deepPurple,
                            textStyle: TextStyle(fontFamily: 'JannaR', fontWeight: FontWeight.bold),
                          ),
                          child: Text('إغلاق'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MediaQuery(
      data: MediaQuery.of(context).copyWith(textScaleFactor: .9),
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            "مراجعة الإعلانات",
            style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold, fontFamily: 'JannaR', color: Colors.white),
          ),
          backgroundColor: Colors.deepPurple,
          actions: [
            ElevatedButton.icon(
              icon: Icon(Icons.info_outline, color: Colors.white),
              label: Text('الباقات'),
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => AdminAdPackagesPage())),
            ),
          ],
          bottom: _tabController != null && _packages.isNotEmpty
              ? TabBar(
                  dividerColor: Colors.transparent,

                  controller: _tabController,
                  isScrollable: false,
                  tabs: [
                    Tab(text: 'كل الإعلانات'),
                    ..._packages.map((pkg) => Tab(text: pkg['name'])),
                  ],
                )
              : null,
        ),
        body: _tabController != null && _packages.isNotEmpty
            ? TabBarView(
                controller: _tabController,
                children: [
                  // All Ads Tab
                  StreamBuilder<QuerySnapshot>(
                    stream: FirebaseFirestore.instance.collection('ads').snapshots(),
                    builder: (context, adSnapshot) {
                      if (adSnapshot.connectionState == ConnectionState.waiting) {
                        return Center(child: CircularProgressIndicator());
                      }
                      if (!adSnapshot.hasData || adSnapshot.data!.docs.isEmpty) {
                        return Center(child: Text("لا توجد إعلانات"));
                      }
                      final ads = adSnapshot.data!.docs;
                      return adsWidget(ads);
                    },
                  ),
                  // Package-specific tabs
                  ..._packages.map((pkg) {
                    return StreamBuilder<QuerySnapshot>(
                      stream: FirebaseFirestore.instance.collection('ads').where('package_name', whereIn: [pkg['name']]).snapshots(),
                      builder: (context, adSnapshot) {
                        if (adSnapshot.connectionState == ConnectionState.waiting) {
                          return Center(child: CircularProgressIndicator());
                        }
                        if (!adSnapshot.hasData || adSnapshot.data!.docs.isEmpty) {
                          return Center(child: Text("لا توجد إعلانات لهذه الباقة"));
                        }
                        final ads = adSnapshot.data!.docs;
                        return adsWidget(ads);
                      },
                    );
                  }),
                ],
              )
            : Center(child: CircularProgressIndicator()),
      ),
    );
  }

  ListView adsWidget(List<QueryDocumentSnapshot<Object?>> ads) {
    return ListView.builder(
      itemCount: ads.length,
      itemBuilder: (context, index) {
        final ad = ads[index].data() as Map<String, dynamic>;
        DateTime? expireDate;
        final expireRaw = ad['expire_date'];
        if (expireRaw != null) {
          if (expireRaw is Timestamp) {
            expireDate = expireRaw.toDate();
          } else if (expireRaw is String) {
            expireDate = DateTime.tryParse(expireRaw);
          }
        }

        return Card(
          margin: EdgeInsets.all(12),
          elevation: 8,
          shadowColor: Colors.deepPurple.withOpacity(0.15),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          child: InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: () => _showAdDetails(ad, ads[index].id),
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: CachedNetworkImage(
                          imageUrl: ad['image_url'] ?? '',
                          height: 80,
                          width: 80,
                          fit: BoxFit.cover,
                          placeholder: (context, url) => Container(height: 80, width: 80, alignment: Alignment.center, child: CircularProgressIndicator()),
                          errorWidget: (context, url, error) => SizedBox(
                            height: 80,
                            width: 80,
                            child: Center(child: Icon(Icons.broken_image, size: 36, color: Colors.grey)),
                          ),
                        ),
                      ),
                      SizedBox(width: 18),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              ad['title'],
                              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.deepPurple),
                            ),
                            SizedBox(height: 6),
                            Text(
                              "${ad['package_name']} • ${ad['price']} جنيه",
                              style: TextStyle(color: Colors.deepPurple[400], fontWeight: FontWeight.w600),
                            ),
                            if (ad['owner'] != null)
                              Row(
                                children: [
                                  Icon(Icons.person, color: Colors.grey[700], size: 18),
                                  SizedBox(width: 6),
                                  Expanded(
                                    child: Text(
                                      "المستخدم: ${ad['owner']}",
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(color: Colors.grey[700], fontSize: 13, fontWeight: FontWeight.w500),
                                    ),
                                  ),
                                ],
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.timer, color: Colors.grey[600], size: 18),
                          SizedBox(width: 4),
                          Text(
                            "المدة: ${ad['duration_days']} يوم",
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(color: Colors.grey[600], fontWeight: FontWeight.w500),
                          ),
                        ],
                      ),
                      SizedBox(width: 4),

                      if (ad['expire_date'] != null)
                        Expanded(
                          child: CountdownTimerWidget(
                            expiryDate: ad['expire_date'] is Timestamp ? ad['expire_date'].toDate() : DateTime.tryParse(ad['expire_date'].toString()),
                            expiryDateColor: Colors.lightBlue,
                            type: 'ad',
                          ),
                        ),
                    ],
                  ),
                  SizedBox(height: 10),
                  if (ad['link'] != null && ad['link'].toString().isNotEmpty)
                    Row(
                      children: [
                        Icon(Icons.link, color: Colors.blue, size: 18),
                        SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            "الرابط: ${ad['link']}",
                            style: TextStyle(color: Colors.blue, decoration: TextDecoration.underline, fontWeight: FontWeight.w600, fontSize: 15),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  if (ad['renewal_requested_at'] != null)
                    Container(
                      margin: EdgeInsets.only(top: 8),
                      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.deepPurple[50],
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: Colors.deepPurple[200]!),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.refresh, color: Colors.deepPurple, size: 20),
                          SizedBox(width: 8),
                          Text(
                            "طلب تجديد بتاريخ: ${CountdownTimerWidget.formatDate(ad['renewal_requested_at'], handm: true)}",
                            style: TextStyle(color: Colors.deepPurple, fontWeight: FontWeight.bold, fontSize: 15),
                          ),
                        ],
                      ),
                    ),
                  SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      if (ad['status'] == 'pending')
                        Row(
                          children: [
                            Icon(Icons.hourglass_top, color: Colors.orange, size: 18),
                            SizedBox(width: 4),
                            Text(
                              "الحالة: قيد المراجعة",
                              style: TextStyle(color: Colors.orange, fontWeight: FontWeight.bold),
                            ),
                          ],
                        )
                      else
                        Row(
                          children: [
                            Icon(ad['status'] == 'active' ? Icons.check_circle : Icons.cancel, color: ad['status'] == 'active' ? Colors.green : Colors.red, size: 18),
                            SizedBox(width: 4),
                            Text(
                              "الحالة: ${ad['status']}",
                              style: TextStyle(color: ad['status'] == 'active' ? Colors.green : Colors.red, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                    ],
                  ),
                  if (ad['status'] == 'expired' && ad['renewal_requested_at'] != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 10.0),
                      child: Row(
                        children: [
                          Expanded(
                            child: Tooltip(
                              message: 'قبول تجديد الإعلان',
                              child: ElevatedButton.icon(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.green,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                  elevation: 2,
                                ),
                                icon: Icon(Icons.check, color: Colors.white),
                                label: Text(
                                  'قبول تجديد الإعلان',
                                  style: TextStyle(color: Colors.white, fontFamily: 'JannaR', fontWeight: FontWeight.bold),
                                ),
                                onPressed: () async {
                                  await FirebaseFirestore.instance.collection('ads').doc(ads[index].id).update({
                                    'status': 'active',
                                    'expire_date': Timestamp.fromDate(DateTime.now().add(Duration(days: ad['duration_days']))),
                                    'approved_at': FieldValue.serverTimestamp(),

                                    'renewal_requested_at': null,
                                  });
                                  setState(() {});
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text('تم قبول تجديد الإعلان', style: TextStyle(fontFamily: 'JannaR')),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),
                          SizedBox(width: 10),
                          Expanded(
                            child: Tooltip(
                              message: 'رفض طلب التجديد',
                              child: ElevatedButton.icon(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.red,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                  elevation: 2,
                                ),
                                icon: Icon(Icons.close, color: Colors.white),
                                label: Text(
                                  'رفض التجديد',
                                  style: TextStyle(color: Colors.white, fontFamily: 'JannaR', fontWeight: FontWeight.bold),
                                ),
                                onPressed: () async {
                                  await FirebaseFirestore.instance.collection('ads').doc(ads[index].id).update({'status': 'expired', 'renewal_requested_at': null});
                                  setState(() {});
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text('تم رفض طلب التجديد', style: TextStyle(fontFamily: 'JannaR')),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  if (ad['status'] == 'pending' && ad['renewal_requested_at'] != null)
                    Row(
                      children: [
                        Expanded(
                          child: Tooltip(
                            message: 'قبول طلب التجديد',
                            child: ElevatedButton.icon(
                              onPressed: () async {
                                await FirebaseFirestore.instance.collection('ads').doc(ads[index].id).update({
                                  'status': 'active',
                                  'expire_date': Timestamp.fromDate(DateTime.now().add(Duration(days: ad['duration_days']))),
                                  'renewal_requested_at': null,
                                  'approved_at': FieldValue.serverTimestamp(),
                                });
                                setState(() {});
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text('تم تجديد الإعلان بنجاح', style: TextStyle(fontFamily: 'JannaR')),
                                  ),
                                );
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.green,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                                elevation: 2,
                              ),
                              icon: Icon(Icons.check),
                              label: Text("قبول التجديد"),
                            ),
                          ),
                        ),
                        SizedBox(width: 10),
                        Expanded(
                          child: Tooltip(
                            message: 'رفض طلب التجديد',
                            child: ElevatedButton.icon(
                              onPressed: () async {
                                await FirebaseFirestore.instance.collection('ads').doc(ads[index].id).update({'status': 'expired', 'renewal_requested_at': null, 'approved_at': FieldValue.serverTimestamp()});
                                setState(() {});
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text('تم رفض طلب التجديد', style: TextStyle(fontFamily: 'JannaR')),
                                  ),
                                );
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.red,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                                elevation: 2,
                              ),
                              icon: Icon(Icons.close),
                              label: Text("رفض التجديد"),
                            ),
                          ),
                        ),
                      ],
                    )
                  //if (ad['status'] == 'active')
                  else
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Tooltip(
                          message: 'تغيير حالة الإعلان',
                          child: MediaQuery(
                            data: MediaQuery.of(context).copyWith(textScaleFactor: .9),
                            child: DropdownButton<String>(
                              value: ad['status'],
                              items: [
                                DropdownMenuItem(value: 'active', child: Text('نشط')),
                                DropdownMenuItem(value: 'rejected', child: Text('مرفوض')),
                                DropdownMenuItem(value: 'expired', child: Text('منتهي')),
                                DropdownMenuItem(value: 'pending', enabled: false, child: Text('')),
                              ],
                              onChanged: (value) {
                                if (value != null) {
                                  _updateStatus(ads[index].id, value);
                                }
                              },
                            ),
                          ),
                        ),
                        SizedBox(width: 8),
                        Tooltip(
                          message: 'حذف الإعلان',
                          child: IconButton(
                            icon: Icon(Icons.delete, color: Colors.red),
                            onPressed: () async {
                              final confirm = await showDialog<bool>(
                                context: context,
                                builder: (context) => MediaQuery(
                                  data: MediaQuery.of(context).copyWith(textScaleFactor: .9),
                                  child: AlertDialog(
                                    title: Text('تأكيد الحذف'),
                                    content: Text('هل تريد حذف هذا الإعلان؟'),
                                    actions: [
                                      TextButton(child: Text('إلغاء'), onPressed: () => Navigator.pop(context, false)),
                                      ElevatedButton(child: Text('تأكيد'), onPressed: () => Navigator.pop(context, true)),
                                    ],
                                  ),
                                ),
                              );
                              if (confirm == true) {
                                if (ad['image_url'] != null && ad['image_url'].toString().isNotEmpty) {
                                  try {
                                    var imageurl = ad['image_url'];
                                    FirebaseFirestore.instance.collection('ads').doc(ads[index].id).delete();
                                    final ref = FirebaseStorage.instance.refFromURL(imageurl);
                                    await ref.delete().then((value) {
                                      setState(() {});
                                    });
                                  } catch (e) {
                                    // Ignore if image not found or deletion fails
                                  }
                                }
                                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('تم حذف الإعلان')));
                              }
                            },
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void showUserDataDialog(user) {
    Constarcts.myLoggingF(user);
    showDialog(
      context: context,
      builder: (context) {
        final colorScheme = Theme.of(context).colorScheme;
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(textScaleFactor: .9),
          child: AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
            title: Row(
              children: [
                Icon(Icons.person, color: colorScheme.primary),
                SizedBox(width: 8),
                Text(
                  user['name'] ?? '-',
                  style: TextStyle(fontFamily: 'JannaR', color: colorScheme.onSurface),
                ),
              ],
            ),
            content: SizedBox(
              width: 350,
              child: ListView(
                shrinkWrap: true,
                children: [
                  GestureDetector(
                    onTap: () {
                      showDialog(
                        context: context,
                        builder: (context) => MediaQuery(
                          data: MediaQuery.of(context).copyWith(textScaleFactor: .9),
                          child: Dialog(
                            backgroundColor: Colors.transparent,
                            child: InteractiveViewer(
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(16),
                                child: CachedNetworkImage(
                                  imageUrl: user['profile'],
                                  fit: BoxFit.contain,
                                  placeholder: (context, url) => Container(
                                    height: 300,
                                    width: 300,
                                    color: Colors.grey[200],
                                    child: const Center(child: CircularProgressIndicator()),
                                  ),
                                  errorWidget: (context, url, error) => Container(
                                    height: 300,
                                    width: 300,
                                    color: Colors.grey[200],
                                    child: const Icon(Icons.error, color: Colors.red),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                    child: CircleAvatar(
                      radius: 60,
                      backgroundColor: Theme.of(context).colorScheme.primary.withOpacity(0.5),
                      child: ClipOval(
                        child: CachedNetworkImage(
                          imageUrl: user['profile'],
                          width: 100,
                          height: 100,
                          fit: BoxFit.cover,
                          placeholder: (context, url) => CircularProgressIndicator(strokeWidth: 2, color: Theme.of(context).colorScheme.primary),
                          errorWidget: (context, url, error) => Icon(Icons.person, color: Theme.of(context).colorScheme.onSurface, size: 32),
                        ),
                      ),
                    ),
                  ),

                  // --- Basic Info ---
                  Divider(color: colorScheme.primary.withOpacity(0.2)),
                  Text(
                    'البيانات الأساسية',
                    style: TextStyle(fontWeight: FontWeight.bold, color: colorScheme.primary, fontFamily: 'JannaR'),
                  ),
                  Divider(color: colorScheme.primary.withOpacity(0.2)),
                  ListTile(
                    leading: Icon(Icons.person, color: colorScheme.primary),
                    title: Text(
                      'الاسم',
                      style: TextStyle(fontFamily: 'JannaR', color: colorScheme.onSurface),
                    ),
                    subtitle: Text(
                      user['name'] ?? '-',
                      style: TextStyle(fontFamily: 'JannaR', color: colorScheme.onSurface),
                    ),
                  ),
                  ListTile(
                    leading: Icon(Icons.phone, color: colorScheme.primary),
                    title: Text(
                      'رقم الهاتف',
                      style: TextStyle(fontFamily: 'JannaR', color: colorScheme.onSurface),
                    ),
                    subtitle: Text(
                      user['phone'] ?? '-',
                      style: TextStyle(fontFamily: 'JannaR', color: colorScheme.onSurface),
                    ),
                  ),
                  if (user['birthday'] != null)
                    ListTile(
                      leading: Icon(Icons.cake, color: colorScheme.primary),
                      title: Text(
                        'تاريخ الميلاد',
                        style: TextStyle(fontFamily: 'JannaR', color: colorScheme.onSurface),
                      ),
                      subtitle: Text(
                        (user['birthday'] as Timestamp).toDate().toString().split(' ')[0],
                        style: TextStyle(fontFamily: 'JannaR', color: colorScheme.onSurface),
                      ),
                    ),
                  Divider(color: colorScheme.primary.withOpacity(0.2)),
                  // --- Status ---
                  Text(
                    'الحالة',
                    style: TextStyle(fontWeight: FontWeight.bold, color: colorScheme.primary, fontFamily: 'JannaR'),
                  ),
                  Divider(color: colorScheme.primary.withOpacity(0.2)),
                  ListTile(
                    leading: Icon(Icons.verified_user, color: user['isVerified'] == true ? Colors.green : colorScheme.outline),
                    title: Text(
                      'حالة التحقق',
                      style: TextStyle(fontFamily: 'JannaR', color: colorScheme.onSurface),
                    ),
                    subtitle: Text(
                      user['isVerified'] == true ? 'مفعل' : 'غير مفعل',
                      style: TextStyle(fontFamily: 'JannaR', color: colorScheme.onSurface),
                    ),
                  ),
                  ListTile(
                    leading: Icon(Icons.block, color: user['isBanned'] == true ? colorScheme.error : colorScheme.outline),
                    title: Text(
                      'حالة الحظر',
                      style: TextStyle(fontFamily: 'JannaR', color: colorScheme.onSurface),
                    ),
                    subtitle: Text(
                      user['isBanned'] == true ? 'محظور' : 'نشط',
                      style: TextStyle(fontFamily: 'JannaR', color: user['isBanned'] == true ? colorScheme.error : colorScheme.primary),
                    ),
                    trailing: Switch(
                      value: user['isBanned'] == true,
                      activeColor: colorScheme.error,
                      inactiveThumbColor: colorScheme.primary,
                      onChanged: (val) async {
                        await FirebaseFirestore.instance.collection('users').doc(user.id).update({'isBanned': val});
                        final updatedUser = await FirebaseFirestore.instance.collection('users').doc(user.id).get();
                        Navigator.of(context).pop();
                        showUserDataDialog(updatedUser);
                      },
                    ),
                  ),
                  ListTile(
                    leading: Icon(Icons.visibility, color: user['isOnline'] == true ? Colors.green : colorScheme.outline),
                    title: Text(
                      'متصل الآن',
                      style: TextStyle(fontFamily: 'JannaR', color: colorScheme.onSurface),
                    ),
                    subtitle: Text(
                      user['isOnline'] == true ? 'نعم' : 'لا',
                      style: TextStyle(fontFamily: 'JannaR', color: colorScheme.onSurface),
                    ),
                  ),
                  Divider(color: colorScheme.primary.withOpacity(0.2)),
                  // --- Stats ---
                  Text(
                    'النشاط والإحصائيات',
                    style: TextStyle(fontWeight: FontWeight.bold, color: colorScheme.primary, fontFamily: 'JannaR'),
                  ),
                  Divider(color: colorScheme.primary.withOpacity(0.2)),
                  ListTile(
                    leading: Icon(Icons.monetization_on, color: AppColors.coins),
                    title: Text(
                      'الرصيد',
                      style: TextStyle(fontFamily: 'JannaR', color: colorScheme.onSurface),
                    ),
                    subtitle: SelectableText(
                      '${user['coins'] ?? 0} نقطة',
                      style: TextStyle(fontFamily: 'JannaR', color: colorScheme.onSurface),
                    ),
                  ),
                  ListTile(
                    leading: Icon(Icons.calendar_today, color: colorScheme.primary),
                    title: Text(
                      'عدد الأيام المتتالية',
                      style: TextStyle(fontFamily: 'JannaR', color: colorScheme.onSurface),
                    ),
                    subtitle: SelectableText(
                      '${user['consecutiveDays'] ?? 0}',
                      style: TextStyle(fontFamily: 'JannaR', color: colorScheme.onSurface),
                    ),
                  ),
                  Card(
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 8.0),
                      leading: Icon(Icons.shopping_cart, color: colorScheme.primary),
                      title: Text(
                        'عدد الطلبات',
                        style: TextStyle(fontFamily: 'JannaR', color: colorScheme.onSurface),
                      ),
                      subtitle: SelectableText(
                        '${user['ordersCount'] ?? 0}',
                        style: TextStyle(fontFamily: 'JannaR', color: colorScheme.onSurface),
                      ),
                      trailing: IconButton(
                        icon: Icon(Icons.arrow_forward_ios_outlined, color: colorScheme.primary),
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => ReviewOrdersPage(userPhone: user.id, user: user.data()),
                          ),
                        ),
                      ),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => ReviewOrdersPage(userPhone: user.id, user: user.data()),
                        ),
                      ),
                    ),
                  ),
                  ListTile(
                    leading: Icon(Icons.group, color: colorScheme.primary),
                    title: Text(
                      'عدد الدعوات',
                      style: TextStyle(fontFamily: 'JannaR', color: colorScheme.onSurface),
                    ),
                    subtitle: SelectableText(
                      '${user['invitedCount'] ?? 0}',
                      style: TextStyle(fontFamily: 'JannaR', color: colorScheme.onSurface),
                    ),
                  ),
                  Divider(color: colorScheme.primary.withOpacity(0.2)),
                  // --- Invite Info ---
                  Text(
                    'الدعوات',
                    style: TextStyle(fontWeight: FontWeight.bold, color: colorScheme.primary, fontFamily: 'JannaR'),
                  ),
                  Divider(color: colorScheme.primary.withOpacity(0.2)),
                  ListTile(
                    leading: Icon(Icons.code, color: colorScheme.primary),
                    title: Text(
                      'كود الدعوة',
                      style: TextStyle(fontFamily: 'JannaR', color: colorScheme.onSurface),
                    ),
                    subtitle: SelectableText(
                      user['inviteCode'] ?? '-',
                      style: TextStyle(fontFamily: 'JannaR', color: colorScheme.onSurface),
                    ),
                  ),
                  ListTile(
                    leading: Icon(Icons.person_add, color: colorScheme.primary),
                    title: Text(
                      'دعاه بواسطة',
                      style: TextStyle(fontFamily: 'JannaR', color: colorScheme.onSurface),
                    ),
                    subtitle: SelectableText(
                      user['invitedBy'] == '' ? 'لم يتم الدعوة بواسطة أحد' : user['invitedBy'],
                      style: TextStyle(fontFamily: 'JannaR', color: colorScheme.onSurface),
                    ),
                  ),
                  Divider(color: colorScheme.primary.withOpacity(0.2)),
                  // --- Dates ---
                  Text(
                    'تواريخ الحساب',
                    style: TextStyle(fontWeight: FontWeight.bold, color: colorScheme.primary, fontFamily: 'JannaR'),
                  ),
                  Divider(color: colorScheme.primary.withOpacity(0.2)),
                  ListTile(
                    leading: Icon(Icons.date_range, color: colorScheme.primary),
                    title: Text(
                      'تاريخ الإنشاء',
                      style: TextStyle(fontFamily: 'JannaR', color: colorScheme.onSurface),
                    ),
                    subtitle: SelectableText(
                      user['createdAt'] != null ? (user['createdAt'] as Timestamp).toDate().toString().split(' ')[0] : '-',
                      style: TextStyle(fontFamily: 'JannaR', color: colorScheme.onSurface),
                    ),
                  ),
                  ListTile(
                    leading: Icon(Icons.login, color: colorScheme.primary),
                    title: Text(
                      'آخر تسجيل دخول',
                      style: TextStyle(fontFamily: 'JannaR', color: colorScheme.onSurface),
                    ),
                    subtitle: SelectableText(
                      user['lastLoginDate'] != null ? (user['lastLoginDate'] as Timestamp).toDate().toString().split(' ')[0] : '-',
                      style: TextStyle(fontFamily: 'JannaR', color: colorScheme.onSurface),
                    ),
                  ),
                  ListTile(
                    leading: Icon(Icons.access_time, color: colorScheme.primary),
                    title: Text(
                      'آخر ظهور',
                      style: TextStyle(fontFamily: 'JannaR', color: colorScheme.onSurface),
                    ),
                    subtitle: SelectableText(
                      user['lastSeen'] != null ? (user['lastSeen'] as Timestamp).toDate().toString().split(' ')[0] : '-',
                      style: TextStyle(fontFamily: 'JannaR', color: colorScheme.onSurface),
                    ),
                  ),
                  Divider(color: colorScheme.primary.withOpacity(0.2)),
                  // --- Lists ---
                  if (user['favList'] != null && user['favList'] is List && (user['favList'] as List).isNotEmpty)
                    Card(
                      child: ExpansionTile(
                        childrenPadding: const EdgeInsets.all(8.0),
                        leading: Icon(Icons.favorite_border_outlined, color: Colors.pink),
                        title: Text(
                          'المفضلات ${user['favList']?.length ?? 0}',
                          style: TextStyle(fontFamily: 'JannaR', color: colorScheme.onSurface),
                        ),
                        children: <Widget>[
                          FutureBuilder(
                            future: FirebaseFirestore.instance.collection('products').where(FieldPath.documentId, whereIn: user['favList']).get(),
                            builder: (context, asyncSnapshot) {
                              if (asyncSnapshot.connectionState == ConnectionState.waiting) {
                                return CircularProgressIndicator();
                              } else if (asyncSnapshot.hasError) {
                                return Text('Error: ${asyncSnapshot.error}', style: TextStyle(color: colorScheme.error));
                              } else {
                                if (asyncSnapshot.connectionState == ConnectionState.waiting && asyncSnapshot.data == null) {
                                  return Text(
                                    'لا توجد منتجات مفضلة',
                                    style: TextStyle(fontFamily: 'JannaR', color: colorScheme.onSurface),
                                  );
                                }
                                final products = asyncSnapshot.data?.docs ?? [];
                                return Column(
                                  children: [
                                    ...products.map(
                                      (doc) => ListTile(
                                        trailing: Icon(Icons.favorite, color: Colors.pink),

                                        leading: CachedNetworkImage(imageUrl: (doc['imageUrl'] ?? ''), width: 40, height: 40, fit: BoxFit.cover),
                                        title: SelectableText(
                                          doc['name'],
                                          style: TextStyle(fontFamily: 'JannaR', color: colorScheme.onSurface),
                                        ),
                                      ),
                                    ),
                                  ],
                                );
                              }
                            },
                          ),
                        ],
                      ),
                    ),

                  if (user['cartList'] != null && user['cartList'] is List && (user['cartList'] as List).isNotEmpty)
                    Card(
                      child: ExpansionTile(
                        childrenPadding: const EdgeInsets.all(8.0),
                        leading: Icon(Icons.shopping_cart, color: Colors.blue),
                        title: Text(
                          'عربة الشراء ${user['cartList']?.length ?? 0}',
                          style: TextStyle(fontFamily: 'JannaR', color: colorScheme.onSurface),
                        ),
                        children: <Widget>[
                          FutureBuilder(
                            future: (user['cartList'] != null && (user['cartList'] as List).isNotEmpty)
                                ? FirebaseFirestore.instance.collection('products').where(FieldPath.documentId, whereIn: (user['cartList'] as List).map((item) => item['productId']).toList()).get()
                                : Future.value(null),
                            builder: (context, asyncSnapshot) {
                              if (asyncSnapshot.connectionState == ConnectionState.waiting) {
                                return CircularProgressIndicator();
                              } else if (asyncSnapshot.hasError) {
                                Constarcts.myLoggingINS({'error': asyncSnapshot.error});
                                return Text('Error: ${asyncSnapshot.error}', style: TextStyle(color: colorScheme.error));
                              } else {
                                if (asyncSnapshot.data == null || (asyncSnapshot.data?.docs ?? []).isEmpty) {
                                  return Text(
                                    'لا توجد منتجات في عربة الشراء',
                                    style: TextStyle(fontFamily: 'JannaR', color: colorScheme.onSurface),
                                  );
                                }
                                final products = asyncSnapshot.data!.docs;
                                final cartList = user['cartList'] as List;
                                return Column(
                                  children: products.map<Widget>((doc) {
                                    final cartItem = cartList.firstWhere((item) => item['productId'] == doc.id, orElse: () => null);
                                    final qty = cartItem != null ? cartItem['qty'] ?? 1 : 1;
                                    return ListTile(
                                      leading: CachedNetworkImage(imageUrl: (doc['imageUrl'] ?? ''), width: 40, height: 40, fit: BoxFit.cover),
                                      title: SelectableText(
                                        doc['name'],
                                        style: TextStyle(fontFamily: 'JannaR', color: colorScheme.onSurface),
                                      ),
                                      subtitle: Text(
                                        'الكمية: $qty',
                                        style: TextStyle(fontFamily: 'JannaR', color: colorScheme.onSurface),
                                      ),
                                    );
                                  }).toList(),
                                );
                              }
                            },
                          ),
                        ],
                      ),
                    ),

                  if (user['invitedUsers'] != null && user['invitedUsers'] is List && (user['invitedUsers'] as List).isNotEmpty)
                    Card(
                      child: ExpansionTile(
                        childrenPadding: const EdgeInsets.all(8.0),
                        leading: Icon(Icons.group_add, color: colorScheme.primary),
                        title: Text(
                          'المستخدمون المدعوون${(user['invitedUsers'] as List).isNotEmpty ? (user['invitedUsers']).length.toString() : ''}',
                          style: TextStyle(fontFamily: 'JannaR', color: colorScheme.onSurface),
                        ),
                        children: [
                          ...((user['invitedUsers'] as List)
                              .map<Widget>(
                                (invitedUser) => ListTile(
                                  dense: true,
                                  leading: Icon(Icons.person, color: colorScheme.primary),
                                  title: Text(
                                    invitedUser.toString(),
                                    textDirection: TextDirection.ltr,
                                    style: TextStyle(fontFamily: 'JannaR', color: colorScheme.onSurface),
                                  ),
                                ),
                              )
                              .toList()),
                        ],
                      ),
                    ),
                  if (user['claimedDays'] != null && user['claimedDays'] is Map && (user['claimedDays'] as Map).isNotEmpty)
                    Card(
                      child: ExpansionTile(
                        childrenPadding: const EdgeInsets.all(8.0),
                        leading: Icon(Icons.calendar_view_day, color: colorScheme.primary),
                        title: Text(
                          'أيام المكافآت المستلمة',
                          style: TextStyle(fontFamily: 'JannaR', color: colorScheme.onSurface),
                        ),
                        children: [
                          ...(user['claimedDays'] as Map).entries.map(
                            (e) => Text(
                              ("${e.key}: ${e.value ? '✔' : '✗'}"),
                              style: TextStyle(fontFamily: 'JannaR', color: colorScheme.onSurface),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(
                  'إغلاق',
                  style: TextStyle(fontFamily: 'JannaR', color: colorScheme.primary),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
