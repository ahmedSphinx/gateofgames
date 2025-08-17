import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class AdminAdPackagesPage extends StatefulWidget {
  const AdminAdPackagesPage({super.key});
  @override
  State<AdminAdPackagesPage> createState() => _AdminAdPackagesPageState();
}

class _AdminAdPackagesPageState extends State<AdminAdPackagesPage> {
  Future<void> _showPackageDialog({DocumentSnapshot? doc}) async {
    final isEdit = doc != null;
    final nameController = TextEditingController(text: doc?['name'] ?? '');
    final priceController = TextEditingController(text: doc?['price']?.toString() ?? '');
    final durationController = TextEditingController(text: doc?['duration_days']?.toString() ?? '');
    final labelController = TextEditingController(text: doc?['label'] ?? '');
    await showDialog(
      context: context,
      builder: (context) => MediaQuery(
        data: MediaQuery.of(context).copyWith(textScaleFactor: .9),
        child: Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(isEdit ? 'تعديل الباقة' : 'إضافة باقة جديدة', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                SizedBox(height: 16),
                TextField(
                  controller: nameController,
                  decoration: InputDecoration(labelText: 'اسم الباقة', border: OutlineInputBorder()),
                ),
                SizedBox(height: 10),
                TextField(
                  controller: priceController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(labelText: 'السعر (جنيه)', border: OutlineInputBorder()),
                ),
                SizedBox(height: 10),
                TextField(
                  controller: durationController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(labelText: 'المدة (أيام)', border: OutlineInputBorder()),
                ),
                TextField(
                  controller: labelController,
                  decoration: InputDecoration(labelText: 'التسمية', border: OutlineInputBorder()),
                ),
                SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(backgroundColor: Colors.deepPurple),
                        onPressed: () async {
                          final name = nameController.text.trim();
                          final price = int.tryParse(priceController.text.trim()) ?? 0;
                          final duration = int.tryParse(durationController.text.trim()) ?? 0;
                          if (name.isEmpty || price <= 0 || duration <= 0) return;
                          if (isEdit) {
                            await doc.reference.update({'name': name, 'price': price, 'duration_days': duration, 'label': labelController.text.trim()});
                          } else {
                            await FirebaseFirestore.instance
                                .collection('adPackages')
                                .add({'name': name, 'price': price, 'duration_days': duration, 'label': labelController.text.trim()})
                                .then((value) => value.update({'package_id': value.id}));
                          }
                          Navigator.pop(context);
                          setState(() {});
                        },
                        child: Text(isEdit ? 'حفظ التعديلات' : 'إضافة'),
                      ),
                    ),
                    SizedBox(width: 10),
                    Expanded(
                      child: TextButton(onPressed: () => Navigator.pop(context), child: Text('إلغاء')),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _deletePackage(DocumentSnapshot doc) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => MediaQuery(
        data: MediaQuery.of(context).copyWith(textScaleFactor: .9),
        child: AlertDialog(
          title: Text('تأكيد الحذف'),
          content: Text('هل تريد حذف هذه الباقة؟'),
          actions: [
            TextButton(child: Text('إلغاء'), onPressed: () => Navigator.pop(context, false)),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              onPressed: () => Navigator.pop(context, true),
              child: Text('حذف'),
            ),
          ],
        ),
      ),
    );
    if (confirm == true) {
      await doc.reference.delete();
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('تم حذف الباقة')));
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    return MediaQuery(
      data: MediaQuery.of(context).copyWith(textScaleFactor: .9),
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            'إدارة باقات الإعلانات',
            style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold, fontFamily: 'JannaR', color: Colors.white),
          ),
          backgroundColor: Colors.deepPurple,
          //  actions: [IconButton(icon: Icon(Icons.add, color: Colors.white), tooltip: 'إضافة باقة جديدة', onPressed: () => _showPackageDialog())],
        ),
        floatingActionButton: FloatingActionButton(
          backgroundColor: Colors.deepPurple,
          tooltip: 'إضافة باقة جديدة',
          child: Icon(Icons.add, color: Colors.white),
          onPressed: () => _showPackageDialog(),
        ),
        body: StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance.collection('adPackages').snapshots(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return Center(child: CircularProgressIndicator());
            }
            if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
              return Center(child: Text('لا توجد باقات متاحة حالياً'));
            }
            final packages = snapshot.data!.docs;
            return ListView.builder(
              padding: EdgeInsets.all(16),
              itemCount: packages.length,
              itemBuilder: (context, index) {
                final pkg = packages[index];
                return Card(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  elevation: 4,
                  margin: EdgeInsets.only(bottom: 16),
                  child: ListTile(
                    leading: Icon(Icons.campaign, color: Colors.deepPurple, size: 32),
                    title: Text(pkg['name'], style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                    subtitle: Text('${pkg['price']} جنيه • ${pkg['duration_days']} يوم', style: TextStyle(color: Colors.deepPurple)),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: Icon(Icons.edit, color: Colors.blue),
                          tooltip: 'تعديل',
                          onPressed: () => _showPackageDialog(doc: pkg),
                        ),
                        IconButton(
                          icon: Icon(Icons.delete, color: Colors.red),
                          tooltip: 'حذف',
                          onPressed: () => _deletePackage(pkg),
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
