import 'dart:convert';
import 'dart:io';
import 'package:csv/csv.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../models/user_model.dart';

/// Exports CRM customers list to an Excel-compatible UTF-8 BOM CSV file.
class CsvExportService {
  static Future<String> exportCustomers(List<UserModel> customers) async {
    final rows = <List<dynamic>>[
      [
        'الاسم / Name',
        'رقم الجوال / Phone',
        'البريد الإلكتروني / Email',
        'عدد الطلبات / Orders',
        'إجمالي المشتريات (SAR) / Total Spent',
        'تاريخ التسجيل / Joined',
      ],
      ...customers.map(
        (u) => [
          u.name,
          u.phone,
          u.email,
          u.orderCount,
          u.totalSpent.toStringAsFixed(2),
          u.createdAt.toIso8601String(),
        ],
      ),
    ];

    final csvString = const ListToCsvConverter().convert(rows);
    // Add UTF-8 BOM so Microsoft Excel displays Arabic text correctly.
    final bytes = <int>[0xEF, 0xBB, 0xBF, ...utf8.encode(csvString)];

    final dir = await getTemporaryDirectory();
    final file = File(
      '${dir.path}/sunnah_al_arak_customers_${DateTime.now().millisecondsSinceEpoch}.csv',
    );
    await file.writeAsBytes(bytes, flush: true);

    await Share.shareXFiles(
      [XFile(file.path, mimeType: 'text/csv')],
      subject: 'Sunnah Al-Arak Customers CRM Export',
    );
    return file.path;
  }
}
