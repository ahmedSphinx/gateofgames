import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:gateofgames/global/app_colors.dart';
import 'edit_game_screen.dart'; // Import the new EditGameScreen

class ManageGamesPage extends StatefulWidget {
  const ManageGamesPage({super.key});

  @override
  State<ManageGamesPage> createState() => _ManageGamesPageState();
}

class _ManageGamesPageState extends State<ManageGamesPage> {
  @override
  Widget build(BuildContext context) {
    return MediaQuery(
      data: MediaQuery.of(context).copyWith(textScaleFactor: .9),
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: AppColors.primary,
          title: const Text(
            'إدارة الألعاب',
            style: TextStyle(fontFamily: 'JannaR', color: Colors.white),
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.filter_list, color: Colors.white),
              tooltip: 'إعادة ترتيب الألعاب',
              onPressed: _showReorderGamesDialog,
            ),
          ],
        ),
        backgroundColor: Theme.of(context).colorScheme.background,

        body: StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance.collection('games').orderBy('order').snapshots(),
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
              itemCount: games.length,
              itemBuilder: (context, index) {
                final game = games[index];
                final categories = (game['categories'] ?? []) as List;
                return Card(
                  child: ExpansionTile(
                    leading: (game['imageUrl'] != null && game['imageUrl'].toString().isNotEmpty)
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: CachedNetworkImage(
                              imageUrl: game['imageUrl'],
                              width: 48,
                              height: 48,
                              fit: BoxFit.cover,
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
                          ),
                    title: Text(game['name'] ?? '', style: const TextStyle(fontFamily: 'JannaR')),
                    subtitle: Text(
                      'عدد المنتجات: ${game['productsCount']}',
                      style: const TextStyle(fontFamily: 'JannaR', fontSize: 12, color: Colors.grey),
                    ),
                    trailing: PopupMenuButton<int>(
                      child: Icon(Icons.more_vert, color: Theme.of(context).iconTheme.color),
                      onSelected: (value) {
                        if (value == 0) {
                          Navigator.push(context, MaterialPageRoute(builder: (context) => EditGameScreen(game: game)));
                        } else if (value == 1) {
                          _deleteGame(game.id);
                        }
                      },
                      itemBuilder: (context) => [
                        PopupMenuItem<int>(
                          value: 0,
                          child: Row(
                            children: const [
                              Icon(Icons.edit, color: Colors.amber),
                              SizedBox(width: 8),
                              Text('تعديل', style: TextStyle(fontFamily: 'JannaR')),
                            ],
                          ),
                        ),
                        PopupMenuItem<int>(
                          value: 1,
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
                    children: [
                      if (categories.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                          child: Wrap(
                            spacing: 6,
                            children: [
                              for (final cat in categories)
                                Chip(
                                  label: Text(
                                    cat.toString(),
                                    style: TextStyle(fontFamily: 'JannaR', fontSize: 12, color: Theme.of(context).colorScheme.primary),
                                  ),
                                  backgroundColor: Colors.blue.shade50,
                                ),
                            ],
                          ),
                        )
                      else
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                          child: Text(
                            'لا توجد تصنيفات',
                            style: TextStyle(fontFamily: 'JannaR', fontSize: 12, color: Colors.grey[600]),
                          ),
                        ),
                    ],
                  ),
                );
              },
            );
          },
        ),
        floatingActionButton: MediaQuery(
          data: MediaQuery.of(context).copyWith(textScaleFactor: .9),
          child: FloatingActionButton(
            backgroundColor: AppColors.primary,
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => EditGameScreen())),
            child: const Icon(Icons.add),
          ),
        ),
      ),
    );
  }

  void _deleteGame(String gameId) async {
    await FirebaseFirestore.instance.collection('games').doc(gameId).delete();
    setState(() {});
  }

  void _showReorderGamesDialog() async {
    final snapshot = await FirebaseFirestore.instance.collection('games').orderBy('order').get();
    List<QueryDocumentSnapshot> games = List.from(snapshot.docs);
    List<QueryDocumentSnapshot> tempGames = List.from(games);
    bool isSaving = false;
    if (!mounted) return;
    await showDialog(
      context: context,
      builder: (context) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(textScaleFactor: .9),
          child: StatefulBuilder(
            builder: (context, setStateDialog) => AlertDialog(
              title: const Text('إعادة ترتيب الألعاب', style: TextStyle(fontFamily: 'JannaR')),
              content: SizedBox(
                width: 350,
                height: 400,
                child: ReorderableListView(
                  buildDefaultDragHandles: true,
                  children: [
                    for (int i = 0; i < tempGames.length; i++)
                      Card(
                        key: ValueKey(tempGames[i].id),
                        child: ListTile(
                          title: Text(
                            ' $i ' + (tempGames[i]['name'] ?? ''),
                            textDirection: TextDirection.ltr,
                            textAlign: TextAlign.center,
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontFamily: 'JannaR'),
                          ),
                          leading: const Icon(Icons.drag_handle, color: Colors.grey, size: 24),
                        ),
                      ),
                  ],
                  onReorder: (oldIndex, newIndex) {
                    setStateDialog(() {
                      if (newIndex > oldIndex) newIndex--;
                      final item = tempGames.removeAt(oldIndex);
                      tempGames.insert(newIndex, item);
                    });
                  },
                ),
              ),
              actions: [
                TextButton(
                  child: const Text('إلغاء', style: TextStyle(fontFamily: 'JannaR')),
                  onPressed: () => Navigator.pop(context),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
                  onPressed: (isSaving || ListEquality().equals(tempGames.map((g) => g.id).toList(), games.map((g) => g.id).toList()))
                      ? null
                      : () async {
                          setStateDialog(() => isSaving = true);
                          for (int i = 0; i < tempGames.length; i++) {
                            await FirebaseFirestore.instance.collection('games').doc(tempGames[i].id).update({'order': i});
                          }
                          Navigator.pop(context);
                          if (mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('تم حفظ ترتيب الألعاب بنجاح', style: TextStyle(fontFamily: 'JannaR')),
                              ),
                            );
                            setState(() {});
                          }
                        },
                  child: isSaving
                      ? SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                      : const Text(
                          'حفظ',
                          style: TextStyle(fontFamily: 'JannaR', color: Colors.white),
                        ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
