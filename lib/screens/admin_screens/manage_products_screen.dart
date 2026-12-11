import 'dart:developer';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:gateofgames/global/app_colors.dart';
import 'package:gateofgames/screens/admin_screens/product_edit_page.dart';

class ManageProductsPage extends StatefulWidget {
  const ManageProductsPage({super.key});

  @override
  State<ManageProductsPage> createState() => _ManageProductsPageState();
}

class _ManageProductsPageState extends State<ManageProductsPage> {
  var gamesList = <QueryDocumentSnapshot>[];

  @override
  void initState() {
    super.initState();
    fetchGames();
  }

  @override
  void dispose() {
    super.dispose();
  }

  Future<void> fetchGames() async {
    final snap = await FirebaseFirestore.instance.collection('games').get();
    setState(() {
      gamesList = snap.docs;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MediaQuery(
      data: MediaQuery.of(context).copyWith(textScaleFactor: .9),
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: AppColors.primary,
          title: const Text(
            'اختر اللعبة الاتي تريد إدارة منتجاتها',
            style: TextStyle(fontFamily: 'JannaR', color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
          ),
        ),
        backgroundColor: Theme.of(context).colorScheme.background,
        body: SingleChildScrollView(
          child: Column(
            children: [
              StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance.collection('games').snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                    return const Center(
                      child: Text('لا توجد ألعاب', style: TextStyle(fontFamily: 'JannaR')),
                    );
                  }
                  final games = snapshot.data!.docs;
                  return ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: games.length,
                    itemBuilder: (context, index) {
                      final game = games[index];
                      return Card(
                        child: ListTile(
                          leading: imagewidget(game.data() as Map<String, dynamic>),
                          title: Text(game['name'] ?? '', style: const TextStyle(fontFamily: 'JannaR')),
                          subtitle: Text(
                            'عدد المنتجات: ${game['productsCount']}',
                            style: const TextStyle(fontFamily: 'JannaR', fontSize: 12, color: Colors.grey),
                          ),
                          onTap: () {
                            var gamedata = game.data() as Map<String, dynamic>;
                            gamedata['id'] = game.id;
                            Navigator.push(context, MaterialPageRoute(builder: (context) => GamesProductEdittPage(productsGame: gamedata)));
                          },
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.edit, color: AppColors.primary),
                                onPressed: () {
                                  var gamedata = game.data() as Map<String, dynamic>;
                                  gamedata['id'] = game.id;
                                  Navigator.push(context, MaterialPageRoute(builder: (context) => GamesProductEdittPage(productsGame: gamedata)));
                                },
                                tooltip: 'تعديل',
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                },
              ),

              const SizedBox(height: 24),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  children: [
                    Divider(thickness: 1.5, color: Colors.grey[300]),
                    Row(
                      children: const [
                        Icon(Icons.category, color: AppColors.primary),
                        SizedBox(width: 8),
                        Text(
                          'منتجات بالتصنيف المحدد',
                          style: TextStyle(fontFamily: 'JannaR', fontWeight: FontWeight.bold, fontSize: 18),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance.collection('products').where('category', isNull: true).snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                    return const Padding(
                      padding: EdgeInsets.symmetric(vertical: 16),
                      child: Center(
                        child: Text(
                          'لا توجد منتجات بالتصنيف المحدد',
                          style: TextStyle(fontFamily: 'JannaR', color: Colors.grey),
                        ),
                      ),
                    );
                  }
                  return ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: snapshot.data!.docs.length,
                    separatorBuilder: (_, __) => Divider(height: 1, color: Colors.grey[200]),
                    itemBuilder: (context, index) {
                      final productDoc = snapshot.data!.docs[index];
                      final product = productDoc.data() as Map<String, dynamic>;
                      product['id'] = productDoc.id;
                      log('Product Data: $product');
                      return Card(
                        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                        elevation: 2,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        child: ListTile(
                          leading: imagewidget(product),
                          title: Text(
                            product['name'] ?? '',
                            style: const TextStyle(fontFamily: 'JannaR', fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                          subtitle: TextButton.icon(
                            icon: const Icon(Icons.info_outline, color: Colors.green, size: 18),
                            onPressed: () async {
                              QuerySnapshot gamesSnap = await FirebaseFirestore.instance.collection('games').where(FieldPath.documentId, isEqualTo: product['gameId']).get();
                              Map<String, dynamic>? game;
                              List? gameCategoriesList;
                              if (gamesSnap.docs.isNotEmpty) {
                                game = gamesSnap.docs.first.data() as Map<String, dynamic>;
                                game['id'] = gamesSnap.docs.first.id;
                                gameCategoriesList = game['categories'] as List?;
                              }
                              String? selectedCategory = product['category'] ?? (gameCategoriesList?.isNotEmpty == true ? gameCategoriesList!.first : null);

                              showDialog(
                                context: context,
                                builder: (context) {
                                  return AlertDialog(
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                    title: const Text('تفاصيل المنتج', style: TextStyle(fontFamily: 'JannaR')),
                                    content: SingleChildScrollView(
                                      child: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'اسم المنتج: ${product['name'] ?? 'غير محدد'}\n'
                                            'السعر: ${product['price'] ?? 'غير محدد'} ${product['currency'] ?? ''}\n'
                                            'الوصف: ${product['description'] ?? 'غير محدد'}',
                                            style: const TextStyle(fontFamily: 'JannaR'),
                                          ),
                                          if (game != null)
                                            ListTile(
                                              leading: imagewidget(game),
                                              title: Text('gameId: ${product['gameId'] ?? 'غير محدد'}', style: const TextStyle(fontFamily: 'JannaR')),
                                            ),
                                          const SizedBox(height: 8),
                                          if (gameCategoriesList != null && gameCategoriesList.isNotEmpty)
                                            Padding(
                                              padding: const EdgeInsets.symmetric(vertical: 8),
                                              child: StatefulBuilder(
                                                builder: (context, setStateDialog) {
                                                  return DropdownButtonFormField<String>(
                                                    value: selectedCategory,
                                                    isExpanded: true,
                                                    decoration: InputDecoration(
                                                      labelText: 'التصنيف',
                                                      filled: true,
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
                                                    onChanged: (val) async {
                                                      await FirebaseFirestore.instance.collection('products').doc(product['id']).update({'category': val});
                                                      setStateDialog(() {
                                                        selectedCategory = val;
                                                      });
                                                    },
                                                  );
                                                },
                                              ),
                                            ),
                                        ],
                                      ),
                                    ),
                                    actions: [
                                      TextButton(
                                        onPressed: () => Navigator.pop(context),
                                        child: const Text('إغلاق', style: TextStyle(fontFamily: 'JannaR')),
                                      ),
                                    ],
                                  );
                                },
                              );
                            },
                            label: Text(
                              'game: ${product['gameId'] ?? 'غير محدد'}',
                              style: const TextStyle(fontFamily: 'JannaR', fontSize: 12, color: Colors.green),
                            ),
                          ),
                          trailing: Icon(Icons.arrow_forward_ios, color: Colors.grey[400], size: 18),
                          onTap: () {},
                        ),
                      );
                    },
                  );
                },
              ),
              const SizedBox(height: 24),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  children: [
                    Divider(thickness: 1.5, color: Colors.grey[300]),
                    Row(
                      children: const [
                        Icon(Icons.remove_circle_outline, color: Colors.redAccent),
                        SizedBox(width: 8),
                        Text(
                          'منتجات بدون لعبة',
                          style: TextStyle(fontFamily: 'JannaR', fontWeight: FontWeight.bold, fontSize: 18),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance.collection('products').where('gameId', isNull: true).snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                    return const Padding(
                      padding: EdgeInsets.symmetric(vertical: 16),
                      child: Center(
                        child: Text(
                          'لا توجد منتجات بدون لعبة',
                          style: TextStyle(fontFamily: 'JannaR', color: Colors.grey),
                        ),
                      ),
                    );
                  }
                  return ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: snapshot.data!.docs.length,
                    separatorBuilder: (_, __) => Divider(height: 1, color: Colors.grey[200]),
                    itemBuilder: (context, index) {
                      final product = snapshot.data!.docs[index].data() as Map<String, dynamic>;
                      return Card(
                        color: Colors.pink[400],
                        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                        elevation: 2,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        child: ListTile(
                          leading: imagewidget(product),
                          title: Text(
                            product['name'] ?? '',
                            style: const TextStyle(fontFamily: 'JannaR', fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text(
                            'عدد المنتجات: ${product['category'] ?? product['serviceId'] ?? 'غير محدد'}',
                            style: const TextStyle(fontFamily: 'JannaR', fontSize: 12, color: Colors.grey),
                          ),
                          trailing: Icon(Icons.arrow_forward_ios, color: Colors.grey[400], size: 18),
                          onTap: () {},
                        ),
                      );
                    },
                  );
                },
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget imagewidget(Map<String, dynamic> product) {
    return (product['imageUrl'] != null && product['imageUrl'].toString().isNotEmpty)
        ? ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: CachedNetworkImage(
              imageUrl: product['imageUrl'],
              width: 48,
              height: 48,
              fit: BoxFit.cover,
              placeholder: (context, url) => Container(
                width: 48,
                height: 48,
                color: Colors.grey[200],
                child: const Center(child: CircularProgressIndicator()),
              ),
              errorWidget: (context, url, error) => Container(
                width: 48,
                height: 48,
                color: Colors.grey[200],
                child: const Icon(Icons.broken_image, color: Colors.grey, size: 24),
              ),
            ),
          )
        : Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(color: Colors.grey[200], borderRadius: BorderRadius.circular(8)),
            child: const Icon(Icons.videogame_asset, size: 28, color: Colors.grey),
          );
  }
}

class GamesProductEdittPage extends StatefulWidget {
  final Map<String, dynamic>? productsGame;

  const GamesProductEdittPage({super.key, this.productsGame});

  @override
  State<GamesProductEdittPage> createState() => _GamesProductEdittPageState();
}

class _GamesProductEdittPageState extends State<GamesProductEdittPage> {
  void _showProductDialog(BuildContext context, {DocumentSnapshot? product, Map? gamedata}) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ProductEditPage(product: product, productsGame: gamedata),
      ),
    );
  }

  void _deleteProduct(String productId) {
    showDialog(
      context: context,
      builder: (context) => MediaQuery(
        data: MediaQuery.of(context).copyWith(textScaleFactor: .9),
        child: AlertDialog(
          title: const Text('تأكيد الحذف', style: TextStyle(fontFamily: 'JannaR')),
          content: const Text('هل أنت متأكد أنك تريد حذف هذا المنتج؟', style: TextStyle(fontFamily: 'JannaR')),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('إلغاء', style: TextStyle(fontFamily: 'JannaR')),
            ),
            TextButton(
              onPressed: () async {
                await FirebaseFirestore.instance.collection('products').doc(productId).delete();
                Navigator.pop(context);
              },
              child: const Text(
                'حذف',
                style: TextStyle(fontFamily: 'JannaR', color: Colors.red),
              ),
            ),
          ],
        ),
      ),
    );
  }

  updateLength(length) {
    FirebaseFirestore.instance.collection('games').doc(widget.productsGame!['id']).update({'productsCount': length}).then((_) {}).catchError((error) {});
  }

  @override
  Widget build(BuildContext context) {
    return MediaQuery(
      data: MediaQuery.of(context).copyWith(textScaleFactor: .9),
      child: Scaffold(
        floatingActionButton: FloatingActionButton.extended(
          backgroundColor: AppColors.primary,
          onPressed: () => _showProductDialog(context, gamedata: widget.productsGame),
          icon: const Icon(Icons.add),
          label: const Text(
            'إضافة منتج',
            style: TextStyle(fontFamily: 'JannaR', fontWeight: FontWeight.bold),
          ),
        ),
        backgroundColor: Theme.of(context).colorScheme.background,

        appBar: AppBar(
          backgroundColor: AppColors.primary,
          title: const Text(
            'إدارة المنتجات',
            style: TextStyle(fontFamily: 'JannaR', color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.refresh, color: Colors.white),
              onPressed: () => setState(() {}),
              tooltip: 'تحديث',
            ),
          ],
        ),
        body: StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance.collection('products').where('gameId', isEqualTo: widget.productsGame!['id']).orderBy('order').snapshots(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
              return const Center(
                child: Text(
                  'لا توجد منتجات',
                  style: TextStyle(fontFamily: 'JannaR', fontSize: 18, color: Colors.grey),
                ),
              );
            }
            final products = snapshot.data!.docs;
            WidgetsBinding.instance.addPostFrameCallback((_) {
              updateLength(products.length);
            });
            return ReorderableListView(
              padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 10),
              buildDefaultDragHandles: false,
              onReorder: (oldIndex, newIndex) async {
                if (newIndex > oldIndex) newIndex--;
                final movedProduct = products[oldIndex];
                final updatedProducts = List<DocumentSnapshot>.from(products);
                updatedProducts.removeAt(oldIndex);
                updatedProducts.insert(newIndex, movedProduct);
                for (int i = 0; i < updatedProducts.length; i++) {
                  await FirebaseFirestore.instance.collection('products').doc(updatedProducts[i].id).update({'order': i});
                }
              },
              children: [
                for (int index = 0; index < products.length; index++)
                  Card(
                    key: ValueKey(products[index].id),
                    elevation: 6,
                    margin: const EdgeInsets.symmetric(vertical: 2),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                    // color: Colors.white,
                    child: Row(
                      children: [
                        ReorderableDragStartListener(
                          index: index,
                          child: Container(
                            margin: const EdgeInsets.symmetric(horizontal: 8),
                            child: Icon(Icons.drag_handle, color: Colors.grey[400], size: 28),
                          ),
                        ),
                        (products[index]['imageUrl'] != null && products[index]['imageUrl'].toString().isNotEmpty)
                            ? ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: SizedBox(
                                  width: 64,
                                  height: 64,
                                  child: CachedNetworkImage(
                                    imageUrl: products[index]['imageUrl'],
                                    fit: BoxFit.cover,
                                    placeholder: (context, url) => Container(
                                      width: 64,
                                      height: 64,
                                      color: Colors.grey[200],
                                      child: const Center(child: CircularProgressIndicator()),
                                    ),
                                    errorWidget: (context, url, error) => Container(
                                      width: 64,
                                      height: 64,
                                      color: Colors.grey[200],
                                      child: const Icon(Icons.broken_image, color: Colors.grey, size: 32),
                                    ),
                                  ),
                                ),
                              )
                            : Container(
                                width: 64,
                                height: 64,
                                decoration: BoxDecoration(color: Colors.grey[200], borderRadius: BorderRadius.circular(12)),
                                child: const Icon(Icons.image, size: 32, color: Colors.grey),
                              ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text(
                                    products[index]['name'] ?? '',
                                    style: TextStyle(fontFamily: 'JannaR', fontWeight: FontWeight.bold, fontSize: 19, color: Theme.of(context).colorScheme.onPrimary),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  Text('.  '),
                                  Text((products[index]['order']).toString()),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  Icon(Icons.attach_money, color: Colors.blueGrey, size: 18),
                                  const SizedBox(width: 2),
                                  Text(
                                    '${products[index]['price'] ?? '-'} ${products[index]['currency'] ?? ''}',
                                    style: const TextStyle(fontFamily: 'JannaR', fontSize: 15, color: Colors.blueGrey, fontWeight: FontWeight.w600),
                                  ),
                                ],
                              ),
                              if (products[index]['offerOn'] == true)
                                Padding(
                                  padding: const EdgeInsets.only(top: 2),
                                  child: Row(
                                    children: [
                                      Icon(Icons.local_offer, color: Colors.green, size: 18),
                                      const SizedBox(width: 4),
                                      Text(
                                        'عرض: ${products[index]['offerPrice'] ?? '-'}',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(fontFamily: 'JannaR', color: Colors.green, fontWeight: FontWeight.bold, fontSize: 14),
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          ' ${products[index]['offerExpiry'] != null ? ('حتى${(products[index]['offerExpiry'] as Timestamp).toDate().toString().split(' ')[0]}') : 'غير محدد'}',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(fontFamily: 'JannaR', color: Colors.orange, fontSize: 13),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8, height: 80),
                        PopupMenuButton<String>(
                          child: Icon(Icons.more_vert, color: Theme.of(context).iconTheme.color),

                          onSelected: (value) {
                            if (value == 'edit') {
                              _showProductDialog(context, product: products[index], gamedata: widget.productsGame);
                            } else if (value == 'delete') {
                              _deleteProduct(products[index].id);
                            }
                          },
                          itemBuilder: (context) => [
                            PopupMenuItem(
                              value: 'edit',
                              child: Row(
                                children: const [
                                  Icon(Icons.edit, color: Colors.blue),
                                  SizedBox(width: 8),
                                  Text('تعديل', style: TextStyle(fontFamily: 'JannaR')),
                                ],
                              ),
                            ),
                            PopupMenuItem(
                              value: 'delete',
                              child: Row(
                                children: const [
                                  Icon(Icons.delete, color: Colors.red),
                                  SizedBox(width: 8),
                                  Text('حذف', style: TextStyle(fontFamily: 'JannaR')),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}
