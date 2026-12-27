// Doanh thu mot ngay.
import 'invoice_model.dart';

class Revenue {
  const Revenue({
    required this.date,
    required this.total,
    required this.count,
    required this.invoices,
  });

  final DateTime date;
  final int total; // dong
  final int count;
  final List<Invoice> invoices;

  factory Revenue.fromJson(Map<String, dynamic> json) => Revenue(
    date: DateTime.parse(json['date'] as String),
    total: (json['total'] as num).toInt(),
    count: (json['count'] as num).toInt(),
    invoices: (json['invoices'] as List)
        .map((e) => Invoice.fromJson(e as Map<String, dynamic>))
        .toList(),
  );
}
