// Khach xem tho.
// ignore_for_file: unused_import
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../api_view.dart';
import '../app_widgets.dart';
import '../formatters.dart';

class BarberListScreen extends StatefulWidget {
  const BarberListScreen({super.key});

  @override
  State<BarberListScreen> createState() => _BarberListScreenState();
}

class _BarberListScreenState extends State<BarberListScreen> {
  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            ScreenHeader('Thợ cắt tóc', showBack: true),
            Expanded(child: Center(child: Text('Màn này chưa làm'))),
          ],
        ),
      ),
    );
  }
}
