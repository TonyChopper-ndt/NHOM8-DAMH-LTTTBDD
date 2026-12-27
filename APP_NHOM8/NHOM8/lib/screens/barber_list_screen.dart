// Khach xem tho; bam de dat lich voi tho do.
// Khong hien so dien thoai cua tho vi do cung la tai khoan dang nhap.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../api_view.dart';
import '../app_theme.dart';
import '../app_widgets.dart';
import '../models/barber_model.dart';
import '../services/barber_service.dart';
import 'booking_screen.dart';

class BarberListScreen extends StatefulWidget {
  const BarberListScreen({super.key});

  @override
  State<BarberListScreen> createState() => _BarberListScreenState();
}

class _BarberListScreenState extends State<BarberListScreen> {
  final BarberService _service = BarberService();
  int _reload = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            ScreenHeader(
              'Thợ cắt tóc',
              showBack: true,
              onReload: () => setState(() => _reload++),
            ),
            Expanded(
              child: ApiView<List<Barber>>(
                reloadKey: _reload,
                load: () => _service.getBarbers(),
                isEmpty: (data) => data.isEmpty,
                emptyText: 'Chưa có thợ nào',
                builder: (context, data) => ListView.builder(
                  padding: const EdgeInsets.only(top: 4, bottom: 16),
                  itemCount: data.length,
                  itemBuilder: (context, i) => _card(data[i]),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _card(Barber b) {
    final givenName = b.fullName.trim().split(' ').last;
    return AppCard(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute<void>(builder: (_) => BookingScreen(barberId: b.id)),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 24,
            backgroundColor: AppColors.primarySoft,
            child: Text(
              givenName.isEmpty ? '?' : givenName.substring(0, 1).toUpperCase(),
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w900,
                color: AppColors.cobalt,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              b.fullName,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
            ),
          ),
          const Text(
            'Đặt lịch',
            style: TextStyle(
              fontWeight: FontWeight.w800,
              color: AppColors.cobalt,
            ),
          ),
          const Icon(Icons.chevron_right, color: AppColors.cobalt),
        ],
      ),
    );
  }
}
