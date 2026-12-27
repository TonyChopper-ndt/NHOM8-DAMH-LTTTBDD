// TN-02 Tinh tien.
// ignore_for_file: unused_import
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../api_view.dart';
import '../app_widgets.dart';
import '../formatters.dart';
import '../models/appointment_model.dart';
import '../models/invoice_model.dart';
import '../services/api_client.dart';
import '../services/cashier_service.dart';
import '../services/session.dart';
import 'cashier_invoice_screen.dart';

class CashierPaymentScreen extends StatefulWidget {
  const CashierPaymentScreen({super.key, required this.appointment});

  final Appointment appointment;

  @override
  State<CashierPaymentScreen> createState() => _CashierPaymentScreenState();
}

class _CashierPaymentScreenState extends State<CashierPaymentScreen> {
  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            ScreenHeader('Tính tiền', showBack: true),
            Expanded(child: Center(child: Text('Màn này chưa làm'))),
          ],
        ),
      ),
    );
  }
}
