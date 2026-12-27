// TN-04 Doanh thu theo ngay.
// ignore_for_file: unused_import
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../api_view.dart';
import '../app_widgets.dart';
import '../formatters.dart';
import '../models/invoice_model.dart';
import '../models/revenue_model.dart';
import '../services/api_client.dart';
import '../services/cashier_service.dart';
import 'cashier_invoice_screen.dart';

class CashierRevenueScreen extends StatefulWidget {
  const CashierRevenueScreen({super.key});

  @override
  State<CashierRevenueScreen> createState() => _CashierRevenueScreenState();
}

class _CashierRevenueScreenState extends State<CashierRevenueScreen> {
  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            ScreenHeader('Doanh thu'),
            Expanded(child: Center(child: Text('Màn này chưa làm'))),
          ],
        ),
      ),
    );
  }
}
