import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:gateofgames/global/constarcts.dart';
import 'package:image_picker/image_picker.dart';

class UploadAdPage extends StatefulWidget {
  final Map<String, dynamic> package;
  const UploadAdPage({super.key, required this.package});
  @override
  _UploadAdPageState createState() => _UploadAdPageState();
}

class _UploadAdPageState extends State<UploadAdPage> {
  File? _selectedFile;
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _linkController = TextEditingController();
  final TextEditingController _descController = TextEditingController();
  bool _loading = false;

  Future<void> _pickFile() async {
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (picked != null) {
      setState(() {
        _selectedFile = File(picked.path);
      });
    }
  }

  void _removeFile() {
    setState(() {
      _selectedFile = null;
    });
  }

  Future<void> _uploadAd() async {
    if (_selectedFile == null || _titleController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('يرجى اختيار صورة وكتابة عنوان الإعلان')));
      return;
    }
    setState(() => _loading = true);
    try {
      String fileName = "ads/${DateTime.now().millisecondsSinceEpoch}.jpg";
      final ref = FirebaseStorage.instance.ref().child(fileName);
      await ref.putFile(_selectedFile!);
      String fileUrl = await ref.getDownloadURL();
      await FirebaseFirestore.instance.collection('ads').add({
        "package_id": widget.package['id'],
        "package_name": widget.package['name'],
        "price": widget.package['price'],
        "duration_days": widget.package['duration_days'],
        "expire_date": Timestamp.fromDate(DateTime.now().add(Duration(days: (int.tryParse(widget.package['duration_days'].toString()) ?? 0)))),
        "image_url": fileUrl,
        "title": _titleController.text,
        "description": _descController.text,
        "link": _linkController.text,
        "status": "pending",
        "created_at": FieldValue.serverTimestamp(),
        "owner": FirebaseAuth.instance.currentUser?.phoneNumber,
      });
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('تم إرسال الإعلان بنجاح!'), backgroundColor: Colors.green));
      Navigator.pop(context);
      Navigator.pop(context);
    } catch (e) {
      Constarcts.myLoggingINS(e);
      print("Error uploading ad: $e");
      if (e is FirebaseException) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('حدث خطأ أثناء رفع الإعلان: ${e.message}'), backgroundColor: Colors.red));
      } else {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('حدث خطأ غير متوقع'), backgroundColor: Colors.red));
      }
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('حدث خطأ أثناء رفع الإعلان'), backgroundColor: Colors.red));
    }
    setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        MediaQuery(
          data: MediaQuery.of(context).copyWith(textScaleFactor: .90),
          child: Scaffold(
            appBar: AppBar(
              title: Text(
                "رفع إعلانك",
                style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold, fontFamily: 'JannaR', color: Colors.white),
              ),
              backgroundColor: Colors.deepPurple,
              actions: [IconButton(icon: Icon(Icons.cancel), tooltip: 'إلغاء', onPressed: () => Navigator.pop(context))],
            ),
            body: Padding(
              padding: const EdgeInsets.all(16.0),
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    Card(
                      elevation: 3,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      color: Theme.of(context).colorScheme.surface,
                      margin: EdgeInsets.only(bottom: 18),
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Row(
                          children: [
                            Icon(Icons.campaign, color: Theme.of(context).colorScheme.primary, size: 32),
                            SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    widget.package['name'],
                                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Theme.of(context).colorScheme.onSurface),
                                  ),
                                  Text("${widget.package['price']} جنيه • ${widget.package['duration_days']} يوم", style: TextStyle(color: Theme.of(context).colorScheme.primary)),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    GestureDetector(
                      onTap: _pickFile,
                      child: Container(
                        height: 170,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          // color: Colors.grey[200],
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.deepPurple),
                        ),
                        child: _selectedFile == null
                            ? Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.add_a_photo, size: 50, color: Colors.deepPurple),
                                  SizedBox(height: 8),
                                  Text('اضغط لاختيار صورة', style: TextStyle(color: Colors.deepPurple)),
                                ],
                              )
                            : Stack(
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(12),
                                    child: Image.file(_selectedFile!, fit: BoxFit.cover, width: double.infinity, height: 170),
                                  ),
                                  if (!_loading)
                                    Positioned(
                                      top: 8,
                                      right: 8,
                                      child: Tooltip(
                                        message: 'إزالة الصورة',
                                        child: CircleAvatar(
                                          backgroundColor: Colors.white,
                                          child: Center(
                                            child: IconButton(
                                              icon: Icon(Icons.close, color: Colors.deepPurple),
                                              onPressed: _removeFile,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                      ),
                    ),
                    SizedBox(height: 20),
                    TextField(
                      controller: _titleController,
                      decoration: InputDecoration(
                        labelText: "عنوان الإعلان (اجباري)",
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.title, color: Colors.deepPurple),
                        helperText: 'اكتب عنواناً واضحاً وجذاباً',
                      ),
                    ),
                    TextField(
                      controller: _descController,
                      maxLines: 3,
                      decoration: InputDecoration(
                        labelText: "وصف الإعلان (اختياري)",
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.description, color: Colors.deepPurple),
                        helperText: 'اكتب وصفاً مختصراً وواضحاً للإعلان',
                      ),
                    ),
                    TextField(
                      controller: _linkController,
                      decoration: InputDecoration(
                        labelText: "رابط (اختياري)",
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.link, color: Colors.deepPurple),
                        helperText: 'يمكنك إضافة رابط خارجي للإعلان',
                      ),
                    ),
                    SizedBox(height: 24),
                    _loading
                        ? SizedBox()
                        : Tooltip(
                            message: 'إرسال الإعلان للإدارة',
                            child: ElevatedButton.icon(
                              onPressed: _uploadAd,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.deepPurple,
                                padding: EdgeInsets.symmetric(vertical: 14, horizontal: 40),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                              ),
                              icon: Icon(Icons.send),
                              label: Text("إرسال للإدارة", style: TextStyle(fontSize: 16)),
                            ),
                          ),
                  ],
                ),
              ),
            ),
          ),
        ),
        if (_loading)
          Container(
            color: Colors.black.withOpacity(0.1),
            child: Center(child: CircularProgressIndicator()),
          ),
      ],
    );
  }
}
