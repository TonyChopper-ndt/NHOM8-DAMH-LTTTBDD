// Thu mau toc tren anh.
// ignore_for_file: unused_import
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../api_view.dart';
import '../app_widgets.dart';
import '../formatters.dart';

class HairColorScreen extends StatefulWidget {
  const HairColorScreen({super.key});

  @override
  State<HairColorScreen> createState() => _HairColorScreenState();
}

class _HairColorScreenState extends State<HairColorScreen> {
  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            ScreenHeader('Thử màu tóc', showBack: true),
            Expanded(child: Center(child: Text('Màn này chưa làm'))),
          ],
        ),
      ),
    );
  }
}
