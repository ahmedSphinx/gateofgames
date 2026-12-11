import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:gateofgames/screens/user_screens/app_reviews_page.dart';

class AdminAppReviewsDashboard extends StatefulWidget {
  const AdminAppReviewsDashboard({super.key});

  @override
  State<AdminAppReviewsDashboard> createState() => _AdminAppReviewsDashboardState();
}

class _AdminAppReviewsDashboardState extends State<AdminAppReviewsDashboard> {
  String? editingId;
  final _formKey = GlobalKey<FormState>();
  Map<String, dynamic> editData = {};
  List<DocumentSnapshot> _reviews = [];
  bool _loading = true;
  String? _error;

  Future<void> deleteReview(String docId) async {
    await FirebaseFirestore.instance.collection('reviews').doc(docId).delete();
  }

  Future<void> updateReview(String docId, Map<String, dynamic> data) async {
    await FirebaseFirestore.instance.collection('reviews').doc(docId).update(data);
  }

  void startEdit(String docId, Map<String, dynamic> data) {
    setState(() {
      editingId = docId;
      editData = Map<String, dynamic>.from(data);
    });
  }

  void cancelEdit() {
    setState(() {
      editingId = null;
      editData = {};
    });
  }

  Future<void> fetchReviews() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final snap = await FirebaseFirestore.instance.collection('reviews').orderBy('order', descending: false).get();
      setState(() {
        _reviews = snap.docs;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error = 'حدث خطأ أثناء جلب البيانات';
        _loading = false;
      });
    }
  }

  Future<void> addReviewDialog() async {
    Map<String, dynamic> newReview = {'productName': '', 'rating': 5.0, 'feedback': '', 'published': true, 'isfromStore': false};
    final formKey = GlobalKey<FormState>();
    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            title: const Text('إضافة تقييم جديد', style: TextStyle(fontFamily: 'JannaR')),
            content: Form(
              key: formKey,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    if (!newReview['isfromStore'])
                      TextFormField(
                        decoration: const InputDecoration(labelText: 'اسم المنتج'),
                        onChanged: (v) => newReview['productName'] = v,
                        validator: (v) => v == null || v.isEmpty ? 'مطلوب' : null,
                      ),
                    TextFormField(
                      decoration: const InputDecoration(labelText: 'التقييم (1-5)'),
                      keyboardType: TextInputType.number,
                      initialValue: '5',
                      onChanged: (v) => newReview['rating'] = double.tryParse(v) ?? 5.0,
                      validator: (v) {
                        final val = double.tryParse(v ?? '');
                        if (val == null || val < 1 || val > 5) return 'بين 1 و 5';
                        return null;
                      },
                    ),
                    TextFormField(
                      decoration: const InputDecoration(labelText: 'التعليق'),
                      onChanged: (v) => newReview['feedback'] = v,
                    ),
                    SwitchListTile(value: newReview['published'], onChanged: (v) => setState(() => newReview['published'] = v), title: const Text('نشر التقييم')),
                    SwitchListTile(value: newReview['isfromStore'], onChanged: (v) => setState(() => newReview['isfromStore'] = v), title: const Text('من متجر التطبيقات')),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
              ElevatedButton(
                onPressed: () async {
                  if (formKey.currentState?.validate() ?? false) {
                    final now = DateTime.now();
                    await FirebaseFirestore.instance.collection('reviews').add({...newReview, 'createdAt': now, 'order': _reviews.length, 'userPhone': 'admin'});
                    Navigator.pop(ctx);
                    fetchReviews();
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تمت إضافة التقييم')));
                  }
                },
                child: const Text('إضافة'),
              ),
            ],
          );
        },
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    fetchReviews();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        foregroundColor: Colors.white,
        title: const Text(
          'لوحة تحكم تقييمات التطبيق',
          style: TextStyle(fontFamily: 'JannaR', color: Colors.white),
        ),
        backgroundColor: Colors.deepPurple,
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle, color: Colors.white),
            tooltip: 'إضافة تقييم',
            onPressed: addReviewDialog,
          ),
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            tooltip: 'تحديث',
            onPressed: fetchReviews,
          ),
          IconButton(
            icon: const Icon(Icons.open_in_new, color: Colors.white),
            tooltip: 'انتقال للصفحه',
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => AppReviewsPage())),
          ),
        ],
      ),
      backgroundColor: Theme.of(context).colorScheme.background,
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
          ? Center(
              child: Text(_error!, style: const TextStyle(fontFamily: 'JannaR')),
            )
          : _reviews.isEmpty
          ? const Center(
              child: Text('لا توجد تقييمات', style: TextStyle(fontFamily: 'JannaR')),
            )
          : Padding(
              padding: const EdgeInsets.symmetric(vertical: 12.0),
              child: ReorderableListView.builder(
                itemCount: _reviews.length,
                onReorder: (oldIndex, newIndex) async {
                  if (newIndex > oldIndex) newIndex--;
                  final moved = _reviews.removeAt(oldIndex);
                  _reviews.insert(newIndex, moved);
                  for (int i = 0; i < _reviews.length; i++) {
                    await _reviews[i].reference.update({'order': i});
                  }
                  setState(() {});
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم تحديث ترتيب التقييمات')));
                },
                itemBuilder: (context, i) {
                  final doc = _reviews[i];
                  final data = doc.data() as Map<String, dynamic>;
                  final isEditing = editingId == doc.id;
                  return Card(
                    key: ValueKey(doc.id),
                    margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                    color: isEditing ? (Theme.of(context).colorScheme.brightness == Brightness.dark ? Colors.yellow[800] : Colors.yellow[100]) : null,
                    elevation: isEditing ? 8 : 3,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    child: Padding(
                      padding: const EdgeInsets.all(18.0),
                      child: isEditing
                          ? Form(
                              key: _formKey,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    'تعديل التقييم',
                                    style: TextStyle(fontFamily: 'JannaR', fontWeight: FontWeight.bold, color: Colors.deepPurple[700], fontSize: 17),
                                  ),
                                  const SizedBox(height: 10),
                                  TextFormField(
                                    initialValue: editData['productName'] ?? '',
                                    decoration: const InputDecoration(labelText: 'اسم المنتج'),
                                    onChanged: (v) => editData['productName'] = v,
                                  ),
                                  TextFormField(
                                    initialValue: (editData['rating'] ?? '').toString(),
                                    decoration: const InputDecoration(labelText: 'التقييم (1-5)'),
                                    keyboardType: TextInputType.number,
                                    onChanged: (v) => editData['rating'] = double.tryParse(v) ?? 0,
                                  ),
                                  TextFormField(
                                    initialValue: editData['feedback'] ?? '',
                                    decoration: const InputDecoration(labelText: 'التعليق'),
                                    onChanged: (v) => editData['feedback'] = v,
                                  ),
                                  SwitchListTile(value: editData['published'] ?? true, onChanged: (v) => setState(() => editData['published'] = v), title: const Text('نشر التقييم')),
                                  SwitchListTile(value: editData['isfromStore'] ?? true, onChanged: (v) => setState(() => editData['isfromStore'] = v), title: const Text('من متجر التطبيقات')),
                                  Row(
                                    children: [
                                      ElevatedButton(
                                        onPressed: () async {
                                          await updateReview(doc.id, editData);
                                          cancelEdit();
                                          fetchReviews();
                                          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم حفظ التعديلات')));
                                        },
                                        child: const Text('حفظ'),
                                      ),
                                      const SizedBox(width: 12),
                                      OutlinedButton(onPressed: cancelEdit, child: const Text('إلغاء')),
                                    ],
                                  ),
                                ],
                              ),
                            )
                          : Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Row(
                                  children: [
                                    Text('الترتيب: ${data['order'] ?? ''}', style: const TextStyle(fontSize: 13)),
                                    const Spacer(),
                                    IconButton(
                                      icon: const Icon(Icons.edit, color: Colors.deepPurple),
                                      onPressed: () => startEdit(doc.id, data),
                                      tooltip: 'تعديل',
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.delete, color: Colors.red),
                                      onPressed: () async {
                                        await deleteReview(doc.id);
                                        fetchReviews();
                                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم حذف التقييم')));
                                      },
                                      tooltip: 'حذف',
                                    ),
                                  ],
                                ),
                                Row(
                                  children: [
                                    Icon(Icons.star, color: Colors.amber, size: 20),
                                    Text('${data['rating'] ?? ''}', style: const TextStyle(fontWeight: FontWeight.bold)),
                                    const SizedBox(width: 8),
                                    if (data['isfromStore'] == true) Image.asset('assets/images/googleplay.png', width: 20, height: 20),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(data['productName'] ?? '', style: const TextStyle(fontFamily: 'JannaR', fontSize: 15)),
                                    ),
                                  ],
                                ),
                                if ((data['feedback'] ?? '').toString().isNotEmpty)
                                  Padding(
                                    padding: const EdgeInsets.only(top: 8.0),
                                    child: Text(data['feedback'], style: const TextStyle(fontFamily: 'JannaR', fontSize: 15)),
                                  ),
                                Row(
                                  children: [
                                    Icon(Icons.phone, size: 16, color: Colors.grey[700]),
                                    const SizedBox(width: 4),
                                    Text(data['userPhone'] ?? '', style: const TextStyle(fontSize: 13)),
                                    const Spacer(),
                                    Text('ID: ${doc.id.substring(0, 6)}...', style: const TextStyle(fontSize: 11, color: Colors.grey)),
                                  ],
                                ),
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
