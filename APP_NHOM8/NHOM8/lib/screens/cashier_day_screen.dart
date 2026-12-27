// TN-01 Lich trong ngay (thu ngan).
// ignore_for_file: unused_import
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../api_view.dart';
import '../app_widgets.dart';
import '../formatters.dart';
import '../models/appointment_model.dart';
import '../services/api_client.dart';
import '../services/cashier_service.dart';
import '../services/session.dart';
import 'cashier_invoice_screen.dart';
import 'cashier_payment_screen.dart';

class CashierDayScreen extends StatefulWidget {
  const CashierDayScreen({super.key});

  @override
  State<CashierDayScreen> createState() => _CashierDayScreenState();
}

class _CashierDayScreenState extends State<CashierDayScreen> {
  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            ScreenHeader('Lịch trong ngày', showLogout: true),
            Expanded(child: Center(child: Text('Màn này chưa làm'))),
          ],
        ),
      ),
    );
  }
}
