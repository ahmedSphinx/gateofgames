import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:gateofgames/global/app_colors.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';

class PlanEditPage extends StatefulWidget {
  final String? planId;
  final Map<String, dynamic>? plan;
  final String serviceId;
  final List<String> categories;

  const PlanEditPage({super.key, this.planId, this.plan, required this.serviceId, required this.categories});

  @override
  State<PlanEditPage> createState() => _PlanEditPageState();
}

class _PlanEditPageState extends State<PlanEditPage> {
  late String selectedCategory;
  late TextEditingController nameController;
  late TextEditingController descController;
  late TextEditingController priceController;
  late TextEditingController currencyController;
  late TextEditingController offerPriceController;
  XFile? pickedImage;
  late TextEditingController imageUrlController;
  bool isActive = true;
  DateTime? offerExpiry;
  bool uploadingImage = false;

  @override
  void initState() {
    super.initState();
    selectedCategory = widget.plan?['category'] ?? (widget.categories.isNotEmpty ? widget.categories[0] : '');
    nameController = TextEditingController(text: widget.plan?['name'] ?? '');
    descController = TextEditingController(text: widget.plan?['description'] ?? '');
    priceController = TextEditingController(text: widget.plan?['price']?.toString() ?? '');
    currencyController = TextEditingController(text: widget.plan?['currency'] ?? '');
    offerPriceController = TextEditingController(text: widget.plan?['offerPrice']?.toString() ?? '');
    imageUrlController = TextEditingController(text: widget.plan?['imageUrl'] ?? '');
    isActive = widget.plan?['isActive'] ?? true;
    offerExpiry = widget.plan?['offerExpiry'] != null ? (widget.plan!['offerExpiry'] as Timestamp).toDate() : null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.planId == null ? 'إضافة خطة' : 'تعديل خطة', style: const TextStyle(fontFamily: 'JannaR')),
        backgroundColor: AppColors.primary,
        elevation: 2,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Stack(
                alignment: Alignment.bottomRight,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: pickedImage != null
                        ? Image.file(File(pickedImage!.path))
                        : imageUrlController.text.isNotEmpty
                        ? Image.network(imageUrlController.text)
                        : Container(
                            width: 140,
                            height: 140,
                            color: Theme.of(context).colorScheme.surface,
                            child: Icon(Icons.image, size: 48, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5)),
                          ),
                  ),
                  Positioned(
                    bottom: 8,
                    right: 8,
                    child: uploadingImage
                        ? const SizedBox(width: 32, height: 32, child: CircularProgressIndicator())
                        : ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: AppColors.primary,
                              elevation: 2,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            ),
                            onPressed: () async {
                              final ImagePicker picker = ImagePicker();
                              final XFile? image = await picker.pickImage(source: ImageSource.gallery);
                              if (image != null) {
                                setState(() {
                                  uploadingImage = true;
                                });
                                // Upload image to Firebase Storage
                                setState(() {
                                  pickedImage = image;
                                });
                                final storageRef = FirebaseStorage.instance.ref().child('plan_images/${DateTime.now().millisecondsSinceEpoch}_${image.name}');
                                await storageRef.putFile(File(image.path));
                                final downloadUrl = await storageRef.getDownloadURL();
                                setState(() {
                                  imageUrlController.text = downloadUrl;
                                  uploadingImage = false;
                                });
                              }
                            },
                            icon: const Icon(Icons.image),
                            label: const Text(
                              'تغيير الصورة',
                              style: TextStyle(fontFamily: 'JannaR', fontWeight: FontWeight.bold),
                            ),
                          ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 18),
            TextField(
              controller: imageUrlController,
              decoration: InputDecoration(
                labelText: 'رابط الصورة (اختياري)',
                labelStyle: const TextStyle(fontFamily: 'JannaR'),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                filled: true,
                
                fillColor: Theme.of(context).colorScheme.surface,
              ),maxLines: 3,
            ),
            const SizedBox(height: 18),
            DropdownButtonFormField<String>(
              value: selectedCategory.isNotEmpty ? selectedCategory : null,
              items: widget.categories
                  .map(
                    (cat) => DropdownMenuItem<String>(
                      value: cat,
                      child: Text(cat, style: const TextStyle(fontFamily: 'JannaR')),
                    ),
                  )
                  .toList(),
              onChanged: (val) {
                if (val != null) setState(() => selectedCategory = val);
              },
              decoration: InputDecoration(
                labelText: 'التصنيف',
                labelStyle: const TextStyle(fontFamily: 'JannaR'),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                filled: true,
                fillColor: Theme.of(context).colorScheme.surface,
              ),
            ),
            const SizedBox(height: 18),
            TextField(
              controller: nameController,
              decoration: InputDecoration(
                labelText: 'اسم الخطة',
                labelStyle: const TextStyle(fontFamily: 'JannaR'),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                filled: true,
                fillColor: Theme.of(context).colorScheme.surface,
              ),
              style: const TextStyle(fontFamily: 'JannaR', fontWeight: FontWeight.bold, fontSize: 18),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: descController,
              decoration: InputDecoration(
                labelText: 'الوصف',
                labelStyle: const TextStyle(fontFamily: 'JannaR'),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                filled: true,
                fillColor: Theme.of(context).colorScheme.surface,
              ),
              maxLines: 4,
              style: const TextStyle(fontFamily: 'JannaR', fontSize: 15),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: priceController,
              decoration: InputDecoration(
                labelText: 'السعر',
                labelStyle: const TextStyle(fontFamily: 'JannaR'),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                filled: true,
                fillColor: Theme.of(context).colorScheme.surface,
              ),
              keyboardType: TextInputType.number,
              style: const TextStyle(fontFamily: 'JannaR', fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: currencyController,
              decoration: InputDecoration(
                labelText: 'العملة',
                labelStyle: const TextStyle(fontFamily: 'JannaR'),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                filled: true,
                fillColor: Theme.of(context).colorScheme.surface,
              ),
              style: const TextStyle(fontFamily: 'JannaR', fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: offerPriceController,
              decoration: InputDecoration(
                labelText: 'سعر العرض',
                labelStyle: const TextStyle(fontFamily: 'JannaR'),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                filled: true,
                fillColor: Theme.of(context).colorScheme.surface,
              ),
              keyboardType: TextInputType.number,
              style: const TextStyle(fontFamily: 'JannaR', fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Text(
                    offerExpiry != null ? 'تاريخ انتهاء العرض: ${offerExpiry!.year}/${offerExpiry!.month}/${offerExpiry!.day}' : 'غير محدود',
                    style: const TextStyle(fontFamily: 'JannaR', color: Colors.green),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.date_range),
                  onPressed: () async {
                    final picked = await showDatePicker(context: context, initialDate: offerExpiry ?? DateTime.now(), firstDate: DateTime.now(), lastDate: DateTime(2100));
                    if (picked != null) setState(() => offerExpiry = picked);
                  },
                ),
                IconButton(
                  icon: const Icon(Icons.all_inclusive, color: Colors.blue),
                  tooltip: 'عرض غير محدود',
                  onPressed: () {
                    setState(() => offerExpiry = null);
                  },
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                const Text(
                  'نشط',
                  style: TextStyle(fontFamily: 'JannaR', fontSize: 16, color: Colors.black),
                ),
                const SizedBox(width: 8),
                Switch(value: isActive, activeColor: AppColors.primary, onChanged: (val) => setState(() => isActive = val)),
              ],
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.save),
                label: const Text(
                  'حفظ',
                  style: TextStyle(fontFamily: 'JannaR', fontWeight: FontWeight.bold, fontSize: 18),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: () async {
                  final name = nameController.text.trim();
                  final description = descController.text.trim();
                  final price = double.tryParse(priceController.text.trim()) ?? 0;
                  final currency = currencyController.text.trim();
                  final offerPrice = double.tryParse(offerPriceController.text.trim()) ?? 0;
                  String imageUrl = imageUrlController.text.trim();
                  if (pickedImage != null) {
                    imageUrl = imageUrlController.text;
                  }
                  final data = {
                    'name': name,
                    'description': description,
                    'price': price,
                    'currency': currency,
                    'offerPrice': offerPrice,
                    'offerExpiry': offerPrice != 0 ? Timestamp.fromDate(offerExpiry ?? DateTime.now()) : null,
                    'offerOn': offerPrice != 0 ? true : false,
                    'category': selectedCategory,
                    'isActive': isActive,
                    'serviceId': widget.serviceId,
                    'isService': true,
                    'imageUrl': imageUrl,
                  };
                  if (offerExpiry != null) {
                    data['offerExpiry'] = Timestamp.fromDate(offerExpiry!);
                  }
                  if (widget.planId == null) {
                    await FirebaseFirestore.instance.collection('products').add(data);
                  } else {
                    await FirebaseFirestore.instance.collection('products').doc(widget.planId).update(data);
                  }
                  Navigator.pop(context, data);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
