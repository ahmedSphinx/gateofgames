import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:gateofgames/global/app_colors.dart';
import 'package:gateofgames/global/constarcts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'dart:io';

class ProductEditPage extends StatefulWidget {
  final DocumentSnapshot? product;
  final Map? productsGame;
  const ProductEditPage({super.key, this.product, this.productsGame});

  @override
  State<ProductEditPage> createState() => _ProductEditPageState();
}

class _ProductEditPageState extends State<ProductEditPage> {
  late TextEditingController nameController;
  late TextEditingController priceController;
  late TextEditingController currencyController;
  late TextEditingController imageUrlController;
  late TextEditingController offerPriceController;
  late TextEditingController feesPriceController;
  late TextEditingController descriptionController;
  bool isActive = true;
  bool offerOn = false;
  bool feesOn = false;
  DateTime? offerExpiry;
  XFile? pickedImage;
  bool uploading = false;
  late String? selectedGameId;
  List? gamesList = [];
  List<String>? gameCategoriesList;
  late String? selectedCategory;

  Map? selectedFee = {'isId': true};

  List<String> inputs = [];

  bool isShowinputs = false; // Default inputs, can be modified based on product

  @override
  void initState() {
    super.initState();
    final p = widget.product;
    nameController = TextEditingController(text: p?['name'] ?? '');
    priceController = TextEditingController(text: p?['price']?.toString() ?? '');
    currencyController = TextEditingController(text: p?['currency'] ?? '');
    imageUrlController = TextEditingController(text: p?['imageUrl'] ?? '');
    offerPriceController = TextEditingController(text: p?['offerPrice']?.toString() ?? '');
    feesOn = p == null ? false : (p['feesOn'] ?? false);
    Constarcts.myLoggingF('fee $feesOn');
    if (feesOn) {
      selectedFee = {'isId': true, 'price': p?['fees']?['price']};
      feesPriceController = TextEditingController(text: p?['fees']?['price']?.toString() ?? '');
    } else {
      feesPriceController = TextEditingController(text: '');
    }
    descriptionController = TextEditingController(text: p?['description'] ?? '');
    isActive = p == null ? true : (p['isActive'] ?? true);
    offerOn = p == null ? false : (p['offerOn'] ?? false);
    offerExpiry = p?['offerExpiry'] != null ? (p!['offerExpiry'] as Timestamp).toDate() : null;
    selectedGameId = p?['gameId'];
    selectedCategory = p?['category'];
    // No need to call fetchGame, use widget.productsGame directly
    if (widget.productsGame != null) {
      gamedata = widget.productsGame!;
      gameCategoriesList = gamedata['categories'] != null ? List<String>.from(gamedata['categories']) : <String>[];
      if (gamedata['inputs'] != null) {
        inputs = List<String>.from(gamedata['inputs']);
      } else {
        inputs = ['EMAIL', 'ID'];
      }
    }
  }

  var gamedata = {};

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Ensure inputs is set after gamedata is loaded
    if (inputs.isEmpty && gamedata.isNotEmpty) {
      setState(() {
        inputs = widget.product?['inputs'] != null ? List<String>.from(widget.product!['inputs']) : (gamedata['inputs'] != null ? List<String>.from(gamedata['inputs']) : ['EMAIL', 'ID']);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return MediaQuery(
      data: MediaQuery.of(context).copyWith(textScaleFactor: .9),
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: colorScheme.primary,
          title: Text(
            
            // ignore: prefer_interpolation_to_compose_strings
            (widget.product == null ? ('إضافة منتج ') : 'تعديل منتج ') + gamedata['name'].toString(),
            style: const TextStyle(fontFamily: 'JannaR', color: Colors.white),
          ),
        ),
        backgroundColor: colorScheme.background,
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Stack(
                  alignment: Alignment.bottomRight,
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 12, offset: Offset(0, 6))],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: pickedImage != null
                            ? Image.file(File(pickedImage!.path), height: 180, width: 180, fit: BoxFit.cover)
                            : imageUrlController.text.isNotEmpty
                            ? CachedNetworkImage(
                                imageUrl: imageUrlController.text,
                                height: 180,
                                width: 180,
                                fit: BoxFit.cover,
                                placeholder: (context, url) => Container(
                                  width: 180,
                                  height: 180,
                                  color: isDark ? colorScheme.surfaceVariant : Colors.grey[200],
                                  child: const Center(child: CircularProgressIndicator()),
                                ),
                                errorWidget: (context, url, error) => Container(
                                  width: 180,
                                  height: 180,
                                  color: isDark ? colorScheme.surfaceVariant : Colors.grey[200],
                                  child: Icon(Icons.broken_image, color: colorScheme.onSurface.withOpacity(0.5), size: 40),
                                ),
                              )
                            : Container(
                                width: 180,
                                height: 180,
                                color: isDark ? colorScheme.surfaceVariant : Colors.grey[200],
                                child: Icon(Icons.image, size: 40, color: colorScheme.onSurface.withOpacity(0.5)),
                              ),
                      ),
                    ),
                    Positioned(
                      bottom: 8,
                      right: 8,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: colorScheme.surface,
                          foregroundColor: colorScheme.primary,
                          elevation: 2,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        ),
                        onPressed: () async {
                          final ImagePicker picker = ImagePicker();
                          final XFile? image = await picker.pickImage(source: ImageSource.gallery);
                          if (image != null) {
                            setState(() {
                              pickedImage = image;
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
              if (gameCategoriesList != null && gameCategoriesList!.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: DropdownButtonFormField<String>(
                    value: selectedCategory,
                    isExpanded: true,
                    decoration: InputDecoration(
                      labelText: 'التصنيف',
                      labelStyle: TextStyle(fontFamily: 'JannaR', color: colorScheme.onPrimary),
                      filled: true,
                      fillColor: isDark ? colorScheme.surfaceVariant : Colors.grey[100],
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    items: gameCategoriesList!
                        .map(
                          (cat) => DropdownMenuItem<String>(
                            value: cat,
                            child: Text(cat, style: const TextStyle(fontFamily: 'JannaR')),
                          ),
                        )
                        .toList(),
                    onChanged: (val) => setState(() => selectedCategory = val),
                  ),
                ),
              TextField(
                controller: nameController,
                decoration: InputDecoration(
                  labelText: 'اسم المنتج',
                  labelStyle: TextStyle(fontFamily: 'JannaR', color: colorScheme.onPrimary),
                  filled: true,
                  fillColor: isDark ? colorScheme.surfaceVariant : Colors.grey[100],
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
                style: TextStyle(fontFamily: 'JannaR', fontWeight: FontWeight.bold, fontSize: 18, color: colorScheme.onSurface),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: priceController,
                decoration: InputDecoration(
                  labelText: 'السعر',
                  labelStyle: TextStyle(fontFamily: 'JannaR', color: colorScheme.onPrimary),
                  filled: true,
                  fillColor: isDark ? colorScheme.surfaceVariant : Colors.grey[100],
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
                keyboardType: TextInputType.number,
                style: TextStyle(fontFamily: 'JannaR', fontWeight: FontWeight.bold, fontSize: 16, color: colorScheme.onSurface),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: currencyController,
                decoration: InputDecoration(
                  labelText: 'العملة',
                  labelStyle: TextStyle(fontFamily: 'JannaR', color: colorScheme.onPrimary),
                  filled: true,
                  fillColor: isDark ? colorScheme.surfaceVariant : Colors.grey[100],
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
                style: TextStyle(fontFamily: 'JannaR', fontWeight: FontWeight.bold, fontSize: 16, color: colorScheme.onSurface),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: descriptionController,
                decoration: InputDecoration(
                  labelText: 'وصف المنتج',
                  labelStyle: TextStyle(fontFamily: 'JannaR', color: colorScheme.onPrimary),
                  filled: true,
                  fillColor: isDark ? colorScheme.surfaceVariant : Colors.grey[100],
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
                maxLines: 3,
                style: TextStyle(fontFamily: 'JannaR', fontSize: 15, color: colorScheme.onSurface),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Text(
                        'نشط',
                        style: TextStyle(fontFamily: 'JannaR', fontSize: 16, color: colorScheme.onSurface),
                      ),
                      const SizedBox(width: 8),
                      Switch(
                        value: isActive,
                        //hoverColor: colorScheme.primary.withOpacity(0.1),
                        // focusColor: colorScheme.primary.withOpacity(0.1),
                        //inactiveThumbColor: isDark ? colorScheme.surfaceVariant : Colors.indigoAccent,
                        // inactiveTrackColor: isDark ? colorScheme.surface : Colors.black12,
                        //   activeColor: colorScheme.primary,
                        onChanged: (val) => setState(() => isActive = val),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      Text(
                        'رسوم اضافيه',
                        style: TextStyle(fontFamily: 'JannaR', fontSize: 16, color: colorScheme.onSurface),
                      ),
                      const SizedBox(width: 8),
                      Switch(value: feesOn, onChanged: (val) => setState(() => feesOn = val)),
                    ],
                  ),
                ],
              ),
              const Divider(),
              if (feesOn) ...[
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      ' رسوم اضافيه على',
                      style: TextStyle(fontFamily: 'JannaR', color: colorScheme.onPrimary),
                    ),
                    DropdownButton<String>(
                      value: selectedFee?['isId'] == true ? 'id' : 'email',
                      items: [
                        DropdownMenuItem(value: 'id', child: Text('ال ID')),
                        DropdownMenuItem(value: 'email', child: Text('ال Email,password')),
                      ],
                      onChanged: (value) {
                        setState(() {
                          if (value == 'id') {
                            selectedFee = {'isId': true};
                          } else if (value == 'email') {
                            selectedFee = {'isId': false};
                          }
                        });
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: feesPriceController,
                  decoration: InputDecoration(
                    labelText: 'سعر الاضافه على ${selectedFee?['isId'] == true ? 'ال ID' : 'ال Email'}',
                    labelStyle: const TextStyle(fontFamily: 'JannaR'),
                    filled: true,
                    fillColor: isDark ? colorScheme.surfaceVariant : Colors.grey[100],
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  onChanged: (value) => setState(() {
                    try {
                      selectedFee!.addAll({'price': int.parse(value)});
                    } catch (e) {
                      Constarcts.myLoggingF(e.toString());
                    }
                  }),
                  keyboardType: TextInputType.number,
                  style: const TextStyle(fontFamily: 'JannaR', fontWeight: FontWeight.bold, fontSize: 16),
                ),
                Text(selectedFee.toString()),
                const Divider(),
              ],
              Row(
                children: [
                  Text(
                    'العرض',
                    style: TextStyle(fontFamily: 'JannaR', fontSize: 16, color: colorScheme.onPrimary),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: !offerOn ? Colors.green : Colors.red, padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8)),
                    onPressed: () => setState(() => offerOn = !offerOn),
                    child: Text(
                      !offerOn ? 'تشغيل' : 'إيقاف',
                      style: const TextStyle(fontFamily: 'JannaR', color: Colors.white),
                    ),
                  ),
                ],
              ),
              if (offerOn) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: offerPriceController,
                        decoration: InputDecoration(
                          labelText: 'سعر العرض',
                          labelStyle: const TextStyle(fontFamily: 'JannaR'),
                          filled: true,
                          fillColor: isDark ? colorScheme.surfaceVariant : Colors.grey[100],
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        keyboardType: TextInputType.number,
                        style: const TextStyle(fontFamily: 'JannaR', fontWeight: FontWeight.bold, fontSize: 16),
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
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Text('تاريخ انتهاء العرض:', style: TextStyle(fontFamily: 'JannaR')),
                    const SizedBox(width: 8),
                    Text(
                      offerExpiry != null ? '${offerExpiry!.year}/${offerExpiry!.month}/${offerExpiry!.day}' : 'غير محدود',
                      style: const TextStyle(fontFamily: 'JannaR', color: Colors.green),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 16),
              ExpansionTile(
                title: Text('عرض طرق الملئ', style: TextStyle(color: colorScheme.onSurface)),
                subtitle: Text('عدد المدخلات: ${inputs.length}', style: TextStyle(color: colorScheme.onSurface.withOpacity(0.7))),
                children: [
                  ...['ID', 'EMAIL'].map(
                    (input) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            input,
                            style: TextStyle(fontFamily: 'JannaR', fontSize: 16, color: colorScheme.onSurface),
                          ),
                          Switch(
                            value: inputs.contains(input),
                            onChanged: (val) {
                              setState(() {
                                if (val) {
                                  if (!inputs.contains(input)) inputs.add(input);
                                } else {
                                  if (inputs.length != 1) {
                                    inputs.remove(input);
                                  } else {
                                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('لا يمكن إزالة $input إذا كان هو المدخل الوحيد'), duration: Duration(seconds: 2), backgroundColor: Colors.red));
                                  }
                                }
                              });
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.grey,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    ),
                    onPressed: uploading ? null : () => Navigator.pop(context),
                    child: const Text(
                      'إلغاء',
                      style: TextStyle(fontFamily: 'JannaR', color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                  ),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    ),
                    onPressed: uploading
                        ? null
                        : () async {
                            final name = nameController.text.trim();
                            final price = double.tryParse(priceController.text.trim()) ?? 0;
                            final currency = currencyController.text.trim();
                            String imageUrl = imageUrlController.text.trim();
                            final offerPrice = double.tryParse(offerPriceController.text.trim()) ?? 0;
                            final description = descriptionController.text.trim();
                            if (name.isEmpty || currency.isEmpty) return;
                            setState(() {
                              uploading = true;
                            });
                            if (pickedImage != null) {
                              final ref = FirebaseStorage.instance.ref().child('products/${DateTime.now().millisecondsSinceEpoch}_${pickedImage!.name}');
                              await ref.putFile(File(pickedImage!.path));
                              imageUrl = await ref.getDownloadURL();
                            }
                            final Map<String, dynamic> data = {
                              'name': name,
                              'price': price,
                              'currency': currency,
                              'imageUrl': imageUrl,
                              'description': description,
                              'isActive': isActive,
                              'feesOn': feesOn,
                              'inputs': inputs.isNotEmpty ? inputs : ['EMAIL', 'ID'],
                              'offerOn': offerOn,
                              'gameId': widget.productsGame != null ? widget.productsGame!['id'] : 'selectedGameId',
                              'category': selectedCategory,
                              'isService': false,
                              'createdAt': Timestamp.now(),
                            };
                            if (feesOn) {
                              data['fees'] = selectedFee ?? {'isId': true};
                            } else {
                              data['fees'] = null;
                            }
                            if (widget.product == null) {
                              data['order'] = Timestamp.now().millisecondsSinceEpoch;
                            }
                            if (offerOn) {
                              data['offerPrice'] = offerPrice;
                              data['offerExpiry'] = offerExpiry != null ? Timestamp.fromDate(offerExpiry!) : null;
                            } else {
                              data['offerPrice'] = 0;
                              data['offerExpiry'] = null;
                            }
                            if (widget.product == null) {
                              await FirebaseFirestore.instance.collection('products').add(data);
                            } else {
                              await FirebaseFirestore.instance.collection('products').doc(widget.product!.id).update(data);
                            }
                            setState(() {
                              uploading = false;
                            });
                            Navigator.pop(context);
                          },
                    child: uploading
                        ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                        : Text(
                            widget.product == null ? 'إضافة' : 'تحديث',
                            style: const TextStyle(fontFamily: 'JannaR', color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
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
