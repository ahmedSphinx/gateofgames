// ServiceEditPage: Add/Edit service with multiple categories
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:gateofgames/global/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:cached_network_image/cached_network_image.dart';

class ServiceEditPage extends StatefulWidget {
  final String? serviceId;
  final Map<String, dynamic>? service;
  const ServiceEditPage({super.key, this.serviceId, this.service});

  @override
  State<ServiceEditPage> createState() => _ServiceEditPageState();
}

class _ServiceEditPageState extends State<ServiceEditPage> {
  late TextEditingController nameController;
  late TextEditingController descController;
  late TextEditingController categoryController;
  late ValueNotifier<String?> imageUrl;
  late ValueNotifier<File?> imageFile;
  late List<String> categories;
  late List<String> colors = ['red', 'yellow', 'green', 'blue', 'purple', 'orange', 'cyan', 'indigo', 'pink', 'grey', 'brown', 'black'];
  late String color;

  @override
  void initState() {
    super.initState();
    nameController = TextEditingController(text: widget.service?['name'] ?? '');
    descController = TextEditingController(text: widget.service?['description'] ?? '');
    imageUrl = ValueNotifier<String?>(widget.service?['imageUrl']);
    imageFile = ValueNotifier<File?>(null);
    categories = List<String>.from(widget.service?['category'] ?? []);
    categoryController = TextEditingController();
    color = widget.service?['color'] ?? 'red';
  }

  @override
  void dispose() {
    nameController.dispose();
    descController.dispose();
    categoryController.dispose();
    super.dispose();
  }

  void addCategory() {
    final text = categoryController.text.trim();
    if (text.isNotEmpty && !categories.contains(text)) {
      setState(() {
        categories.add(text);
        categoryController.clear();
      });
    }
  }

  void removeCategory(String cat) {
    setState(() {
      categories.remove(cat);
    });
  }

  Future<void> saveService() async {
    String? uploadedImageUrl = imageUrl.value;
    if (imageFile.value != null) {
      final ref = FirebaseStorage.instance.ref().child('services/${DateTime.now().millisecondsSinceEpoch}.jpg');
      await ref.putFile(imageFile.value!);
      uploadedImageUrl = await ref.getDownloadURL();
    }
    final data = {'name': nameController.text, 'description': descController.text, 'imageUrl': uploadedImageUrl, 'categories': categories, 'color': color};
    if (widget.serviceId == null) {
      await FirebaseFirestore.instance.collection('services').add(data);
    } else {
      await FirebaseFirestore.instance.collection('services').doc(widget.serviceId).update(data);
    }
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return MediaQuery(
      data: MediaQuery.of(context).copyWith(textScaleFactor: .9),
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: AppColors.primary,
          title: Text(widget.serviceId == null ? 'إضافة خدمة' : 'تعديل خدمة', style: const TextStyle(fontFamily: 'JannaR')),
          actions: [IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(context))],
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ValueListenableBuilder<File?>(
                valueListenable: imageFile,
                builder: (context, file, _) => Column(
                  children: [
                    if (file != null)
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.file(file, width: 90, height: 90, fit: BoxFit.cover),
                      )
                    else if (imageUrl.value != null)
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: CachedNetworkImage(
                          imageUrl: imageUrl.value!,
                          width: 90,
                          height: 90,
                          fit: BoxFit.cover,
                          placeholder: (context, url) => Container(
                            width: 90,
                            height: 90,
                            color: Colors.grey[200],
                            child: const Center(child: CircularProgressIndicator()),
                          ),
                          errorWidget: (context, url, error) => Container(
                            width: 90,
                            height: 90,
                            color: Colors.grey[200],
                            child: Icon(Icons.error, color: Colors.red, size: 40),
                          ),
                        ),
                      )
                    else
                      Container(
                        width: 90,
                        height: 90,
                        decoration: BoxDecoration(color: Colors.grey[200], borderRadius: BorderRadius.circular(12)),
                        child: Icon(Icons.image, color: Colors.grey[400], size: 40),
                      ),
                    TextButton.icon(
                      icon: Icon(Icons.photo, color: AppColors.primary),
                      label: Text(
                        'اختيار صورة',
                        style: TextStyle(fontFamily: 'JannaR', color: AppColors.primary),
                      ),
                      onPressed: () async {
                        final picker = ImagePicker();
                        final picked = await picker.pickImage(source: ImageSource.gallery);
                        if (picked != null) {
                          imageFile.value = File(picked.path);
                        }
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: 'اسم الخدمة',
                  labelStyle: TextStyle(fontFamily: 'JannaR'),
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: descController,
                decoration: const InputDecoration(
                  labelText: 'الوصف',
                  labelStyle: TextStyle(fontFamily: 'JannaR'),
                  border: OutlineInputBorder(),
                ),
                maxLines: 2,
              ),
              const SizedBox(height: 12),
              Text(
                'التصنيفات:',
                style: TextStyle(fontFamily: 'JannaR', fontWeight: FontWeight.bold),
              ),
              Wrap(
                spacing: 8,
                children: categories
                    .map(
                      (cat) => Chip(
                        label: Text(cat, style: TextStyle(fontFamily: 'JannaR')),
                        onDeleted: () => removeCategory(cat),
                      ),
                    )
                    .toList(),
              ),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: categoryController,
                      decoration: const InputDecoration(
                        labelText: 'إضافة تصنيف',
                        labelStyle: TextStyle(fontFamily: 'JannaR'),
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                  IconButton(
                    icon: Icon(Icons.add, color: AppColors.primary),
                    onPressed: addCategory,
                  ),
                ],
              ),
              const SizedBox(height: 18),
              DropdownButton(
                items: colors.map((color) {
                  return DropdownMenuItem(
                    value: color,
                    child: Text(color, style: TextStyle(fontFamily: 'JannaR')),
                  );
                }).toList(),
                value: color,
                onChanged: (value) => setState(() => color = value!),
              ),
              const SizedBox(height: 18),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    child: const Text('إلغاء', style: TextStyle(fontFamily: 'JannaR')),
                    onPressed: () => Navigator.pop(context),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
                    onPressed: saveService,
                    child: Text(
                      widget.serviceId == null ? 'إضافة' : 'تحديث',
                      style: const TextStyle(fontFamily: 'JannaR', color: Colors.white),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
