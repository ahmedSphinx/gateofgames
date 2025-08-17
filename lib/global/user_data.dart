
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:gateofgames/global/constarcts.dart';

class UserData {
  static Map<String, dynamic>? data;
  static String? phone;

  static Future<void> fetchUser(String phone) async {
    final doc = await FirebaseFirestore.instance.collection('users').doc(phone).get();
    if (doc.exists) {
      data = doc.data();
      phone = doc.id.toString();
      Constarcts.myLoggingINS(data);
    }
  }

  static Future<void> updateUser(String phone, Map<String, dynamic> newData) async {
    await FirebaseFirestore.instance.collection('users').doc(phone).update(newData);
  }
}

class AdsData {
  static List<Map<String, dynamic>> _cache = [];
  static DateTime? _lastFetched;

  static List<Map<String, dynamic>> get data => _cache;

  static Future<void> fetchAds({bool forceRefresh = false}) async {
    if (_cache.isNotEmpty && !forceRefresh) return;

    final snapshot = await FirebaseFirestore.instance.collection('ads').where('status', isEqualTo: 'active').get();

    if (snapshot.docs.isNotEmpty) {
      _cache = snapshot.docs.map((doc) {
        final map = Map<String, dynamic>.from(doc.data());
        map['id'] = doc.id;
        map['impressions'] = map['impressions'] ?? 0;
        return map;
      }).toList();

      _lastFetched = DateTime.now();
    }
  }

  static Map<String, dynamic>? getNextAd() {
    if (_cache.isEmpty) return null;

    // sort حسب عدد مرات العرض
    _cache.sort((a, b) => (a['impressions'] as int).compareTo(b['impressions'] as int));

    final ad = _cache.first;
    ad['impressions'] = (ad['impressions'] as int) + 1;
    return ad;
  }

  // تحديث impressions في firebase بشكل batch كل فترة
  static Future<void> syncImpressions() async {
    final batch = FirebaseFirestore.instance.batch();
    for (var ad in _cache) {
      final docRef = FirebaseFirestore.instance.collection('ads').doc(ad['id']);
      batch.update(docRef, {'impressions': ad['impressions']});
    }
    await batch.commit();
  }
}

/*  static Future<void> updateAds(String id, Map<String, dynamic> newData) async {
    await FirebaseFirestore.instance.collection('ads').doc(id).update(newData);
  } */
