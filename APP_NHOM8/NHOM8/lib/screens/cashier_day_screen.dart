// TN-01 Lich trong ngay (thu ngan).
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../api_view.dart';
import '../app_theme.dart';
import '../app_widgets.dart';
import '../formatters.dart';
import '../models/appointment_model.dart';
import '../services/api_client.dart';
import '../services/cashier_service.dart';
import 'cashier_invoice_screen.dart';
import 'cashier_payment_screen.dart';

class CashierDayScreen extends StatefulWidget {
  const CashierDayScreen({super.key});

  @override
  State<CashierDayScreen> createState() => _CashierDayScreenState();
}

class _CashierDayScreenState extends State<CashierDayScreen> {
  static const List<String> _weekdays = [
    'Thứ hai',
    'Thứ ba',
    'Thứ tư',
    'Thứ năm',
    'Thứ sáu',
    'Thứ bảy',
    'Chủ nhật',
  ];

  final CashierService _service = CashierService();

  // Tang len 1 thi ApiView tai lai du lieu.
  int _reload = 0;

  Future<void> _confirmArrived(Appointment a) async {
    try {
      await _service.confirmArrived(a.id);
    } on ApiException catch (e) {
      if (!mounted) return;
      showMessage(context, e.message);
    }
    if (!mounted) return;
    setState(() => _reload++);
  }

  // Dong man nay thi ApiView tu tai lai lich.
  void _openPayment(Appointment a) {
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => CashierPaymentScreen(appointment: a),
      ),
    );
  }

  void _openInvoice(int paymentId) {
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => CashierInvoiceScreen(paymentId: paymentId),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            ScreenHeader(
              'Lịch trong ngày',
              showLogout: true,
              onReload: () => setState(() => _reload++),
            ),
            Expanded(
              child: ApiView<List<Appointment>>(
                reloadKey: _reload,
                load: () => _service.getAppointments(),
                isEmpty: (data) => data.isEmpty,
                emptyText: 'Hôm nay chưa có lịch hẹn nào',
                builder: (context, data) => ListView(
                  children: [
                    _dayText(data.length),
                    for (final a in data) _card(a),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _dayText(int count) {
    final now = DateTime.now();
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
      child: Text(
        'Hôm nay · ${_weekdays[now.weekday - 1]} ${formatDate(now)} · $count lịch hẹn',
        style: const TextStyle(fontSize: 13, color: AppColors.textMuted),
      ),
    );
  }

  Widget _card(Appointment a) {
    final paymentId = a.paymentId;
    return AppCard(
      // Lich da tra tien thi bam vao de xem hoa don.
      onTap: a.status == AppointmentStatus.paid && paymentId != null
          ? () => _openInvoice(paymentId)
          : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  '${formatTime(a.startTime)} · ${a.customerName}',
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              StatusChip(a.status),
            ],
          ),
          const SizedBox(height: 3),
          Text(
            '${a.serviceName} · ${formatMoney(a.price)}',
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 3),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Thợ: ${a.barberName}',
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.textMuted,
                  ),
                ),
              ),
              if (a.status == AppointmentStatus.booked)
                AppButton(
                  label: 'Khách đã đến',
                  small: true,
                  onPressed: () => _confirmArrived(a),
                ),
              if (a.status == AppointmentStatus.done)
                AppButton(
                  label: 'Tính tiền',
                  small: true,
                  secondary: true,
                  onPressed: () => _openPayment(a),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
