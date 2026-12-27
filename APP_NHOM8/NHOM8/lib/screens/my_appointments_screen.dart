// Lich hen cua khach: xem va huy lich con "Da dat".
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../api_view.dart';
import '../app_theme.dart';
import '../app_widgets.dart';
import '../formatters.dart';
import '../models/appointment_model.dart';
import '../services/api_client.dart';
import '../services/appointment_service.dart';
import '../services/session.dart';

class MyAppointmentsScreen extends StatefulWidget {
  const MyAppointmentsScreen({super.key});

  @override
  State<MyAppointmentsScreen> createState() => _MyAppointmentsScreenState();
}

class _MyAppointmentsScreenState extends State<MyAppointmentsScreen> {
  final AppointmentService _service = AppointmentService();
  int _reload = 0;

  Future<void> _cancel(Appointment a) async {
    final agreed = await confirmDialog(
      context,
      'Hủy lịch ${formatTime(a.startTime)} ngày ${formatDate(a.startTime)}?',
      okLabel: 'Hủy lịch',
      cancelLabel: 'Giữ lại',
    );
    if (!agreed || !mounted) return;
    try {
      await _service.cancel(a.id, Session.user!.id);
      if (mounted) showMessage(context, 'Đã hủy lịch.');
    } on ApiException catch (e) {
      if (mounted) showMessage(context, e.message);
    }
    // Du thanh cong hay khong cung tai lai de thay trang thai that.
    if (mounted) setState(() => _reload++);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            ScreenHeader(
              'Lịch của tôi',
              showBack: Navigator.canPop(context),
              onReload: () => setState(() => _reload++),
            ),
            Expanded(
              child: ApiView<List<Appointment>>(
                reloadKey: _reload,
                load: () => _service.getByCustomer(Session.user!.id),
                isEmpty: (data) => data.isEmpty,
                emptyText: 'Bạn chưa có lịch hẹn nào',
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

  Widget _card(Appointment a) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  '${formatTime(a.startTime)} · ${formatDate(a.startTime)}',
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w900,
                    color: AppColors.cobalt,
                  ),
                ),
              ),
              StatusChip(a.status),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            a.serviceName,
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 2),
          Text(
            'Thợ ${a.barberName} · ${formatMoney(a.price)}',
            style: const TextStyle(color: AppColors.textSecondary),
          ),
          if (a.hairStyle != null) ...[
            const SizedBox(height: 4),
            Text(
              'Kiểu tóc: ${a.hairStyle}',
              style: const TextStyle(color: AppColors.textSecondary),
            ),
          ],
          if (a.status == AppointmentStatus.booked) ...[
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: AppButton(
                label: 'Hủy lịch',
                secondary: true,
                small: true,
                onPressed: () => _cancel(a),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
