import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:gateofgames/global/app_colors.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'dart:typed_data';

class EditGameScreen extends StatefulWidget {
  final DocumentSnapshot? game;
  const EditGameScreen({super.key, this.game});

  @override
  State<EditGameScreen> createState() => _EditGameScreenState();
}

class _EditGameScreenState extends State<EditGameScreen> {
  late TextEditingController nameController;
  late TextEditingController categoryController;
  String? imageUrl;
  XFile? pickedImage;
  bool isUploading = false;
  List<String> categories = [];
  List<String> inputs = ['ID'];

  @override
  void initState() {
    super.initState();
    nameController = TextEditingController(text: widget.game?['name'] ?? '');
    imageUrl = widget.game?['imageUrl'];
    categories = List<String>.from(widget.game?['categories'] ?? []);
    categoryController = TextEditingController();
  }

  Future<void> pickImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      setState(() {
        pickedImage = image;
      });
    }
  }

  Future<String?> uploadImage(XFile image) async {
    try {
      setState(() {
        isUploading = true;
      });
      final ref = FirebaseStorage.instance.ref().child('games/${DateTime.now().millisecondsSinceEpoch}_${image.name}');
      await ref.putData(await image.readAsBytes());
      final url = await ref.getDownloadURL();
      setState(() {
        isUploading = false;
      });
      return url;
    } catch (e) {
      setState(() {
        isUploading = false;
      });
      return null;
    }
  }

  void addCategory() {
    final cat = categoryController.text.trim();
    if (cat.isNotEmpty && !categories.contains(cat)) {
      setState(() {
        categories.add(cat);
        categoryController.clear();
      });
    }
  }

  void removeCategory(String cat) {
    setState(() {
      categories.remove(cat);
    });
  }

  @override
  Widget build(BuildContext context) {
    return MediaQuery(
      data: MediaQuery.of(context).copyWith(textScaleFactor: .9),
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: AppColors.primary,
          title: Text(
            widget.game == null ? 'إضافة لعبة' : 'تعديل لعبة',
            style: const TextStyle(fontFamily: 'JannaR', color: Colors.white),
          ),
          centerTitle: true,
          elevation: 6,
          shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(bottom: Radius.circular(18))),
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Column(
                  //alignment: Alignment.bottomRight,
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 12, offset: Offset(0, 6))],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: pickedImage != null
                            ? FutureBuilder<Uint8List>(
                                future: pickedImage!.readAsBytes(),
                                builder: (context, snapshot) {
                                  if (snapshot.connectionState == ConnectionState.done && snapshot.hasData) {
                                    return Image.memory(snapshot.data!, height: 300, fit: BoxFit.fitWidth);
                                  } else {
                                    return const SizedBox(width: 120, height: 300, child: Center(child: CircularProgressIndicator()));
                                  }
                                },
                              )
                            : imageUrl != null && imageUrl!.isNotEmpty
                            ? CachedNetworkImage(
                                imageUrl: imageUrl!,
                                // width: 120,
                                height: 300,
                                fit: BoxFit.fitWidth,
                                placeholder: (context, url) => const SizedBox(width: 120, height: 120, child: Center(child: CircularProgressIndicator())),
                                errorWidget: (context, url, error) => Container(
                                  width: 120,
                                  height: 300,
                                  color: Colors.grey[200],
                                  child: const Icon(Icons.broken_image, color: Colors.grey, size: 40),
                                ),
                              )
                            : Container(
                                width: 120,
                                height: 300,
                                color: Colors.grey[200],
                                child: const Icon(Icons.videogame_asset, size: 40, color: Colors.grey),
                              ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: AppColors.primary,
                        elevation: 2,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      ),
                      onPressed: isUploading ? null : pickImage,
                      icon: const Icon(Icons.image),
                      label: const Text(
                        'تغيير الصورة',
                        style: TextStyle(fontFamily: 'JannaR', fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              const SizedBox(height: 18),
              TextField(
                controller: nameController,
                decoration: InputDecoration(
                  labelText: 'اسم اللعبة',
                  labelStyle: const TextStyle(fontFamily: 'JannaR'),
                  filled: true,
                  fillColor: Colors.grey[100],
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
                style: const TextStyle(fontFamily: 'JannaR', fontWeight: FontWeight.bold, fontSize: 18),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: categoryController,
                      decoration: InputDecoration(
                        hintText: 'أضف تصنيف جديد',
                        hintStyle: const TextStyle(fontFamily: 'JannaR'),
                        filled: true,
                        fillColor: Colors.grey[100],
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.add_circle, color: Colors.blue),
                    onPressed: addCategory,
                  ),
                ],
              ),
              Text(
                'التصنيفات',
                style: const TextStyle(fontFamily: 'JannaR', fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.primary),
              ),
              SizedBox(
                height: categories.isNotEmpty ? 180 : 0,
                child: categories.isNotEmpty
                    ? ReorderableListView(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        buildDefaultDragHandles: true,
                        onReorder: (oldIndex, newIndex) {
                          setState(() {
                            if (newIndex > oldIndex) newIndex--;
                            final item = categories.removeAt(oldIndex);
                            categories.insert(newIndex, item);
                          });
                        },
                        children: [
                          for (final cat in categories)
                            ListTile(
                              key: ValueKey(cat),
                              title: Text(
                                cat,
                                style: TextStyle(fontFamily: 'JannaR', fontSize: 18, color: Theme.of(context).colorScheme.primary),
                              ),
                              trailing: IconButton(
                                icon: const Icon(Icons.delete, color: Colors.red),
                                onPressed: () => removeCategory(cat),
                                tooltip: 'حذف التصنيف',
                              ),
                              leading: const Icon(Icons.drag_handle, color: Colors.grey, size: 24),
                            ),
                        ],
                      )
                    : Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8.0),
                        child: Text(
                          'لا توجد تصنيفات',
                          style: TextStyle(fontFamily: 'JannaR', fontSize: 14, color: Colors.grey[600]),
                        ),
                      ),
              ),
              if (isUploading) const Padding(padding: EdgeInsets.all(8.0), child: CircularProgressIndicator()),
              const SizedBox(height: 24),
              ExpansionTile(
                title: Text('عرض طرق الملئ'),
                subtitle: Text('عدد المدخلات: ${inputs.length}'),
                children: [
                  const SizedBox(height: 8),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('ID', style: const TextStyle(fontFamily: 'JannaR', fontSize: 16)),
                        Switch(
                          value: inputs.contains('ID'),
                          onChanged: (val) {
                            setState(() {
                              if (val) {
                                if (!inputs.contains('ID')) inputs.add('ID');
                              } else {
                                if (inputs.length != 1) {
                                  inputs.remove('ID');
                                } else {
                                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('لا يمكن إزالة ID إذا كان هو المدخل الوحيد'), duration: Duration(seconds: 2), backgroundColor: Colors.red));
                                }
                              }
                            });
                          },
                          activeColor: AppColors.primary,
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('EMAIL', style: const TextStyle(fontFamily: 'JannaR', fontSize: 16)),
                        Switch(
                          value: inputs.contains('EMAIL'),
                          onChanged: (val) {
                            setState(() {
                              if (val) {
                                if (!inputs.contains('EMAIL')) inputs.add('EMAIL');
                              } else {
                                if (inputs.length != 1) {
                                  inputs.remove('ID');
                                } else {
                                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('لا يمكن إزالة EMAIL إذا كان هو المدخل الوحيد'), backgroundColor: Colors.red, duration: Duration(seconds: 2)));
                                }
                              }
                            });
                          },
                          activeColor: AppColors.primary,
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    ),
                    onPressed: isUploading
                        ? null
                        : () async {
                            final name = nameController.text.trim();
                            if (name.isEmpty) return;
                            String? finalImageUrl = imageUrl;
                            if (pickedImage != null) {
                              final uploadedUrl = await uploadImage(pickedImage!);
                              if (uploadedUrl != null) {
                                finalImageUrl = uploadedUrl;
                              }
                            }
                            if (widget.game == null) {
                              await FirebaseFirestore.instance.collection('games').add({
                                'name': name,
                                'imageUrl': finalImageUrl ?? '',
                                'categories': categories,
                                'inputs': inputs,
                                'productsCount': 0,
                                'order': Timestamp.now().nanoseconds,
                                'createdAt': FieldValue.serverTimestamp(),
                              });
                            } else {
                              await FirebaseFirestore.instance.collection('games').doc(widget.game!.id).update({'name': name, 'imageUrl': finalImageUrl ?? '', 'categories': categories, 'inputs': inputs});
                            }
                            Navigator.pop(context);
                          },
                    child: Text(
                      widget.game == null ? 'إضافة' : 'تعديل',
                      style: const TextStyle(fontFamily: 'JannaR', color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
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
