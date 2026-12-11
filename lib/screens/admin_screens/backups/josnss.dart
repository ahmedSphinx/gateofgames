/* import 'package:json_diff/json_diff.dart';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;

enum DiffType { added, removed, modified }

class DiffItem {
  final String key;
  final dynamic oldValue;
  final dynamic newValue;
  final DiffType type;

  DiffItem({required this.key, required this.oldValue, required this.newValue, required this.type});
}

class JsonCompareScreen extends StatefulWidget {
  @override
  _JsonCompareScreenState createState() => _JsonCompareScreenState();
}

class _JsonCompareScreenState extends State<JsonCompareScreen> {
  Map<String, dynamic> json1 = {};
  Map<String, dynamic> json2 = {};
  List<DiffItem> _diffItems = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadAndCompareJson();
  }

  Future<void> _loadAndCompareJson() async {
    setState(() { _loading = true; _error = null; });
    try {
      final jsonStr1 = await rootBundle.loadString('assets/file1.json');
      final jsonStr2 = await rootBundle.loadString('assets/file2.json');

      final Map<String, dynamic> map1 = json.decode(jsonStr1) as Map<String, dynamic>? ?? {};
      final Map<String, dynamic> map2 = json.decode(jsonStr2) as Map<String, dynamic>? ?? {};

      final differ = JsonDiffer.fromJson(map1, map2);
      final diffMap = differ.diff();
      final diffItems = <DiffItem>[];

      // Try diffMap.value, fallback to diffMap if it's a Map
      final topLevel = (diffMap is Map<String, dynamic>) ? diffMap : (diffMap.value is Map<String, dynamic> ? diffMap.value : {});
      if (topLevel is Map<String, dynamic>) {
        for (var key in topLevel.keys) {
          final change = topLevel[key];
          if (change is Map<String, dynamic>?) {
            if (change?.containsKey('__old') == true && change?.containsKey('__new') == true) {
              diffItems.add(DiffItem(key: key, oldValue: change?['__old'], newValue: change?['__new'], type: DiffType.modified));
            } else if (change?.containsKey('__old') == true) {
              diffItems.add(DiffItem(key: key, oldValue: change?['__old'], newValue: null, type: DiffType.removed));
            } else if (change?.containsKey('__new') == true) {
              diffItems.add(DiffItem(key: key, oldValue: null, newValue: change?['__new'], type: DiffType.added));
            }
          }
        }
      }

      setState(() {
        json1 = map1;
        json2 = map2;
        _diffItems = diffItems;
        _loading = false;
        _error = null;
      });
    } catch (e) {
      setState(() {
        _diffItems = [];
        _loading = false;
        _error = e.toString();
      });
    }
  }

  Color _getColorForType(DiffType type) {
    switch (type) {
      case DiffType.added:
        return Colors.green.shade100;
      case DiffType.removed:
        return Colors.red.shade100;
      case DiffType.modified:
        return Colors.yellow.shade100;
    }
  }

  IconData _getIconForType(DiffType type) {
    switch (type) {
      case DiffType.added:
        return Icons.add;
      case DiffType.removed:
        return Icons.remove;
      case DiffType.modified:
        return Icons.edit;
    }
  }

  String _getLabelForType(DiffType type) {
    switch (type) {
      case DiffType.added:
        return "Added";
      case DiffType.removed:
        return "Removed";
      case DiffType.modified:
        return "Modified";
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Compare JSON Files', style: TextStyle(color: Theme.of(context).colorScheme.onPrimary)),
        backgroundColor: Theme.of(context).colorScheme.primary,
      ),
      body: (_loading)
          ? Center(child: CircularProgressIndicator())
          : (_error != null)
              ? Center(child: Text('Error: $_error', style: TextStyle(color: Theme.of(context).colorScheme.error)))
              : (_diffItems.isEmpty)
                  ? Center(child: Text("No differences found", style: TextStyle(color: Theme.of(context).colorScheme.onSurface)))
                  : ListView.builder(
                      itemCount: _diffItems.length,
                      itemBuilder: (context, index) {
                        final item = _diffItems[index];
                        return Card(
                          color: _getColorForType(item.type),
                          child: ListTile(
                            leading: Icon(_getIconForType(item.type), color: Theme.of(context).colorScheme.primary),
                            title: Text('${item.key} (${_getLabelForType(item.type)})', style: TextStyle(color: Theme.of(context).colorScheme.onSurface)),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                if (item.oldValue != null)
                                  Text('Old: ${item.oldValue}', style: TextStyle(color: Colors.red.shade700)),
                                if (item.newValue != null)
                                  Text('New: ${item.newValue}', style: TextStyle(color: Colors.green.shade700)),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
      floatingActionButton: FloatingActionButton(
        onPressed: _loadAndCompareJson,
        child: Icon(Icons.refresh, color: Theme.of(context).colorScheme.onPrimary),
        backgroundColor: Theme.of(context).colorScheme.primary,
        tooltip: 'Reload',
      ),
    );
  }
}
 */
