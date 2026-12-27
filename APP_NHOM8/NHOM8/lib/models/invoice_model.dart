// Hoa don.
class Invoice {
  const Invoice({
    required this.id,
    required this.invoiceNo,
    required this.paidAt,
    required this.amount,
    required this.customerName,
    required this.barberName,
    required this.serviceName,
    required this.cashierName,
  });

  final int id;
  final String invoiceNo;
  final DateTime paidAt;
  final int amount; // dong
  final String customerName;
  final String barberName;
  final String serviceName;
  final String cashierName;

  factory Invoice.fromJson(Map<String, dynamic> json) => Invoice(
    id: (json['id'] as num).toInt(),
    invoiceNo: json['invoiceNo'] as String,
    paidAt: DateTime.parse(json['paidAt'] as String),
    amount: (json['amount'] as num).toInt(),
    customerName: json['customerName'] as String,
    barberName: json['barberName'] as String,
    serviceName: json['serviceName'] as String,
    cashierName: json['cashierName'] as String,
  );
}
