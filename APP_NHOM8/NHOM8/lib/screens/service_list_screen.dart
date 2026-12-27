// Khach xem dich vu: ten, gia, thoi luong; bam de dat lich.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../api_view.dart';
import '../app_theme.dart';
import '../app_widgets.dart';
import '../formatters.dart';
import '../models/service_model.dart';
import '../services/service_service.dart';
import 'booking_screen.dart';

class ServiceListScreen extends StatefulWidget {
  const ServiceListScreen({super.key});

  @override
  State<ServiceListScreen> createState() => _ServiceListScreenState();
}

class _ServiceListScreenState extends State<ServiceListScreen> {
  final ServiceService _service = ServiceService();
  int _reload = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            ScreenHeader(
              'Dịch vụ',
              showBack: true,
              onReload: () => setState(() => _reload++),
            ),
            Expanded(
              child: ApiView<List<ServiceModel>>(
                reloadKey: _reload,
                load: () => _service.getServices(),
                isEmpty: (data) => data.isEmpty,
                emptyText: 'Chưa có dịch vụ nào',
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

  Widget _card(ServiceModel s) {
    return AppCard(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute<void>(
          builder: (_) => BookingScreen(serviceId: s.id),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            s.name,
            style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800),
          ),
          if (s.description != null && s.description!.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              s.description!,
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.textSecondary,
              ),
            ),
          ],
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Text(
                  '${s.durationMinutes} phút · bấm để đặt',
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: AppColors.textMuted,
                  ),
                ),
              ),
              Text(
                formatMoney(s.price),
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                  color: AppColors.cobalt,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
