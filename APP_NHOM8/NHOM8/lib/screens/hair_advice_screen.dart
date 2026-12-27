// Tu van kieu toc bang AI.
// ignore_for_file: unused_import
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../api_view.dart';
import '../app_widgets.dart';
import '../formatters.dart';

class HairAdviceScreen extends StatefulWidget {
  const HairAdviceScreen({super.key});

  @override
  State<HairAdviceScreen> createState() => _HairAdviceScreenState();
}

class _HairAdviceScreenState extends State<HairAdviceScreen> {
  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            ScreenHeader('Tư vấn AI'),
            Expanded(child: Center(child: Text('Màn này chưa làm'))),
          ],
        ),
      ),
    );
  }
}
