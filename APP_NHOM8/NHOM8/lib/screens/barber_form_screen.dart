// QL-04 Them / sua tho.
// ignore_for_file: unused_import
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../api_view.dart';
import '../app_widgets.dart';
import '../formatters.dart';
import '../models/barber_model.dart';
import '../services/api_client.dart';
import '../services/barber_service.dart';

class BarberFormScreen extends StatefulWidget {
  const BarberFormScreen({super.key, this.barber});

  /// null = them moi.
  final Barber? barber;

  @override
  State<BarberFormScreen> createState() => _BarberFormScreenState();
}

class _BarberFormScreenState extends State<BarberFormScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            ScreenHeader(
              widget.barber == null ? 'Thêm thợ' : 'Sửa thợ',
              showBack: true,
            ),
            const Expanded(child: Center(child: Text('Màn này chưa làm'))),
          ],
        ),
      ),
    );
  }
}
