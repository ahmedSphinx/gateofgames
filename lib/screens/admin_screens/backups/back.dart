import 'dart:convert';
import 'dart:developer' show inspect, log;
import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:gateofgames/global/constarcts.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:share_plus/share_plus.dart';

Future<void> backupFirebaseStorage() async {
  try {
    final storage = FirebaseStorage.instance;
    Map<String, dynamic> backupData = {};

    // Recursively list all files and folders in Firebase Storage
    Future<void> collectFiles(Reference ref, Map<String, dynamic> map) async {
      final listResult = await ref.listAll();
      for (var item in listResult.items) {
        final metadata = await item.getMetadata();
        // Download the actual file data as bytes
        final data = await item.getData();
        map[item.fullPath] = {
          'name': item.name,
          'fullPath': item.fullPath,
          'size': metadata.size,
          'contentType': metadata.contentType,
          'updated': metadata.updated?.toIso8601String(),
          // Save the file data as base64 string for JSON compatibility
          'data': data != null ? base64Encode(data) : null,
        };
      }
      for (var prefix in listResult.prefixes) {
        await collectFiles(prefix, map);
      }
    }

    await collectFiles(storage.ref(), backupData);

    String jsonString = const JsonEncoder.withIndent('  ').convert(backupData);

    var status = await Permission.manageExternalStorage.request();
    if (!status.isGranted) {
      log('Manage external storage permission denied. Saving to app directory instead.');
      final appDir = await getExternalStorageDirectory();
      final file = File('${appDir?.path}/firebase_storage_backup${DateTime.now().year}_${DateTime.now().month}_${DateTime.now().day}_${DateTime.now().hour}:${DateTime.now().minute}.json');
      await file.writeAsString(jsonString);
      log('Storage backup saved to app directory: ${file.path}');
      await Share.shareXFiles([XFile(file.path)], text: 'Firebase Storage Backup');
      return;
    }

    final downloadsDir = Directory('/storage/emulated/0/Download');
    if (!await downloadsDir.exists()) {
      await downloadsDir.create(recursive: true);
    }
    final file = File('${downloadsDir.path}/firebase_storage_backup${DateTime.now().year}_${DateTime.now().month}_${DateTime.now().day}_${DateTime.now().hour}:${DateTime.now().minute}.json');

    await file.writeAsString(jsonString);
    log('Storage backup saved to Downloads: ${file.path}');
    // يمكنك هنا إضافة كود لمشاركة الملف مباشرة
    // await Share.shareXFiles([XFile(file.path)], text: 'Firebase Storage Backup');
  } catch (e, stack) {
    log('Error during Firebase Storage backup: $e');
    log(stack.toString());
  }
}

Future<void> backupFirestoreData() async {
  try {
    final firestore = FirebaseFirestore.instance;
    Map<String, dynamic> backupData = {};

    final collectionNames = ['adPackages', 'ads', 'games', 'products', 'services', 'settings', 'orders', 'special_requests', 'users'];
    for (var name in collectionNames) {
      final collection = firestore.collection(name);
      final snapshot = await collection.get();
      backupData[name] = snapshot.docs.map((doc) {
        final data = doc.data();
        final encodableData = _convertToEncodable(data);
        return {'id': doc.id, ...encodableData};
      }).toList();
    }

    String jsonString = const JsonEncoder.withIndent('  ').convert(backupData);

    // طلب صلاحية الكتابة على التخزين الخارجي
    var status = await Permission.manageExternalStorage.request();
    if (!status.isGranted) {
      log('Manage external storage permission denied. Saving to app directory instead.');
      final appDir = await getExternalStorageDirectory();
      final file = File('${appDir?.path}/firestore_backup${DateTime.now().year}_${DateTime.now().month}_${DateTime.now().day}_${DateTime.now().hour}:${DateTime.now().minute}.json');
      await file.writeAsString(jsonString);
      log('Backup saved to app directory: ${file.path}');
      // يمكنك هنا إضافة كود لمشاركة الملف مباشرة
      await Share.shareXFiles([XFile(file.path)], text: 'Firestore Backup');
      return;
    }

    // نحفظ في مجلد Downloads مباشرة
    final downloadsDir = Directory('/storage/emulated/0/Download');
    if (!await downloadsDir.exists()) {
      await downloadsDir.create(recursive: true);
    }
    final file = File('${downloadsDir.path}/firestore_backup${DateTime.now().year}_${DateTime.now().month}_${DateTime.now().day}_${DateTime.now().hour}:${DateTime.now().minute}.json');

    await file.writeAsString(jsonString);
    log('Backup saved to Downloads: ${file.path}');
    // يمكنك هنا إضافة كود لمشاركة الملف مباشرة
    // await Share.shareFiles([file.path], text: 'Firestore Backup');
  } catch (e, stack) {
    log('Error during Firestore backup: $e');
    log(stack.toString());
  }
}

Future<void> previewFirestoreBackup() async {
  try {
    final appDir = await getExternalStorageDirectory();
    final file = File('${appDir?.path}/firestore_backup${DateTime.now().year}_${DateTime.now().month}_${DateTime.now().day}_${DateTime.now().hour}_${DateTime.now().minute}.json');
    if (!await file.exists()) {
      log('Backup file not found: ${file.path}');
      return;
    }
    final jsonString = await file.readAsString();
    final decoded = json.decode(jsonString);
    log('Preview Firestore Backup as Map:');
    Constarcts.myLoggingINS(decoded); // يعرض البيانات كـ Map وليس String
  } catch (e, stack) {
    log('Error previewing Firestore backup: $e');
    log(stack.toString());
  }
}

Future<List<File>> previewAllFirestoreBackups() async {
  try {
    final appDir = await getExternalStorageDirectory();
    if (appDir == null) {
      log('App directory not found.');
      return [];
    }
    final dir = Directory(appDir.path);
    final files = dir.listSync().whereType<File>().where((f) => f.path.contains('firestore_backup') && f.path.endsWith('.json')).toList();
    if (files.isEmpty) {
      log('No backup files found in: ${dir.path}');
      return [];
    }
    /*     for (final file in files) {
      final jsonString = await file.readAsString();
      final decoded = json.decode(jsonString);
      log('Previewing: ${file.path}');
      Constarcts.myLoggingINS(decoded);
    }  */
    return files;
  } catch (e, stack) {
    log('Error previewing all Firestore backups: $e');
    log(stack.toString());
    return [];
  }
}

Future<List<File>> previewAllStorageBackups() async {
  try {
    final appDir = await getExternalStorageDirectory();
    if (appDir == null) {
      log('App directory not found.');
      return [];
    }
    final dir = Directory(appDir.path);
    final files = dir.listSync().whereType<File>().where((f) => f.path.contains('firebase_storage_backup') && f.path.endsWith('.json')).toList();
    if (files.isEmpty) {
      log('No storage backup files found in: ${dir.path}');
      return [];
    }
    return files;
  } catch (e, stack) {
    log('Error previewing all Storage backups: $e');
    log(stack.toString());
    return [];
  }
}

Map<String, dynamic> _convertToEncodable(Map<String, dynamic> data) {
  return data.map((key, value) {
    if (value is Timestamp) {
      return MapEntry(key, value.toDate().toIso8601String());
    } else if (value is DateTime) {
      return MapEntry(key, value.toIso8601String());
    } else if (value is GeoPoint) {
      return MapEntry(key, {'latitude': value.latitude, 'longitude': value.longitude});
    } else if (value is DocumentReference) {
      return MapEntry(key, value.path);
    } else if (value is Map) {
      return MapEntry(key, _convertToEncodable(Map<String, dynamic>.from(value)));
    } else if (value is List) {
      return MapEntry(
        key,
        value.map((item) {
          if (item is Map) {
            return _convertToEncodable(Map<String, dynamic>.from(item));
          }
          return item;
        }).toList(),
      );
    } else {
      return MapEntry(key, value);
    }
  });
}

class MyBackups extends StatefulWidget {
  const MyBackups({super.key});

  @override
  State<MyBackups> createState() => _MyBackupsState();
}

class _MyBackupsState extends State<MyBackups> {
  bool _isLoading = false;

  Future<void> _runBackup() async {
    setState(() => _isLoading = true);
    await backupFirestoreData();
    setState(() => _isLoading = false);
  }

  Future<void> _runBackupStorage() async {
    setState(() => _isLoading = true);
    await backupFirebaseStorage();
    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async => (!_isLoading),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Firestore Backups', style: TextStyle(fontFamily: 'JannaR')),

          backgroundColor: Colors.green.shade700,
          actions: [IconButton(icon: const Icon(Icons.refresh), onPressed: () => setState(() {}), tooltip: 'Refresh')],
        ),
        body: Stack(
          children: [
            Opacity(
              opacity: _isLoading ? 0.5 : 1.0,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          ElevatedButton.icon(
                            icon: const Icon(Icons.cloud_upload_outlined, color: Colors.white),
                            label: const Text(
                              'Backup',
                              style: TextStyle(fontFamily: 'JannaR', fontSize: 16, color: Colors.white),
                            ),
                            style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                            onPressed: _isLoading ? null : _runBackup,
                          ),
                          if (_isLoading)
                            const Padding(
                              padding: EdgeInsets.symmetric(horizontal: 8.0),
                              child: SizedBox(width: 24, height: 24, child: CircularProgressIndicator()),
                            ),
                          ElevatedButton.icon(
                            icon: const Icon(Icons.cloud_upload_outlined, color: Colors.white),
                            label: const Text(
                              'Backup Storage',
                              style: TextStyle(fontFamily: 'JannaR', fontSize: 16, color: Colors.white),
                            ),
                            style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                            onPressed: _isLoading ? null : _runBackupStorage,
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'النسخ الاحتياطية:',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontFamily: 'JannaR', fontSize: 18),
                      ),
                      const SizedBox(height: 8),
                      FutureBuilder(
                        future: previewAllFirestoreBackups(),
                        builder: (context, asyncSnapshot) {
                          if (asyncSnapshot.connectionState == ConnectionState.waiting) {
                            return const Center(child: CircularProgressIndicator());
                          }
                          if (asyncSnapshot.hasError) {
                            return Text('خطأ: ${asyncSnapshot.error}', style: const TextStyle(color: Colors.red));
                          }
                          if (!asyncSnapshot.hasData || asyncSnapshot.data == null || (asyncSnapshot.data as List).isEmpty) {
                            return const Center(
                              child: Text('لا توجد بيانات نسخ احتياطي متاحة', style: TextStyle(fontFamily: 'JannaR')),
                            );
                          }
                          final backups = asyncSnapshot.data as List<File>;
                          return ListView.separated(
                            shrinkWrap: true,
                            physics: ScrollPhysics(),
                            itemCount: backups.length,
                            separatorBuilder: (_, __) => const Divider(),
                            itemBuilder: (context, i) {
                              final backup = backups[i];
                              final displayPath = backup.path.split('/').last;
                              return Card(
                                elevation: 2,
                                child: ListTile(
                                  leading: const Icon(Icons.save, color: Colors.green),
                                  title: Text(displayPath, style: const TextStyle(fontFamily: 'JannaR')),
                                  subtitle: Text('Size: ${(backup.lengthSync() / (1024 * 1024)).toStringAsFixed(2)} MB', style: const TextStyle(fontSize: 12)),
                                  trailing: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      IconButton(
                                        icon: const Icon(Icons.visibility, color: Colors.blue),
                                        tooltip: 'Preview',
                                        onPressed: () async {
                                          try {
                                            final jsonString = await backup.readAsString();
                                            final decoded = json.decode(jsonString);
                                            showDialog(
                                              context: context,
                                              builder: (context) => BackupPreviewDialog(backupData: decoded is Map<String, dynamic> ? decoded : Map<String, dynamic>.from(decoded), fileName: displayPath),
                                            );
                                          } catch (e) {
                                            log('Error previewing backup: $e');
                                            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('خطأ في عرض النسخة الاحتياطية')));
                                          }
                                        },
                                      ),
                                      IconButton(
                                        icon: const Icon(Icons.share, color: Colors.orange),
                                        tooltip: 'Share',
                                        onPressed: () async {
                                          await Share.shareXFiles([XFile(backup.path)], text: 'Firestore Backup');
                                        },
                                      ),
                                      IconButton(
                                        icon: const Icon(Icons.delete, color: Colors.red),
                                        tooltip: 'Delete',
                                        onPressed: () async {
                                          try {
                                            await backup.delete();
                                            setState(() {});
                                            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم حذف النسخة الاحتياطية')));
                                          } catch (e) {
                                            log('Error deleting backup: $e');
                                            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('خطأ في حذف النسخة الاحتياطية')));
                                          }
                                        },
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          );
                        },
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'نسخ تخزين Storage:',
                        style: TextStyle(fontWeight: FontWeight.bold, fontFamily: 'JannaR', fontSize: 18),
                      ),
                      const SizedBox(height: 8),
                      FutureBuilder(
                        future: previewAllStorageBackups(),
                        builder: (context, asyncSnapshot) {
                          if (asyncSnapshot.connectionState == ConnectionState.waiting) {
                            return const Center(child: CircularProgressIndicator());
                          }
                          if (asyncSnapshot.hasError) {
                            return Text('خطأ: ${asyncSnapshot.error}', style: const TextStyle(color: Colors.red));
                          }
                          if (!asyncSnapshot.hasData || asyncSnapshot.data == null || (asyncSnapshot.data as List).isEmpty) {
                            return const Center(
                              child: Text('لا توجد نسخ تخزين متاحة', style: TextStyle(fontFamily: 'JannaR')),
                            );
                          }
                          final backups = asyncSnapshot.data as List<File>;
                          return ListView.separated(
                            shrinkWrap: true,
                            physics: ScrollPhysics(),
                            itemCount: backups.length,
                            separatorBuilder: (_, __) => const Divider(),
                            itemBuilder: (context, i) {
                              final backup = backups[i];
                              final displayPath = backup.path.split('/').last;
                              return Card(
                                elevation: 2,
                                child: ListTile(
                                  leading: const Icon(Icons.cloud_download, color: Colors.blue),
                                  title: Text(displayPath, style: const TextStyle(fontFamily: 'JannaR')),
                                  subtitle: Text('Size: ${(backup.lengthSync() / (1024 * 1024)).toStringAsFixed(2)} MB', style: const TextStyle(fontSize: 12)),
                                  trailing: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      IconButton(
                                        icon: const Icon(Icons.visibility, color: Colors.blue),
                                        tooltip: 'Preview',
                                        onPressed: () async {
                                          try {
                                            final jsonString = await backup.readAsString();
                                            final decoded = json.decode(jsonString);
                                            showDialog(
                                              context: context,
                                              builder: (context) => BackupPreviewStorageDialog(backupData: decoded is Map<String, dynamic> ? decoded : Map<String, dynamic>.from(decoded), fileName: displayPath),
                                            );
                                          } catch (e) {
                                            log('Error previewing storage backup: $e');
                                            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('خطأ في عرض نسخة التخزين')));
                                          }
                                        },
                                      ),
                                      IconButton(
                                        icon: const Icon(Icons.share, color: Colors.orange),
                                        tooltip: 'Share',
                                        onPressed: () async {
                                          await Share.shareXFiles([XFile(backup.path)], text: 'Firebase Storage Backup');
                                        },
                                      ),
                                      IconButton(
                                        icon: const Icon(Icons.delete, color: Colors.red),
                                        tooltip: 'Delete',
                                        onPressed: () async {
                                          try {
                                            await backup.delete();
                                            setState(() {});
                                            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم حذف نسخة التخزين')));
                                          } catch (e) {
                                            log('Error deleting storage backup: $e');
                                            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('خطأ في حذف نسخة التخزين')));
                                          }
                                        },
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
            if (_isLoading) Center(child: SizedBox(width: 50, height: 50, child: CircularProgressIndicator())),
          ],
        ),
      ),
    );
  }
}

class BackupPreviewDialog extends StatelessWidget {
  final Map<String, dynamic> backupData;
  final String fileName;
  const BackupPreviewDialog({required this.backupData, required this.fileName, super.key});

  @override
  Widget build(BuildContext context) {
    return MediaQuery(
      data: MediaQuery.of(context).copyWith(textScaleFactor: .9),
      child: AlertDialog(
        title: Row(
          children: [
            const Icon(Icons.insert_drive_file, color: Colors.green),
            const SizedBox(width: 8),
            Expanded(
              child: Text('Preview: $fileName', style: const TextStyle(fontFamily: 'JannaR')),
            ),
          ],
        ),
        content: SizedBox(
          width: double.maxFinite,
          child: backupData.isEmpty
              ? const Center(
                  child: Text('لا توجد بيانات في النسخة الاحتياطية', style: TextStyle(fontFamily: 'JannaR')),
                )
              : ListView(
                  shrinkWrap: true,
                  children: backupData.entries.map((entry) {
                    final value = entry.value;
                    if (value is List && value.isNotEmpty && value.first is Map) {
                      // Show each document in the collection as expandable
                      return ExpansionTile(
                        title: SelectableText(entry.key, style: const TextStyle(fontWeight: FontWeight.bold)),
                        children: (value).map<Widget>((doc) {
                          return ExpansionTile(
                            title: SelectableText(doc['id']?.toString() ?? '', style: const TextStyle(fontWeight: FontWeight.bold)),
                            children: [
                              ...doc.entries.map((field) {
                                if (field.value is List) {
                                  final listValue = field.value as List;
                                  return ExpansionTile(
                                    title: SelectableText(field.key, style: const TextStyle(fontWeight: FontWeight.bold)),
                                    children: listValue.isEmpty
                                        ? [
                                            const ListTile(
                                              title: Text('Empty List', style: TextStyle(fontFamily: 'JannaR', fontSize: 13)),
                                            ),
                                          ]
                                        : listValue.map<Widget>((item) {
                                            if (item is Map) {
                                              // If item is Map, show its fields in ExpansionTile
                                              return ExpansionTile(
                                                title: SelectableText(const JsonEncoder.withIndent('  ').convert(item['name']), style: const TextStyle(fontFamily: 'JannaR', fontSize: 13)),
                                                children: item.entries.map<Widget>((entry) {
                                                  return ListTile(
                                                    title: SelectableText(entry.key, style: const TextStyle(fontWeight: FontWeight.bold)),
                                                    subtitle: SelectableText(
                                                      const JsonEncoder.withIndent('  ').convert(entry.value) + (entry.value is String ? '' : ' (${entry.value.runtimeType})'),
                                                      style: const TextStyle(fontFamily: 'JannaR', fontSize: 13),
                                                      textDirection: TextDirection.ltr,
                                                    ),
                                                  );
                                                }).toList(),
                                              );
                                            } else {
                                              return ListTile(
                                                title: SelectableText(item.toString(), style: const TextStyle(fontFamily: 'JannaR', fontSize: 13)),
                                              );
                                            }
                                          }).toList(),
                                  );
                                } else if (field.value is Map) {
                                  final mapValue = field.value as Map;
                                  return ExpansionTile(
                                    title: SelectableText(field.key, style: const TextStyle(fontWeight: FontWeight.bold)),
                                    children: mapValue.entries.map<Widget>((entry) {
                                      return ListTile(
                                        title: SelectableText(entry.key, style: const TextStyle(fontWeight: FontWeight.bold)),
                                        subtitle: SelectableText(
                                          const JsonEncoder.withIndent('  ').convert(entry.value) + (entry.value is String ? '' : ' (${entry.value.runtimeType})'),
                                          style: const TextStyle(fontFamily: 'JannaR', fontSize: 13),
                                          textDirection: TextDirection.ltr,
                                        ),
                                      );
                                    }).toList(),
                                  );
                                } else {
                                  return ListTile(
                                    title: SelectableText(field.key, style: const TextStyle(fontWeight: FontWeight.bold)),
                                    subtitle: SelectableText(
                                      const JsonEncoder.withIndent('  ').convert(field.value) + (field.value is String ? '' : ' (${field.value.runtimeType})'),
                                      style: const TextStyle(fontFamily: 'JannaR', fontSize: 13),
                                      textDirection: TextDirection.ltr,
                                    ),
                                  );
                                }
                              }).toList(),
                            ],
                          );
                        }).toList(),
                      );
                    } else {
                      // Fallback: show as JSON
                      return ExpansionTile(
                        title: SelectableText(entry.key, style: const TextStyle(fontWeight: FontWeight.bold)),
                        children: [
                          Container(
                            //   color: Colors.grey.shade100,
                            padding: const EdgeInsets.all(8.0),
                            child: SelectableText(
                              const JsonEncoder.withIndent('  ').convert(value),
                              style: const TextStyle(fontFamily: 'JannaR', fontSize: 13),
                              textDirection: TextDirection.ltr,
                            ),
                          ),
                        ],
                      );
                    }
                  }).toList(),
                ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close', style: TextStyle(fontFamily: 'JannaR')),
          ),
        ],
      ),
    );
  }
}

class BackupPreviewStorageDialog extends StatelessWidget {
  final Map<String, dynamic> backupData;
  final String fileName;
  const BackupPreviewStorageDialog({required this.backupData, required this.fileName, super.key});

  // Helper to group files by folder
  Map<String, List<Map<String, dynamic>>> _groupByFolder(Map<String, dynamic> data) {
    final Map<String, List<Map<String, dynamic>>> folders = {};
    data.forEach((fullPath, meta) {
      final folder = fullPath.contains('/') ? fullPath.substring(0, fullPath.lastIndexOf('/')) : '';
      folders.putIfAbsent(folder, () => []).add(meta as Map<String, dynamic>);
    });
    return folders;
  }

  @override
  Widget build(BuildContext context) {
    final grouped = _groupByFolder(backupData);
    return MediaQuery(
      data: MediaQuery.of(context).copyWith(textScaleFactor: .9),
      child: AlertDialog(
        title: Row(
          children: [
            const Icon(Icons.cloud_download, color: Colors.blue),
            const SizedBox(width: 8),
            Expanded(
              child: Text('Preview: $fileName', style: const TextStyle(fontFamily: 'JannaR')),
            ),
          ],
        ),
        content: SizedBox(
          width: double.maxFinite,
          child: grouped.isEmpty
              ? const Center(
                  child: Text('لا توجد بيانات في النسخة الاحتياطية', style: TextStyle(fontFamily: 'JannaR')),
                )
              : ListView(
                  shrinkWrap: true,
                  children: grouped.entries.map((folderEntry) {
                    final folderName = folderEntry.key.isEmpty ? 'Root' : folderEntry.key;
                    final files = folderEntry.value;
                    return ExpansionTile(
                      title: SelectableText(folderName, style: const TextStyle(fontWeight: FontWeight.bold)),
                      children: files.map((meta) {
                        return ExpansionTile(
                          title: SelectableText(meta['name'] ?? '', style: const TextStyle(fontWeight: FontWeight.bold)),
                          subtitle: SelectableText(meta['fullPath'] ?? '', style: const TextStyle(fontSize: 12)),
                          children: [
                            ListTile(
                              title: const SelectableText('Size:', style: TextStyle(fontWeight: FontWeight.bold)),
                              subtitle: SelectableText('${meta['size'] ?? 'Unknown'} bytes'),
                            ),
                            if (meta['contentType'] != null)
                              ListTile(
                                title: const Text('Type:', style: TextStyle(fontWeight: FontWeight.bold)),
                                subtitle: SelectableText(meta['contentType']),
                              ),
                            if (meta['updated'] != null)
                              ListTile(
                                title: const Text('Updated:', style: TextStyle(fontWeight: FontWeight.bold)),
                                subtitle: SelectableText(meta['updated']),
                              ),
                            if (meta['data'] != null)
                              ListTile(
                                title: const Text('File Data (Base64)', style: TextStyle(fontWeight: FontWeight.bold)),
                                subtitle: Row(
                                  children: [
                                    if (meta['contentType'] != null) ...[
                                      if (meta['contentType'].toString().startsWith('image/'))
                                        Image.memory(base64Decode(meta['data']), width: 100, errorBuilder: (context, error, stackTrace) => const Icon(Icons.broken_image))
                                      else if (meta['contentType'].toString().startsWith('text/'))
                                        Expanded(
                                          child: SingleChildScrollView(
                                            scrollDirection: Axis.horizontal,
                                            child: SelectableText(utf8.decode(base64Decode(meta['data'])), style: const TextStyle(fontSize: 12, fontFamily: 'JannaR')),
                                          ),
                                        )
                                      else if (meta['contentType'].toString().startsWith('application/pdf'))
                                        const Icon(Icons.picture_as_pdf, color: Colors.red)
                                      else if (meta['contentType'].toString().startsWith('audio/'))
                                        const Icon(Icons.audiotrack, color: Colors.blue)
                                      else if (meta['contentType'].toString().startsWith('video/'))
                                        const Icon(Icons.videocam, color: Colors.purple)
                                      else
                                        Expanded(
                                          child: SelectableText(meta['data'], style: const TextStyle(fontSize: 12, fontFamily: 'JannaR')),
                                        ),
                                    ],
                                  ],
                                ),
                              ),
                          ],
                        );
                      }).toList(),
                    );
                  }).toList(),
                ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close', style: TextStyle(fontFamily: 'JannaR')),
          ),
        ],
      ),
    );
  }
}
