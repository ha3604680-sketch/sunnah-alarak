import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/constants/app_colors.dart';
import '../core/localization/app_localizations.dart';
import '../core/providers/app_providers.dart';
import '../core/utils/currency_utils.dart';
import '../services/csv_export_service.dart';
import '../services/firebase_service.dart';

/// CRM customers table with UTF-8 Excel/CSV export + Bulk Marketing Broadcast
/// (Push Notification + Email Broadcast via Cloud Function).
class AdminCrmTab extends ConsumerStatefulWidget {
  const AdminCrmTab({super.key});

  @override
  ConsumerState<AdminCrmTab> createState() => _AdminCrmTabState();
}

class _AdminCrmTabState extends ConsumerState<AdminCrmTab> {
  final _titleCtrl = TextEditingController();
  final _bodyCtrl = TextEditingController();
  final _imageCtrl = TextEditingController();
  bool _sending = false;

  @override
  void dispose() {
    _titleCtrl.dispose();
    _bodyCtrl.dispose();
    _imageCtrl.dispose();
    super.dispose();
  }

  Future<void> _sendBroadcast() async {
    final loc = AppLocalizations.of(context);
    if (_titleCtrl.text.trim().isEmpty || _bodyCtrl.text.trim().isEmpty) return;

    setState(() => _sending = true);
    try {
      await ref.read(firestoreServiceProvider).sendBroadcast(
            title: _titleCtrl.text.trim(),
            body: _bodyCtrl.text.trim(),
            imageUrl: _imageCtrl.text.trim(),
          );
      if (!mounted) return;
      _titleCtrl.clear();
      _bodyCtrl.clear();
      _imageCtrl.clear();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppColors.success,
          content: Text(
            FirebaseService.isInitialized
                ? (loc.isArabic
                    ? 'تم إرسال الحملة لجميع المستخدمين (Push + Email)'
                    : 'Broadcast sent to all users (Push + Email)')
                : (loc.isArabic
                    ? 'وضع المعاينة: تم التحقق من نموذج الحملة بنجاح'
                    : 'Preview Mode: Broadcast payload validated'),
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppColors.error,
          content: Text(e.toString()),
        ),
      );
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final isArabic = loc.isArabic;
    final customersAsync = ref.watch(adminCustomersProvider);

    return ListView(
      padding: const EdgeInsets.all(14),
      children: [
        // Marketing Broadcast Tool
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    const Icon(Icons.campaign_rounded, color: AppColors.accent),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        isArabic
                            ? 'إرسال عرض جماعي (إشعار فوري + بريد إلكتروني)'
                            : 'Bulk Broadcast (Push + Email)',
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _titleCtrl,
                  decoration: InputDecoration(
                    labelText: isArabic ? 'عنوان العرض' : 'Campaign Title',
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _bodyCtrl,
                  maxLines: 3,
                  decoration: InputDecoration(
                    labelText: isArabic ? 'نص الرسالة' : 'Message Body',
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _imageCtrl,
                  decoration: InputDecoration(
                    labelText: isArabic
                        ? 'رابط صورة اختياري'
                        : 'Optional Image URL',
                  ),
                ),
                const SizedBox(height: 12),
                ElevatedButton.icon(
                  onPressed: _sending ? null : _sendBroadcast,
                  icon: _sending
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.send_rounded),
                  label: Text(loc.tr('send_broadcast')),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        // Customers Table + CSV Export
        customersAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Text(e.toString()),
          data: (customers) => Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${isArabic ? 'العملاء المسجلون' : 'Registered Customers'} (${customers.length})',
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          color: AppColors.primary,
                        ),
                      ),
                      OutlinedButton.icon(
                        onPressed: customers.isEmpty
                            ? null
                            : () => CsvExportService.exportCustomers(customers),
                        icon: const Icon(Icons.download_rounded, size: 17),
                        label: Text(loc.tr('export_csv')),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: DataTable(
                      columns: [
                        DataColumn(label: Text(loc.tr('name_label'))),
                        DataColumn(label: Text(loc.tr('phone_label'))),
                        DataColumn(label: Text(loc.tr('email_label'))),
                        DataColumn(
                          label: Text(isArabic ? 'الطلبات' : 'Orders'),
                        ),
                        DataColumn(
                          label: Text(isArabic ? 'المشتريات' : 'Spent'),
                        ),
                      ],
                      rows: customers
                          .map(
                            (c) => DataRow(
                              cells: [
                                DataCell(Text(c.name)),
                                DataCell(Text(c.phone)),
                                DataCell(Text(c.email)),
                                DataCell(Text('${c.orderCount}')),
                                DataCell(
                                  Text(
                                    CurrencyUtils.formatSar(
                                      c.totalSpent,
                                      isArabic: isArabic,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          )
                          .toList(),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
