// QL-02 Them / sua dich vu.
// ignore_for_file: unused_import
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../api_view.dart';
import '../app_widgets.dart';
import '../formatters.dart';
import '../models/service_model.dart';
import '../services/api_client.dart';
import '../services/service_service.dart';

class ServiceFormScreen extends StatefulWidget {
  const ServiceFormScreen({super.key, this.service});

  /// null = them moi.
  final ServiceModel? service;

  @override
  State<ServiceFormScreen> createState() => _ServiceFormScreenState();
}

class _ServiceFormScreenState extends State<ServiceFormScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            ScreenHeader(
              widget.service == null ? 'Thêm dịch vụ' : 'Sửa dịch vụ',
              showBack: true,
            ),
            const Expanded(child: Center(child: Text('Màn này chưa làm'))),
          ],
        ),
      ),
    );
  }
}
