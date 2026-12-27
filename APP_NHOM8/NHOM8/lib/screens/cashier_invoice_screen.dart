// TN-03 Hoa don.
// ignore_for_file: unused_import
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../api_view.dart';
import '../app_widgets.dart';
import '../formatters.dart';
import '../models/invoice_model.dart';
import '../services/api_client.dart';
import '../services/cashier_service.dart';

class CashierInvoiceScreen extends StatefulWidget {
  const CashierInvoiceScreen({
    super.key,
    required this.paymentId,
    this.fromRevenue = false,
  });

  final int paymentId;

  /// true khi mo tu man Doanh thu (an nut "Ve lich trong ngay").
  final bool fromRevenue;

  @override
  State<CashierInvoiceScreen> createState() => _CashierInvoiceScreenState();
}

class _CashierInvoiceScreenState extends State<CashierInvoiceScreen> {
  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            ScreenHeader('Hóa đơn', showBack: true),
            Expanded(child: Center(child: Text('Màn này chưa làm'))),
          ],
        ),
      ),
    );
  }
}
