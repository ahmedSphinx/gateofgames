import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:gateofgames/global/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:gateofgames/screens/admin_screens/plan_edit_page.dart';

class ManageServiceProductsPage extends StatefulWidget {
  final String serviceId;
  final String serviceName;
  const ManageServiceProductsPage({super.key, required this.serviceId, required this.serviceName});

  @override
  State<ManageServiceProductsPage> createState() => _ManageServiceProductsPageState();
}

class _ManageServiceProductsPageState extends State<ManageServiceProductsPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(65),
        child: AppBar(
          automaticallyImplyLeading: true,
          flexibleSpace: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [AppColors.primary, Colors.deepPurple.shade700], begin: Alignment.topLeft, end: Alignment.bottomRight),
            ),
          ),
          backgroundColor: Colors.transparent,
          elevation: 4,
          title: Row(
            children: [
              Icon(Icons.list_alt, color: Colors.white, size: 28),
              const SizedBox(width: 10),
              Text(
                'خطط ${widget.serviceName}',
                style: const TextStyle(color: Colors.white, fontFamily: 'JannaR', fontWeight: FontWeight.bold, fontSize: 20),
              ),
            ],
          ),
        ),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('products').where('serviceId', isEqualTo: widget.serviceId).snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return const Center(
              child: Text('حدث خطأ في تحميل الخطط', style: TextStyle(fontFamily: 'JannaR')),
            );
          }
          final plans = snapshot.data?.docs ?? [];
          if (plans.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.info_outline, color: Colors.grey, size: 48),
                  const SizedBox(height: 12),
                  Text(
                    'لا توجد خطط لهذه الخدمة بعد',
                    style: TextStyle(fontFamily: 'JannaR', fontSize: 18, color: Colors.black54),
                  ),
                ],
              ),
            );
          }
          return ListView.separated(
            itemCount: plans.length,
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 10),
            separatorBuilder: (context, idx) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final plan = plans[index].data() as Map<String, dynamic>;
              final planId = plans[index].id;
              final bool hasOffer = plan['offerOn'] == true && plan['offerPrice'] != null && plan['offerPrice'] > 0;
              return Card(
                elevation: 6,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 6),
                child: InkWell(
                  borderRadius: BorderRadius.circular(18),
                  onTap: () => _navigateToPlanEdit(context, planId, plan),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 14),
                    child: Row(
                      children: [
                        plan['imageUrl'] != null && plan['imageUrl'].toString().isNotEmpty
                            ? ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: Image.network(plan['imageUrl'], width: 56, height: 56, fit: BoxFit.cover),
                              )
                            : Container(
                                width: 56,
                                height: 56,
                                decoration: BoxDecoration(color: AppColors.primary.withOpacity(0.08), borderRadius: BorderRadius.circular(12)),
                                child: Icon(Icons.star, color: AppColors.primary, size: 32),
                              ),
                        const SizedBox(width: 18),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                plan['name'] ?? 'بدون اسم',
                                style: const TextStyle(fontFamily: 'JannaR', fontWeight: FontWeight.bold, fontSize: 18, color: Colors.black),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                plan['description'] ?? '',
                                style: const TextStyle(fontFamily: 'JannaR', fontSize: 15, color: Colors.black54),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              if (plan['category'] != null)
                                Padding(
                                  padding: const EdgeInsets.only(top: 4.0),
                                  child: Chip(
                                    label: Text(plan['category'].toString(), style: const TextStyle(fontFamily: 'JannaR', fontSize: 13)),
                                    backgroundColor: Colors.deepPurple.shade50,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            if (hasOffer)
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    '${plan['price'] ?? ''}',
                                    style: const TextStyle(fontSize: 15, color: Colors.red, fontFamily: 'JannaR', decoration: TextDecoration.lineThrough),
                                  ),
                                  Text(
                                    '${plan['offerPrice']} جنيه',
                                    style: TextStyle(fontSize: 18, color: Colors.green[800], fontFamily: 'JannaR', fontWeight: FontWeight.bold),
                                  ),
                                ],
                              )
                            else
                              Text(
                                '${plan['price'] ?? ''} جنيه',
                                style: const TextStyle(fontSize: 18, color: Colors.deepPurple, fontFamily: 'JannaR', fontWeight: FontWeight.bold),
                              ),
                            const SizedBox(height: 8),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.edit, color: Colors.blue),
                                  tooltip: 'تعديل',
                                  onPressed: () => _navigateToPlanEdit(context, planId, plan),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete, color: Colors.red),
                                  tooltip: 'حذف',
                                  onPressed: () => _deletePlan(planId),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(backgroundColor: AppColors.primary, onPressed: () => _navigateToPlanEdit(context, null, null), tooltip: 'إضافة خطة جديدة', child: const Icon(Icons.add)),
    );
  }

  Future<void> _navigateToPlanEdit(BuildContext context, String? planId, Map<String, dynamic>? plan) async {
    final serviceDoc = await FirebaseFirestore.instance.collection('services').doc(widget.serviceId).get();
    final categories = (serviceDoc.data()?['categories'] as List<dynamic>? ?? []).map((e) => e.toString()).toList();
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PlanEditPage(planId: planId, plan: plan, serviceId: widget.serviceId, categories: categories),
      ),
    );
    setState(() {}); // Refresh after returning
  }

  void _deletePlan(String planId) async {
    await FirebaseFirestore.instance.collection('products').doc(planId).delete();
  }
}
