import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:gateofgames/global/app_colors.dart';
import 'package:gateofgames/global/constants.dart';
import 'package:gateofgames/global/app_data.dart';
import 'package:gateofgames/screens/admin_screens/review_orders_page.dart';
import 'package:gateofgames/screens/games_screens/product_details_screen.dart';

class ManageUsersPage extends StatefulWidget {
  final int usersc;

  const ManageUsersPage({super.key, required this.usersc});

  @override
  State<ManageUsersPage> createState() => _ManageUsersPageState();
}

class _ManageUsersPageState extends State<ManageUsersPage> {
  final List<DocumentSnapshot> _users = [];
  List<DocumentSnapshot> _filteredUsers = [];
  bool _isLoading = false;
  bool _hasMore = true;
  DocumentSnapshot? _lastUser;
  static const int _perPage = 100;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchChanged);
    _fetchUsers();
  }

  void _onSearchChanged() {
    final query = _searchController.text.trim();
    if (query.isEmpty) {
      setState(() => _filteredUsers = List.from(_users));
    } else {
      setState(() {
        _filteredUsers = _users.where((user) {
          final name = user['name']?.toString() ?? '';
          final phone = user['phone']?.toString() ?? '';
          return name.contains(query) || phone.contains(query);
        }).toList();
      });
    }
  }

  Future<void> _fetchUsers() async {
    if (_isLoading || !_hasMore) return;
    setState(() => _isLoading = true);
    Query query = FirebaseFirestore.instance.collection('users').orderBy('role').orderBy('name').limit(_perPage);
    if (_lastUser != null) {
      query = query.startAfterDocument(_lastUser!);
    }
    final snapshot = await query.get();
    if (snapshot.docs.isNotEmpty) {
      _lastUser = snapshot.docs.last;
      _users.addAll(snapshot.docs);
      if (snapshot.docs.length < _perPage) _hasMore = false;
    } else {
      _hasMore = false;
    }
    _filteredUsers = List.from(_users);
    _onSearchChanged();
    setState(() => _isLoading = false);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Color _roleColor(String role, BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    switch (role) {
      case 'admin':
        return scheme.primary.withOpacity(0.7);
      case 'manager':
        return scheme.secondary.withOpacity(0.7);
      default:
        return scheme.surface;
    }
  }

  @override
  Widget build(BuildContext context) {
    return MediaQuery(
      data: MediaQuery.of(context).copyWith(textScaleFactor: .9),
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: AppColors.primary,
          title: const Text(
            'إدارة المستخدمين',
            style: TextStyle(fontFamily: 'JannaR', color: Colors.white),
          ),
        ),
        body: Column(
          children: [
            Container(
              color: Colors.amber,
              width: double.infinity,
              height: 30,
              child: Text(
                'عدد النتائج البحث: ${_filteredUsers.length} من ${widget.usersc} عدد كلي',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, fontFamily: 'JannaR', color: Colors.white),
              ),
            ),
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: 'بحث بالاسم أو رقم الهاتف',
                  hintStyle: TextStyle(fontFamily: 'JannaR', color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7)),
                  prefixIcon: Icon(Icons.search, color: Theme.of(context).colorScheme.primary),
                  filled: true,
                  fillColor: Theme.of(context).colorScheme.surface,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
                style: TextStyle(fontFamily: 'JannaR', fontSize: 16, color: Theme.of(context).colorScheme.onSurface),
              ),
            ),
            Expanded(
              child: _isLoading && _filteredUsers.isEmpty
                  ? const Center(child: CircularProgressIndicator())
                  : _filteredUsers.isEmpty
                  ? const Center(
                      child: Text('لا يوجد مستخدمون', style: TextStyle(fontFamily: 'JannaR')),
                    )
                  : ListView.builder(
                      itemCount: _filteredUsers.length,
                      itemBuilder: (context, index) {
                        final user = _filteredUsers[index];
                        final role = user['role'] ?? 'user';
                        final imgUrl = user['profile'] ?? '';
                        return Card(
                          elevation: 4,
                          color: _roleColor(role, context),
                          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                          child: ListTile(
                            //tileColor: _roleColor(role, context),
                            leading: imgUrl.isNotEmpty
                                ? GestureDetector(
                                    onTap: () {
                                      showDialog(
                                        context: context,
                                        builder: (context) => MediaQuery(
                                          data: MediaQuery.of(context).copyWith(textScaleFactor: .9),
                                          child: Dialog(
                                            backgroundColor: Colors.transparent,
                                            child: InteractiveViewer(
                                              child: ClipRRect(
                                                borderRadius: BorderRadius.circular(16),
                                                child: CachedNetworkImage(
                                                  imageUrl: imgUrl,
                                                  fit: BoxFit.contain,
                                                  placeholder: (context, url) => Container(
                                                    height: 300,
                                                    width: 300,
                                                    color: Colors.grey[200],
                                                    child: const Center(child: CircularProgressIndicator()),
                                                  ),
                                                  errorWidget: (context, url, error) => Container(
                                                    height: 300,
                                                    width: 300,
                                                    color: Colors.grey[200],
                                                    child: const Icon(Icons.error, color: Colors.red),
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                      );
                                    },
                                    child: CircleAvatar(
                                      radius: 28,
                                      backgroundColor: Theme.of(context).colorScheme.primary.withOpacity(0.15),
                                      child: ClipOval(
                                        child: CachedNetworkImage(
                                          imageUrl: imgUrl,
                                          width: 56,
                                          height: 56,
                                          fit: BoxFit.cover,
                                          placeholder: (context, url) => CircularProgressIndicator(strokeWidth: 2, color: Theme.of(context).colorScheme.primary),
                                          errorWidget: (context, url, error) => Icon(Icons.person, color: Theme.of(context).colorScheme.onSurface, size: 32),
                                        ),
                                      ),
                                    ),
                                  )
                                : CircleAvatar(
                                    radius: 28,
                                    backgroundColor: Theme.of(context).colorScheme.primary.withOpacity(0.15),
                                    child: Icon(Icons.person, color: Theme.of(context).colorScheme.onSurface, size: 32),
                                  ),
                            title: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  UserData.data!['name'] == user['name'] ? '${user['name']} (انا)' : user['name'],
                                  style: TextStyle(fontFamily: 'JannaR', fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.onSurface),
                                ),
                                Text(
                                  user['phone'] ?? '',
                                  textDirection: TextDirection.ltr,
                                  style: TextStyle(fontFamily: 'JannaR', fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.onSurface),
                                ),
                              ],
                            ),
                            subtitle: Text(
                              'الصلاحية: ${role == 'admin'
                                  ? 'اونر'
                                  : role == 'manager'
                                  ? 'مدير'
                                  : 'عميل'}',
                              style: TextStyle(fontFamily: 'JannaR', color: Theme.of(context).colorScheme.onSurface.withOpacity(0.8)),
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                DropdownButton<String>(
                                  value: role,
                                  dropdownColor: Theme.of(context).colorScheme.surface,
                                  iconEnabledColor: Theme.of(context).colorScheme.primary,
                                  items: const [
                                    DropdownMenuItem(
                                      value: 'admin',
                                      child: Text('اونر', style: TextStyle(fontFamily: 'JannaR')),
                                    ),
                                    DropdownMenuItem(
                                      value: 'user',
                                      child: Text('عميل', style: TextStyle(fontFamily: 'JannaR')),
                                    ),
                                    DropdownMenuItem(
                                      value: 'manager',
                                      child: Text('مدير', style: TextStyle(fontFamily: 'JannaR')),
                                    ),
                                  ],
                                  onChanged: (val) async {
                                    if (val != null) {
                                      await FirebaseFirestore.instance.collection('users').doc(user.id).update({'role': val});
                                      final updatedUser = await FirebaseFirestore.instance.collection('users').doc(user.id).get();
                                      setState(() {
                                        final idx = _users.indexWhere((u) => u.id == user.id);
                                        if (idx != -1) _users[idx] = updatedUser;
                                        _onSearchChanged();
                                      });
                                    }
                                  },
                                ),
                                IconButton(
                                  icon: Icon(Icons.delete, color: Theme.of(context).colorScheme.error),
                                  onPressed: () async {
                                    await FirebaseFirestore.instance.collection('users').doc(user.id).delete();
                                    setState(() {
                                      _users.removeWhere((u) => u.id == user.id);
                                      _onSearchChanged();
                                    });
                                  },
                                ),
                              ],
                            ),

                            onTap: () => showUserDataDialog(user),
                          ),
                        );
                      },
                    ),
            ),
            if (_hasMore)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _fetchUsers,
                  child: _isLoading ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2)) : const Text('تحميل المزيد', style: TextStyle(fontFamily: 'JannaR')),
                ),
              ),
          ],
        ),
      ),
    );
  }

  void showUserDataDialog(DocumentSnapshot user) {
    Constarcts.myLoggingF(user);
    showDialog(
      context: context,
      builder: (context) {
        final colorScheme = Theme.of(context).colorScheme;
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(textScaleFactor: .9),
          child: AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
            title: Row(
              children: [
                Icon(Icons.person, color: colorScheme.primary),
                SizedBox(width: 8),
                Text(
                  user['name'] ?? '-',
                  style: TextStyle(fontFamily: 'JannaR', color: colorScheme.onSurface),
                ),
              ],
            ),
            content: SizedBox(
              width: 350,
              child: ListView(
                shrinkWrap: true,
                children: [
                  GestureDetector(
                    onTap: () {
                      showDialog(
                        context: context,
                        builder: (context) => MediaQuery(
                          data: MediaQuery.of(context).copyWith(textScaleFactor: .9),
                          child: Dialog(
                            backgroundColor: Colors.transparent,
                            child: InteractiveViewer(
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(16),
                                child: CachedNetworkImage(
                                  imageUrl: user['profile'],
                                  fit: BoxFit.contain,
                                  placeholder: (context, url) => Container(
                                    height: 300,
                                    width: 300,
                                    color: Colors.grey[200],
                                    child: const Center(child: CircularProgressIndicator()),
                                  ),
                                  errorWidget: (context, url, error) => Container(
                                    height: 300,
                                    width: 300,
                                    color: Colors.grey[200],
                                    child: const Icon(Icons.error, color: Colors.red),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                    child: CircleAvatar(
                      radius: 60,
                      backgroundColor: Theme.of(context).colorScheme.primary.withOpacity(0.5),
                      child: ClipOval(
                        child: CachedNetworkImage(
                          imageUrl: user['profile'],
                          width: 100,
                          height: 100,
                          fit: BoxFit.cover,
                          placeholder: (context, url) => CircularProgressIndicator(strokeWidth: 2, color: Theme.of(context).colorScheme.primary),
                          errorWidget: (context, url, error) => Icon(Icons.person, color: Theme.of(context).colorScheme.onSurface, size: 32),
                        ),
                      ),
                    ),
                  ),

                  // --- Basic Info ---
                  Divider(color: colorScheme.primary.withOpacity(0.2)),
                  Text(
                    'البيانات الأساسية',
                    style: TextStyle(fontWeight: FontWeight.bold, color: colorScheme.primary, fontFamily: 'JannaR'),
                  ),
                  Divider(color: colorScheme.primary.withOpacity(0.2)),
                  ListTile(
                    leading: Icon(Icons.person, color: colorScheme.primary),
                    title: Text(
                      'الاسم',
                      style: TextStyle(fontFamily: 'JannaR', color: colorScheme.onSurface),
                    ),
                    subtitle: SelectableText(
                      user['name'] ?? '-',
                      style: TextStyle(fontFamily: 'JannaR', color: colorScheme.onSurface),
                    ),
                  ),
                  ListTile(
                    leading: Icon(Icons.phone, color: colorScheme.primary),
                    title: Text(
                      'رقم الهاتف',
                      style: TextStyle(fontFamily: 'JannaR', color: colorScheme.onSurface),
                    ),
                    subtitle: SelectableText(
                      user['phone'] ?? '-',
                      style: TextStyle(fontFamily: 'JannaR', color: colorScheme.onSurface),
                    ),
                  ),
                  if ((user.data() as Map<String, dynamic>?)?.containsKey('birthday') == true && user['birthday'] != null)
                    ListTile(
                      leading: Icon(Icons.cake, color: colorScheme.primary),
                      title: Text(
                        'تاريخ الميلاد',
                        style: TextStyle(fontFamily: 'JannaR', color: colorScheme.onSurface),
                      ),
                      subtitle: SelectableText(
                        (user['birthday'] as Timestamp).toDate().toString().split(' ')[0],
                        style: TextStyle(fontFamily: 'JannaR', color: colorScheme.onSurface),
                      ),
                    ),
                  Divider(color: colorScheme.primary.withOpacity(0.2)),
                  // --- Status ---
                  Text(
                    'الحالة',
                    style: TextStyle(fontWeight: FontWeight.bold, color: colorScheme.primary, fontFamily: 'JannaR'),
                  ),
                  Divider(color: colorScheme.primary.withOpacity(0.2)),
                  ListTile(
                    leading: Icon(Icons.verified_user, color: user['isVerified'] == true ? Colors.green : colorScheme.outline),
                    title: Text(
                      'حالة التحقق',
                      style: TextStyle(fontFamily: 'JannaR', color: colorScheme.onSurface),
                    ),
                    subtitle: Text(
                      user['isVerified'] == true ? 'مفعل' : 'غير مفعل',
                      style: TextStyle(fontFamily: 'JannaR', color: colorScheme.onSurface),
                    ),
                  ),
                  ListTile(
                    leading: Icon(Icons.block, color: user['isBanned'] == true ? colorScheme.error : colorScheme.outline),
                    title: Text(
                      'حالة الحظر',
                      style: TextStyle(fontFamily: 'JannaR', color: colorScheme.onSurface),
                    ),
                    subtitle: Text(
                      user['isBanned'] == true ? 'محظور' : 'نشط',
                      style: TextStyle(fontFamily: 'JannaR', color: user['isBanned'] == true ? colorScheme.error : colorScheme.primary),
                    ),
                    trailing: Switch(
                      value: user['isBanned'] == true,
                      activeColor: colorScheme.error,
                      inactiveThumbColor: colorScheme.primary,
                      onChanged: (val) async {
                        await FirebaseFirestore.instance.collection('users').doc(user.id).update({'isBanned': val});
                        final updatedUser = await FirebaseFirestore.instance.collection('users').doc(user.id).get();
                        Navigator.of(context).pop();
                        showUserDataDialog(updatedUser);
                      },
                    ),
                  ),
                  ListTile(
                    leading: Icon(Icons.visibility, color: user['isOnline'] == true ? Colors.green : colorScheme.outline),
                    title: Text(
                      'متصل الآن',
                      style: TextStyle(fontFamily: 'JannaR', color: colorScheme.onSurface),
                    ),
                    subtitle: Text(
                      user['isOnline'] == true ? 'نعم' : 'لا',
                      style: TextStyle(fontFamily: 'JannaR', color: colorScheme.onSurface),
                    ),
                  ),
                  Divider(color: colorScheme.primary.withOpacity(0.2)),
                  // --- Stats ---
                  Text(
                    'النشاط والإحصائيات',
                    style: TextStyle(fontWeight: FontWeight.bold, color: colorScheme.primary, fontFamily: 'JannaR'),
                  ),
                  Divider(color: colorScheme.primary.withOpacity(0.2)),
                  ListTile(
                    leading: Icon(Icons.monetization_on, color: AppColors.coins),
                    title: Text(
                      'الرصيد',
                      style: TextStyle(fontFamily: 'JannaR', color: colorScheme.onSurface),
                    ),
                    subtitle: SelectableText(
                      '${user['coins'] ?? 0} نقطة',
                      style: TextStyle(fontFamily: 'JannaR', color: colorScheme.onSurface),
                    ),
                  ),
                  ListTile(
                    leading: Icon(Icons.calendar_today, color: colorScheme.primary),
                    title: Text(
                      'عدد الأيام المتتالية',
                      style: TextStyle(fontFamily: 'JannaR', color: colorScheme.onSurface),
                    ),
                    subtitle: SelectableText(
                      '${user['consecutiveDays'] ?? 0}',
                      style: TextStyle(fontFamily: 'JannaR', color: colorScheme.onSurface),
                    ),
                  ),
                  Card(
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 8.0),
                      leading: Icon(Icons.shopping_cart, color: colorScheme.primary),
                      title: Text(
                        'عدد الطلبات',
                        style: TextStyle(fontFamily: 'JannaR', color: colorScheme.onSurface),
                      ),
                      subtitle: SelectableText(
                        '${user['ordersCount'] ?? 0}',
                        style: TextStyle(fontFamily: 'JannaR', color: colorScheme.onSurface),
                      ),
                      trailing: IconButton(
                        icon: Icon(Icons.arrow_forward_ios_outlined, color: colorScheme.primary),
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => ReviewOrdersPage(userPhone: user.id, user: user.data() as Map<String, dynamic>?),
                          ),
                        ),
                      ),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => ReviewOrdersPage(userPhone: user.id, user: user.data() as Map<String, dynamic>?),
                        ),
                      ),
                    ),
                  ),
                  ListTile(
                    leading: Icon(Icons.group, color: colorScheme.primary),
                    title: Text(
                      'عدد الدعوات',
                      style: TextStyle(fontFamily: 'JannaR', color: colorScheme.onSurface),
                    ),
                    subtitle: SelectableText(
                      '${user['invitedCount'] ?? 0}',
                      style: TextStyle(fontFamily: 'JannaR', color: colorScheme.onSurface),
                    ),
                  ),
                  Divider(color: colorScheme.primary.withOpacity(0.2)),
                  // --- Invite Info ---
                  Text(
                    'الدعوات',
                    style: TextStyle(fontWeight: FontWeight.bold, color: colorScheme.primary, fontFamily: 'JannaR'),
                  ),
                  Divider(color: colorScheme.primary.withOpacity(0.2)),
                  ListTile(
                    leading: Icon(Icons.code, color: colorScheme.primary),
                    title: Text(
                      'كود الدعوة',
                      style: TextStyle(fontFamily: 'JannaR', color: colorScheme.onSurface),
                    ),
                    subtitle: SelectableText(
                      user['inviteCode'] ?? '-',
                      style: TextStyle(fontFamily: 'JannaR', color: colorScheme.onSurface),
                    ),
                  ),
                  ListTile(
                    leading: Icon(Icons.person_add, color: colorScheme.primary),
                    title: Text(
                      'دعاه بواسطة',
                      style: TextStyle(fontFamily: 'JannaR', color: colorScheme.onSurface),
                    ),
                    subtitle: SelectableText(
                      user['invitedBy'] == '' ? 'لم يتم الدعوة بواسطة أحد' : user['invitedBy'],
                      style: TextStyle(fontFamily: 'JannaR', color: colorScheme.onSurface),
                    ),
                  ),
                  Divider(color: colorScheme.primary.withOpacity(0.2)),
                  // --- Dates ---
                  Text(
                    'تواريخ الحساب',
                    style: TextStyle(fontWeight: FontWeight.bold, color: colorScheme.primary, fontFamily: 'JannaR'),
                  ),
                  Divider(color: colorScheme.primary.withOpacity(0.2)),
                  ListTile(
                    leading: Icon(Icons.date_range, color: colorScheme.primary),
                    title: Text(
                      'تاريخ الإنشاء',
                      style: TextStyle(fontFamily: 'JannaR', color: colorScheme.onSurface),
                    ),
                    subtitle: SelectableText(
                      user['createdAt'] != null ? (user['createdAt'] as Timestamp).toDate().toString().split(' ')[0] : '-',
                      style: TextStyle(fontFamily: 'JannaR', color: colorScheme.onSurface),
                    ),
                  ),
                  ListTile(
                    leading: Icon(Icons.login, color: colorScheme.primary),
                    title: Text(
                      'آخر تسجيل دخول',
                      style: TextStyle(fontFamily: 'JannaR', color: colorScheme.onSurface),
                    ),
                    subtitle: SelectableText(
                      user['lastLoginDate'] != null ? (user['lastLoginDate'] as Timestamp).toDate().toString().split(' ')[0] : '-',
                      style: TextStyle(fontFamily: 'JannaR', color: colorScheme.onSurface),
                    ),
                  ),
                  ListTile(
                    leading: Icon(Icons.access_time, color: colorScheme.primary),
                    title: Text(
                      'آخر ظهور',
                      style: TextStyle(fontFamily: 'JannaR', color: colorScheme.onSurface),
                    ),
                    subtitle: SelectableText(
                      user['lastSeen'] != null ? (user['lastSeen'] as Timestamp).toDate().toString().split(' ')[0] : '-',
                      style: TextStyle(fontFamily: 'JannaR', color: colorScheme.onSurface),
                    ),
                  ),
                  Divider(color: colorScheme.primary.withOpacity(0.2)),
                  // --- Lists ---
                  if (user['favList'] != null && user['favList'] is List && (user['favList'] as List).isNotEmpty)
                    Card(
                      child: ExpansionTile(
                        childrenPadding: const EdgeInsets.all(8.0),
                        leading: Icon(Icons.favorite_border_outlined, color: Colors.pink),
                        title: Text(
                          'المفضلات ${user['favList']?.length ?? 0}',
                          style: TextStyle(fontFamily: 'JannaR', color: colorScheme.onSurface),
                        ),
                        children: <Widget>[
                          FutureBuilder(
                            future: FirebaseFirestore.instance.collection('products').where(FieldPath.documentId, whereIn: user['favList']).get(),
                            builder: (context, asyncSnapshot) {
                              if (asyncSnapshot.connectionState == ConnectionState.waiting) {
                                return CircularProgressIndicator();
                              } else if (asyncSnapshot.hasError) {
                                return Text('Error: ${asyncSnapshot.error}', style: TextStyle(color: colorScheme.error));
                              } else {
                                if (asyncSnapshot.connectionState == ConnectionState.waiting && asyncSnapshot.data == null) {
                                  return Text(
                                    'لا توجد منتجات مفضلة',
                                    style: TextStyle(fontFamily: 'JannaR', color: colorScheme.onSurface),
                                  );
                                }
                                final products = asyncSnapshot.data?.docs ?? [];
                                return Column(
                                  children: [
                                    ...products.map(
                                      (doc) => ListTile(
                                        trailing: Icon(Icons.favorite, color: Colors.pink),

                                        leading: CachedNetworkImage(imageUrl: (doc['imageUrl'] ?? ''), width: 40, height: 40, fit: BoxFit.cover),
                                        title: SelectableText(
                                          doc['name'],
                                          style: TextStyle(fontFamily: 'JannaR', color: colorScheme.onSurface),
                                        ),
                                      ),
                                    ),
                                  ],
                                );
                              }
                            },
                          ),
                        ],
                      ),
                    ),

                  if (user['cartList'] != null && user['cartList'] is List && (user['cartList'] as List).isNotEmpty)
                    Card(
                      child: ExpansionTile(
                        childrenPadding: const EdgeInsets.all(8.0),
                        leading: Icon(Icons.shopping_cart, color: Colors.blue),
                        title: Text(
                          'عربة الشراء ${user['cartList']?.length ?? 0}',
                          style: TextStyle(fontFamily: 'JannaR', color: colorScheme.onSurface),
                        ),
                        children: <Widget>[
                          FutureBuilder(
                            future: (user['cartList'] != null && (user['cartList'] as List).isNotEmpty)
                                ? FirebaseFirestore.instance.collection('products').where(FieldPath.documentId, whereIn: (user['cartList'] as List).map((item) => item['productId']).toList()).get()
                                : Future.value(null),
                            builder: (context, asyncSnapshot) {
                              if (asyncSnapshot.connectionState == ConnectionState.waiting) {
                                return CircularProgressIndicator();
                              } else if (asyncSnapshot.hasError) {
                                Constarcts.myLoggingINS({'error': asyncSnapshot.error});
                                return Text('Error: ${asyncSnapshot.error}', style: TextStyle(color: colorScheme.error));
                              } else {
                                if (asyncSnapshot.data == null || (asyncSnapshot.data?.docs ?? []).isEmpty) {
                                  return Text(
                                    'لا توجد منتجات في عربة الشراء',
                                    style: TextStyle(fontFamily: 'JannaR', color: colorScheme.onSurface),
                                  );
                                }
                                final products = asyncSnapshot.data!.docs;
                                final cartList = user['cartList'] as List;
                                return Column(
                                  children: products.map<Widget>((doc) {
                                    final cartItem = cartList.firstWhere((item) => item['productId'] == doc.id, orElse: () => null);
                                    final qty = cartItem != null ? cartItem['qty'] ?? 1 : 1;
                                    return ListTile(
                                      leading: CachedNetworkImage(imageUrl: (doc['imageUrl'] ?? ''), width: 40, height: 40, fit: BoxFit.cover),
                                      title: SelectableText(
                                        doc['name'],
                                        style: TextStyle(fontFamily: 'JannaR', color: colorScheme.onSurface),
                                      ),
                                      subtitle: Text(
                                        'الكمية: $qty',
                                        style: TextStyle(fontFamily: 'JannaR', color: colorScheme.onSurface),
                                      ),
                                    );
                                  }).toList(),
                                );
                              }
                            },
                          ),
                        ],
                      ),
                    ),

                  if (user['invitedUsers'] != null && user['invitedUsers'] is List && (user['invitedUsers'] as List).isNotEmpty)
                    Card(
                      child: ExpansionTile(
                        childrenPadding: const EdgeInsets.all(8.0),
                        leading: Icon(Icons.group_add, color: colorScheme.primary),
                        title: Text(
                          'المستخدمون المدعوون${(user['invitedUsers'] as List).isNotEmpty ? (user['invitedUsers']).length.toString() : ''}',
                          style: TextStyle(fontFamily: 'JannaR', color: colorScheme.onSurface),
                        ),
                        children: [
                          ...((user['invitedUsers'] as List)
                              .map<Widget>(
                                (invitedUser) => ListTile(
                                  dense: true,
                                  leading: Icon(Icons.person, color: colorScheme.primary),
                                  title: SelectableText(
                                    invitedUser.toString(),
                                    textDirection: TextDirection.ltr,
                                    style: TextStyle(fontFamily: 'JannaR', color: colorScheme.onSurface),
                                  ),
                                ),
                              )
                              .toList()),
                        ],
                      ),
                    ),
                  if (user['claimedDays'] != null && user['claimedDays'] is Map && (user['claimedDays'] as Map).isNotEmpty)
                    Card(
                      child: ExpansionTile(
                        childrenPadding: const EdgeInsets.all(8.0),
                        leading: Icon(Icons.calendar_view_day, color: colorScheme.primary),
                        title: Text(
                          'أيام المكافآت المستلمة',
                          style: TextStyle(fontFamily: 'JannaR', color: colorScheme.onSurface),
                        ),
                        children: [
                          ...(user['claimedDays'] as Map).entries.map(
                            (e) => Text(
                              ("${e.key}: ${e.value ? '✔' : '✗'}"),
                              style: TextStyle(fontFamily: 'JannaR', color: colorScheme.onSurface),
                            ),
                          ),
                        ],
                      ),
                    ),

                  // --- Views Preview ---
                  if ((user.data() as Map<String, dynamic>?)?.containsKey('views') == true && user['views'] != null && user['views'] is Map && (user['views'] as Map).isNotEmpty)
                    Card(
                      child: ExpansionTile(
                        childrenPadding: const EdgeInsets.all(8.0),
                        leading: Icon(Icons.remove_red_eye, color: colorScheme.primary),
                        title: Text(
                          'المنتجات التي شاهدها (${(user['views'] as Map).length})',
                          style: TextStyle(fontFamily: 'JannaR', color: colorScheme.onSurface),
                        ),
                        children: [
                          ...((user['views'] as Map).entries.map((entry) {
                            final v = entry.value as Map;
                            final name = v['name']?.toString() ?? entry.key;
                            final count = v['count'] ?? 1;
                            final lastViewed = v['lastViewed'] is Timestamp ? (v['lastViewed'] as Timestamp).toDate().toString().substring(0, 16) : '-';
                            final gameId = v['gameId']?.toString() ?? '-';
                            return ListTile(
                              onTap: () {
                                Navigator.push(context, MaterialPageRoute(builder: (context) => ProductDetailsScreen(productId: entry.key)));
                                if (gameId != '-' && gameId != 'unknown') {}
                              },
                              leading: Icon(Icons.remove_red_eye, color: colorScheme.primary),
                              title: Text(
                                name,
                                style: TextStyle(fontFamily: 'JannaR', color: colorScheme.onSurface),
                              ),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'عدد المشاهدات: $count',
                                    style: TextStyle(fontFamily: 'JannaR', color: colorScheme.onSurface),
                                  ),
                                  Text(
                                    'آخر مشاهدة: $lastViewed',
                                    style: TextStyle(fontFamily: 'JannaR', color: colorScheme.onSurface),
                                  ),
                                  if (gameId != '-' && gameId != 'unknown')
                                    Text(
                                      'Game ID: $gameId',
                                      style: TextStyle(fontFamily: 'JannaR', color: colorScheme.onSurface.withOpacity(0.7), fontSize: 13),
                                    ),
                                ],
                              ),
                            );
                          })).toList(),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(
                  'إغلاق',
                  style: TextStyle(fontFamily: 'JannaR', color: colorScheme.primary),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
