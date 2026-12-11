import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:gateofgames/global/app_data.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'dart:io';

class SpecialRequestScreen extends StatefulWidget {
  final String gameId;
  // You can add more parameters if needed, like userId or gameName
  // Example: final String userId;
  // Example:
  final String gameName;
  final String orderId;
  // You can also add a constructor to initialize these parameters
  // Example: SpecialRequestScreen({required this.gameId, required this.userId, required this.gameName});
  // If you need to pass more parameters, you can add them here
  const SpecialRequestScreen({required this.gameId, required this.gameName, required this.orderId, super.key});

  @override
  State<SpecialRequestScreen> createState() => _SpecialRequestScreenState();
}

class _SpecialRequestScreenState extends State<SpecialRequestScreen> {
  final TextEditingController _offerNameController = TextEditingController();
  final TextEditingController _detailsController = TextEditingController();
  File? _imageFile;
  final ImagePicker _picker = ImagePicker();

  Future<void> _pickImage() async {
    final pickedFile = await _picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _imageFile = File(pickedFile.path);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    Future<bool> showExitWarning() async {
      bool shouldExit = false;

      await showDialog(
        context: context,
        builder: (context) => MediaQuery(
          data: MediaQuery.of(context).copyWith(textScaleFactor: .9),
          child: AlertDialog(
            title: Row(
              children: [
                Icon(Icons.warning, color: Colors.orange),
                const SizedBox(width: 8),
                Text(
                  'تحذير',
                  style: TextStyle(fontFamily: 'JannaR', color: Colors.orange, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            content: Text('إذا خرجت الآن سيتم حذف طلبك تلقائياً ولن يتم حفظ بيانات الدفع. هل أنت متأكد من الخروج؟', style: TextStyle(fontFamily: 'JannaR', fontSize: 16)),
            actions: [
              TextButton(
                child: Text('إلغاء', style: TextStyle(fontFamily: 'JannaR')),
                onPressed: () => Navigator.pop(context, false),
              ),
              TextButton(
                child: Text(
                  'خروج',
                  style: TextStyle(fontFamily: 'JannaR', color: Colors.red),
                ),
                onPressed: () async {
                  await FirebaseFirestore.instance.collection('special_requests').doc(widget.orderId).delete();
                  Navigator.of(context).pop(true); // Close dialog and allow pop
                },
              ),
            ],
          ),
        ),
      ).then((value) {
        if (value == true) shouldExit = true;
      });
      return shouldExit;
    }

    return WillPopScope(
      onWillPop: showExitWarning,

      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.deepPurple,
          elevation: 4,
          shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(bottom: Radius.circular(18))),
          title: Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Icon(Icons.star, color: Colors.amber, size: 28),
              SizedBox(width: 8),
              Text(
                'عرضك خاص',
                style: TextStyle(fontFamily: 'JannaR', fontWeight: FontWeight.bold, fontSize: 20, color: Colors.white),
              ),
              SizedBox(width: 8),
              SizedBox(width: 8),
            ],
          ),
          centerTitle: true,
        ),
        body: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(colors: [Colors.deepPurple.shade50, Colors.white], begin: Alignment.topLeft, end: Alignment.bottomRight),
          ),
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18.0, vertical: 24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Text(
                      'أرسل طلبك الخاص لهذه اللعبة',
                      style: TextStyle(fontFamily: 'JannaR', fontWeight: FontWeight.bold, fontSize: 18, color: Colors.deepPurple),
                    ),
                  ),
                  SizedBox(height: 18),
                  Text(
                    'رفع صورة أو سكرين شوت',
                    style: TextStyle(fontFamily: 'JannaR', fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    height: 100,
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.deepPurple,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          padding: EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                        ),
                        onPressed: _pickImage,
                        icon: Icon(Icons.image, color: Colors.white),
                        label: Text(
                          'اختيار صورة',
                          style: TextStyle(fontFamily: 'JannaR', color: Colors.white, fontSize: 25),
                        ),
                      ),
                    ),
                  ),
                  if (_imageFile != null)
                    Stack(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: Image.file(_imageFile!, width: 90, height: 90, fit: BoxFit.cover),
                        ),
                        Positioned(
                          top: 2,
                          right: 2,
                          child: InkWell(
                            onTap: () => setState(() => _imageFile = null),
                            child: Container(
                              decoration: BoxDecoration(color: Colors.black.withOpacity(0.6), shape: BoxShape.circle),
                              child: Icon(Icons.close, color: Colors.white, size: 20),
                            ),
                          ),
                        ),
                      ],
                    ),

                  SizedBox(height: 18),
                  /*   Text(
                    ,
                    style: TextStyle(fontFamily: 'JannaR', fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  SizedBox(height: 8),
                  TextField(
                    controller: _offerNameController,
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: Colors.white,
                      prefixIcon: Icon(Icons.title, color: Colors.deepPurple),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      hintText: 'اكتب اسم العرض',
                    ),
                  ),
                  SizedBox(height: 18), */
                  Text(
                    'اسم العرض  أو التفاصيل',
                    style: TextStyle(fontFamily: 'JannaR', fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  SizedBox(height: 8),
                  TextField(
                    controller: _offerNameController,
                    maxLines: 2,
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: Colors.white,
                      prefixIcon: Icon(Icons.description, color: Colors.deepPurple),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      hintText: 'اكتب التفاصيل أو الوصف هنا',
                    ),
                  ),
                  SizedBox(height: 18),
                  Center(
                    child: Text(
                      '**سيتم مراجعة طلبك من قبل فريقنا في خضون 15 دقيقه وسنرسل لك اشعار تنبيهي للدفع**',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontFamily: 'JannaR', fontWeight: FontWeight.bold, fontSize: 18, color: Colors.amber),
                    ),
                  ),

                  SizedBox(height: 32),
                  Center(
                    child: SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.amber,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          padding: EdgeInsets.symmetric(vertical: 16),
                        ),
                        onPressed: () async {
                          String? imageUrl;
                          if (_imageFile != null) {
                            final ref = FirebaseStorage.instance.ref('special_requests/${widget.gameId}/${DateTime.now().millisecondsSinceEpoch}.jpg');
                            final uploadTask = await ref.putFile(_imageFile!);
                            imageUrl = await uploadTask.ref.getDownloadURL();
                          }

                          // Replace 'UserData.userId' with your actual user ID logic, e.g. FirebaseAuth.instance.currentUser?.uid
                          final userPhone = UserData.data!['phone']; // TODO: Replace with actual user ID

                          FirebaseFirestore.instance
                              .collection('special_requests')
                              .doc(widget.orderId)
                              .update({
                                'gameId': widget.gameId,
                                'gameName': widget.gameName,
                                'offerName': _offerNameController.text.trim(),
                                'details': _detailsController.text.trim(),
                                'imageUrl': imageUrl,
                                'userPhone': userPhone, // Use userPhone instead of userId

                                'status': 'pending', // Assuming you want to set a default status

                                'createdAt': FieldValue.serverTimestamp(),
                              })
                              .then((value) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text('تم إرسال الطلب بنجاح', style: TextStyle(fontFamily: 'JannaR')),
                                        SizedBox(height: 4),
                                        Text(
                                          'سيتم مراجعة طلبك في الحالي',
                                          style: TextStyle(fontFamily: 'JannaR', color: Colors.white70, fontSize: 13),
                                        ),
                                      ],
                                    ),
                                    backgroundColor: Colors.green,
                                  ),
                                );
                                Navigator.pop(context);
                              })
                              .catchError((error) {
                                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('فشل في إرسال الطلب: $error'), backgroundColor: Colors.red));
                              });
                        },

                        icon: Icon(Icons.send, color: Colors.deepPurple),
                        label: Text(
                          'إرسال الطلب',
                          style: TextStyle(fontFamily: 'JannaR', fontWeight: FontWeight.bold, fontSize: 18, color: Colors.deepPurple),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
