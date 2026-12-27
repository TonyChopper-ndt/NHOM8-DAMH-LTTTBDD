// QL-03 Danh sach tho.
// ignore_for_file: unused_import
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../api_view.dart';
import '../app_widgets.dart';
import '../formatters.dart';
import '../models/barber_model.dart';
import '../services/api_client.dart';
import '../services/barber_service.dart';
import 'barber_form_screen.dart';

class BarberManageScreen extends StatefulWidget {
  const BarberManageScreen({super.key});

  @override
  State<BarberManageScreen> createState() => _BarberManageScreenState();
}

class _BarberManageScreenState extends State<BarberManageScreen> {
  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            ScreenHeader('Thợ cắt tóc'),
            Expanded(child: Center(child: Text('Màn này chưa làm'))),
          ],
        ),
      ),
    );
  }
}
