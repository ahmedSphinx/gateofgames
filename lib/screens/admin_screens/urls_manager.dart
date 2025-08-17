import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class UrlsManager extends StatefulWidget {
  const UrlsManager({super.key});

  @override
  State<UrlsManager> createState() => _UrlsManagerState();
}

class _UrlsManagerState extends State<UrlsManager> {
  List urls = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    fetchUrls();
  }

  Future<void> fetchUrls() async {
    final doc = await FirebaseFirestore.instance.collection('settings').doc('urls').get();
    setState(() {
      urls = doc.data()?['list'] ?? [];
      loading = false;
    });
  }

  Future<void> updateUrls() async {
    await FirebaseFirestore.instance.collection('settings').doc('urls').update({'list': urls});
    fetchUrls();
  }

  void addUrl() async {
    final nameController = TextEditingController();
    final urlController = TextEditingController();
    await showDialog(
      context: context,
      builder: (context) => MediaQuery(
        data: MediaQuery.of(context).copyWith(textScaleFactor: .9),

        child: AlertDialog(
          title: const Text('إضافة رابط جديد'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(labelText: 'الاسم'),
              ),
              TextField(
                controller: urlController,
                decoration: const InputDecoration(labelText: 'الرابط'),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('إلغاء')),
            TextButton(
              onPressed: () {
                if (nameController.text.isNotEmpty && urlController.text.isNotEmpty) {
                  setState(() {
                    urls.add({'name': nameController.text, 'url': urlController.text});
                  });
                  updateUrls();
                  Navigator.pop(context);
                }
              },
              child: const Text('إضافة'),
            ),
          ],
        ),
      ),
    );
  }

  void editUrl(int index) async {
    final nameController = TextEditingController(text: urls[index]['name']);
    final urlController = TextEditingController(text: urls[index]['url']);
    await showDialog(
      context: context,
      builder: (context) => MediaQuery(
        data: MediaQuery.of(context).copyWith(textScaleFactor: .9),
        child: AlertDialog(
          title: const Text('تعديل الرابط'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(labelText: 'الاسم'),
              ),
              TextField(
                controller: urlController,
                decoration: const InputDecoration(labelText: 'الرابط'),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('إلغاء')),
            TextButton(
              onPressed: () {
                if (nameController.text.isNotEmpty && urlController.text.isNotEmpty) {
                  setState(() {
                    urls[index] = {'name': nameController.text, 'url': urlController.text};
                  });
                  updateUrls();
                  Navigator.pop(context);
                }
              },
              child: const Text('حفظ'),
            ),
          ],
        ),
      ),
    );
  }

  void deleteUrl(int index) async {
    setState(() {
      urls.removeAt(index);
    });
    updateUrls();
  }

  void reorderUrls(int oldIndex, int newIndex) async {
    setState(() {
      if (newIndex > oldIndex) newIndex--;
      final item = urls.removeAt(oldIndex);
      urls.insert(newIndex, item);
    });
    updateUrls();
  }

  @override
  Widget build(BuildContext context) {
    return MediaQuery(
      data: MediaQuery.of(context).copyWith(textScaleFactor: .9),
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Theme.of(context).colorScheme.primary,
          title: const Text('إدارة الروابط'),
          actions: [IconButton(icon: const Icon(Icons.add), onPressed: addUrl, tooltip: 'إضافة رابط جديد')],
        ),
        backgroundColor: Theme.of(context).colorScheme.background,
        body: loading
            ? const Center(child: CircularProgressIndicator())
            : Card(
                margin: const EdgeInsets.all(16),
                elevation: 4,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                child: ReorderableListView(
                  onReorder: reorderUrls,
                  buildDefaultDragHandles: false,
                  children: [
                    for (int i = 0; i < urls.length; i++)
                      Card(
                        key: ValueKey(i),
                        margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 0),
                        elevation: 2,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        child: ListTile(
                          leading: ReorderableDragStartListener(
                            index: i,
                            child: Icon(Icons.drag_handle, color: Theme.of(context).colorScheme.secondary),
                          ),
                          title: Text(
                            urls[i]['name'] ?? '',
                            style: TextStyle(fontFamily: 'JannaR', fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text(
                            urls[i]['url'] ?? '',
                            style: TextStyle(fontFamily: 'JannaR', color: Theme.of(context).colorScheme.secondary),
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(icon: const Icon(Icons.edit), onPressed: () => editUrl(i), tooltip: 'تعديل'),
                              IconButton(icon: const Icon(Icons.delete), onPressed: () => deleteUrl(i), tooltip: 'حذف'),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
      ),
    );
  }
}
