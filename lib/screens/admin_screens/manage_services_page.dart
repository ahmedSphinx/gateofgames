import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:gateofgames/global/app_colors.dart';
import 'package:gateofgames/screens/admin_screens/manage_services_plans.dart';
import 'package:gateofgames/screens/admin_screens/service_edit_page.dart';
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';

class ManageServicesPage extends StatefulWidget {
  const ManageServicesPage({super.key});

  @override
  State<ManageServicesPage> createState() => _ManageServicesPageState();
}

class _ManageServicesPageState extends State<ManageServicesPage> {
  @override
  Widget build(BuildContext context) {
    return MediaQuery(
      data: MediaQuery.of(context).copyWith(textScaleFactor: .9),
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: AppColors.primary,
          centerTitle: true,
          title: Text(
            'إدارة الخدمات',
            style: TextStyle(color: Colors.white, fontFamily: 'JannaR', fontWeight: FontWeight.bold, fontSize: 20),
          ),
        ),
        body: StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance.collection('services').snapshots(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              return const Center(
                child: Text('حدث خطأ في تحميل البيانات', style: TextStyle(fontFamily: 'JannaR')),
              );
            }
            final services = snapshot.data?.docs ?? [];
            return ListView.builder(
              itemCount: services.length,
              padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 10),
              itemBuilder: (context, index) {
                final service = services[index].data() as Map<String, dynamic>;
                final serviceId = services[index].id;
                return Card(
                  elevation: 6,
                  color: Theme.of(context).colorScheme.surface,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                  margin: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 14),
                    child: Row(
                      children: [
                        service['imageUrl'] != null
                            ? ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: CachedNetworkImage(
                                  imageUrl: service['imageUrl'],
                                  width: 56,
                                  height: 56,
                                  fit: BoxFit.cover,
                                  placeholder: (context, url) => Container(
                                    width: 56,
                                    height: 56,
                                    color: Colors.grey[200],
                                    child: const Center(child: CircularProgressIndicator()),
                                  ),
                                  errorWidget: (context, url, error) => Container(
                                    width: 56,
                                    height: 56,
                                    color: Colors.grey[200],
                                    child: Icon(Icons.error, color: Colors.red, size: 32),
                                  ),
                                ),
                              )
                            : Container(
                                width: 56,
                                height: 56,
                                decoration: BoxDecoration(color: AppColors.primary.withOpacity(0.08), borderRadius: BorderRadius.circular(12)),
                                child: Icon(Icons.miscellaneous_services, color: AppColors.primary, size: 32),
                              ),
                        const SizedBox(width: 18),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                service['name'] ?? 'بدون اسم',
                                style: TextStyle(fontFamily: 'JannaR', fontWeight: FontWeight.bold, fontSize: 18, color: Theme.of(context).textTheme.titleLarge?.color),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                service['description'] ?? '',
                                style: TextStyle(fontFamily: 'JannaR', fontSize: 15, color: Theme.of(context).textTheme.bodyMedium?.color),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              if (service['categories'] != null && service['categories'] is List)
                                Padding(
                                  padding: const EdgeInsets.only(top: 4.0),
                                  child: ExpansionTile(
                                    
                                    title: Text(
                                      'التصنيفات',
                                      style: TextStyle(fontFamily: 'JannaR', fontWeight: FontWeight.bold, fontSize: 15, color: AppColors.primary),
                                    ),
                                    children: [
                                      Wrap(
                                        spacing: 6,
                                        children: List<Widget>.from(
                                          (service['categories'] as List).map(
                                            (cat) => Chip(
                                              color: MaterialStateProperty.all<Color>(Theme.of(context).colorScheme.primary),
                                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                              labelPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                              labelStyle: TextStyle(fontFamily: 'JannaR', color: Colors.white, fontSize: 14),
                                              label: Text(
                                                cat,
                                                style: TextStyle(fontFamily: 'JannaR', color: Colors.white, fontSize: 14),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                        Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                PopupMenuButton<int>(
                                  itemBuilder: (context) => [
                                    PopupMenuItem(
                                      value: 0,
                                      child: Row(
                                        children: [
                                          Icon(Icons.edit, color: Colors.blue),
                                          const SizedBox(width: 8),
                                          Text('تعديل', style: TextStyle(fontFamily: 'JannaR')),
                                        ],
                                      ),
                                    ),
                                    PopupMenuItem(
                                      value: 1,
                                      child: Row(
                                        children: [
                                          Icon(Icons.delete, color: Colors.red),
                                          const SizedBox(width: 8),
                                          Text('حذف', style: TextStyle(fontFamily: 'JannaR')),
                                        ],
                                      ),
                                    ),
                                    PopupMenuItem(
                                      value: 2,
                                      child: Row(
                                        children: [
                                          Icon(Icons.list, color: Colors.green),
                                          const SizedBox(width: 8),
                                          Text('إدارة الخطط', style: TextStyle(fontFamily: 'JannaR')),
                                        ],
                                      ),
                                    ),
                                  ],
                                  onSelected: (value) {
                                    if (value == 0) {
                                      _navigateToServiceEdit(context, serviceId, service);
                                    } else if (value == 1) {
                                      _deleteService(serviceId);
                                    } else if (value == 2) {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) => ManageServiceProductsPage(serviceId: serviceId, serviceName: service['name']),
                                        ),
                                      );
                                    }
                                  },
                                  child: Icon(Icons.more_vert, color: Theme.of(context).iconTheme.color),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          },
        ),
        floatingActionButton: FloatingActionButton(backgroundColor: AppColors.primary, child: const Icon(Icons.add), onPressed: () => _navigateToServiceEdit(context, null, null)),
      ),
    );
  }

  void _navigateToServiceEdit(BuildContext context, String? serviceId, Map<String, dynamic>? service) async {
    // Navigate to ServiceEditPage and refresh on return
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ServiceEditPage(serviceId: serviceId, service: service),
      ),
    );
    setState(() {}); // Refresh after returning
  }

  void _deleteService(String serviceId) async {
    await FirebaseFirestore.instance.collection('services').doc(serviceId).delete();
  }
}
