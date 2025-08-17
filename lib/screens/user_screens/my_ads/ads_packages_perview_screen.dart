import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:gateofgames/screens/user_screens/my_ads/add_user_ad_page.dart';

class AdPackagesPage extends StatefulWidget {
  const AdPackagesPage({super.key});
  @override
  State<AdPackagesPage> createState() => _AdPackagesPageState();
}

class _AdPackagesPageState extends State<AdPackagesPage> {
  void _showPackageDetails(Map<String, dynamic> pkg, String packageId) {
    showDialog(
      context: context,
      builder: (context) => MediaQuery(
        data: MediaQuery.of(context).copyWith(textScaleFactor: .9),
        child: Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Icon(Icons.campaign, size: 50, color: Colors.deepPurple),
                SizedBox(height: 10),
                Text(pkg['name'], style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                SizedBox(height: 8),
                Text("${pkg['price']} جنيه", style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600)),
                SizedBox(height: 8),
                Text("المدة: ${pkg['duration_days']} يوم", style: TextStyle(fontSize: 18)),
                SizedBox(height: 18),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.deepPurple,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                    padding: EdgeInsets.symmetric(horizontal: 30, vertical: 12),
                  ),
                  onPressed: () {
                    pkg.addAll({'id': packageId});
                    Navigator.of(context).pop();
                    Navigator.of(context).push(MaterialPageRoute(builder: (context) => UploadAdPage(package: pkg)));
                  },
                  child: Text("اشترك الآن", style: TextStyle(fontSize: 16)),
                ),
                SizedBox(height: 8),
                TextButton(onPressed: () => Navigator.pop(context), child: Text('إغلاق')),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return MediaQuery(
      data: MediaQuery.of(context).copyWith(textScaleFactor: .9),
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            "اختر باقة الإعلان",
            style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold, fontFamily: 'JannaR', color: Colors.white),
          ),
          backgroundColor: Colors.deepPurple,
          actions: [IconButton(icon: Icon(Icons.refresh), tooltip: 'تحديث', onPressed: () => setState(() {}))],
        ),
        body: StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance.collection('adPackages').orderBy('order').snapshots(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return ListView.builder(
                itemCount: 3,
                itemBuilder: (context, i) => Card(
                  margin: EdgeInsets.all(16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                  elevation: 2,
                  child: Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Row(
                      children: [
                        Container(width: 40, height: 40, color: Colors.grey[300]),
                        SizedBox(width: 10),
                        Expanded(child: Container(height: 20, color: Colors.grey[300])),
                      ],
                    ),
                  ),
                ),
              );
            }
            if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
              return Center(child: Text("لا توجد باقات متاحة حالياً"));
            }
            final packages = snapshot.data!.docs;
            return Column(
              children: [
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.symmetric(vertical: 16, horizontal: 24),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(colors: [Colors.deepPurple.shade200, Colors.deepPurple.shade50]),
                    borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.campaign, color: Colors.deepPurple),
                      SizedBox(width: 10),
                      Text('عدد الباقات المتاحة: ', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      Text(
                        '${packages.length}',
                        style: TextStyle(color: Colors.deepPurple, fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    padding: EdgeInsets.all(16),
                    itemCount: packages.length,
                    itemBuilder: (context, index) {
                      final pkg = packages[index].data() as Map<String, dynamic>;
                      return Card(
                        color: theme.colorScheme.surface,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                        elevation: 5,
                        margin: EdgeInsets.only(bottom: 18),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(18),
                          onTap: () => _showPackageDetails(pkg, packages[index].id),
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              Padding(
                                padding: const EdgeInsets.all(24.0),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    Icon(Icons.campaign, size: 44, color: Colors.deepPurple),
                                    SizedBox(height: 10),
                                    Text(pkg['name'], style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                                    SizedBox(height: 5),
                                    Text("${pkg['price']} جنيه", style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
                                    SizedBox(height: 5),
                                    Text("المدة: ${pkg['duration_days']} يوم", style: TextStyle(fontSize: 16)),
                                    SizedBox(height: 15),
                                    Tooltip(
                                      message: 'اشترك في هذه الباقة',
                                      child: ElevatedButton(
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: Colors.deepPurple,
                                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                                          padding: EdgeInsets.symmetric(horizontal: 30, vertical: 12),
                                        ),
                                        onPressed: () => _showPackageDetails(pkg, packages[index].id),
                                        child: Text("اشترك الآن", style: TextStyle(fontSize: 16)),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              if (pkg['label'].toString().isNotEmpty)
                                Positioned(
                                  top: 5,
                                  left: 8,
                                  child: AnimatedScale(
                                    scale: 1.2,
                                    duration: const Duration(milliseconds: 350),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: list[index % list.length],
                                        borderRadius: const BorderRadius.only(topLeft: Radius.circular(18), bottomRight: Radius.circular(12)),
                                        boxShadow: [BoxShadow(color: list[index % list.length].withOpacity(0.18), blurRadius: 6, offset: const Offset(0, 2))],
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(Icons.local_offer, color: Colors.white, size: 14),
                                          const SizedBox(width: 3),
                                          Text(
                                            pkg['label'] ?? 'باقة',
                                            style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold, fontFamily: 'JannaR'),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  var list = [Colors.red, Colors.green, Colors.blue, Colors.yellow, Colors.orange];
}
