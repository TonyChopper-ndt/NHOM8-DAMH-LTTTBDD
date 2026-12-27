// Trang chu cua khach: loi tat va lich sap toi.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../api_view.dart';
import '../app_theme.dart';
import '../app_widgets.dart';
import '../formatters.dart';
import '../models/appointment_model.dart';
import '../services/appointment_service.dart';
import '../services/session.dart';
import 'barber_list_screen.dart';
import 'booking_screen.dart';
import 'hair_advice_screen.dart';
import 'hair_color_screen.dart';
import 'my_appointments_screen.dart';
import 'service_list_screen.dart';

/// Lich gan nhat con hieu luc tai thoi diem [now], null neu khong co.
/// Lich "Da dat" da qua gio ket thuc thi khong con la "sap toi".
Appointment? nextAppointment(List<Appointment> all, DateTime now) {
  final today = DateUtils.dateOnly(now);
  final coming = [
    for (final a in all)
      if ((a.status == AppointmentStatus.booked && a.endTime.isAfter(now)) ||
          (!a.startTime.isBefore(today) &&
              (a.status == AppointmentStatus.arrived ||
                  a.status == AppointmentStatus.cutting)))
        a,
  ]..sort((a, b) => a.startTime.compareTo(b.startTime));
  return coming.firstOrNull;
}

class CustomerHomeScreen extends StatefulWidget {
  const CustomerHomeScreen({super.key});

  @override
  State<CustomerHomeScreen> createState() => _CustomerHomeScreenState();
}

class _CustomerHomeScreenState extends State<CustomerHomeScreen> {
  final AppointmentService _service = AppointmentService();
  int _reload = 0;

  void _open(Widget screen) {
    Navigator.push(
      context,
      MaterialPageRoute<void>(builder: (_) => screen),
    );
  }

  Future<Appointment?> _loadNext() async => nextAppointment(
    await _service.getByCustomer(Session.user!.id),
    DateTime.now(),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            ScreenHeader(
              'Trang chủ',
              showLogout: true,
              onReload: () => setState(() => _reload++),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.only(bottom: 16),
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Xin chào, ${Session.user?.fullName ?? ''}',
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const Text(
                          'NHOM8 Hair Studio · mở cửa 08:30 – 20:30 mỗi ngày',
                          style: TextStyle(
                            fontSize: 12.5,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  _hero(),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      children: [
                        _tile(
                          Icons.content_cut,
                          'Dịch vụ',
                          () => _open(const ServiceListScreen()),
                        ),
                        const SizedBox(width: 10),
                        _tile(
                          Icons.person_outline,
                          'Thợ cắt tóc',
                          () => _open(const BarberListScreen()),
                        ),
                        const SizedBox(width: 10),
                        _tile(
                          Icons.palette_outlined,
                          'Thử màu tóc',
                          () => _open(const HairColorScreen()),
                        ),
                      ],
                    ),
                  ),
                  const Padding(
                    padding: EdgeInsets.fromLTRB(16, 16, 16, 8),
                    child: Text(
                      'Lịch sắp tới',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  // Phan du lieu: API tat thi khong co du lieu.
                  SizedBox(
                    height: 200,
                    child: ApiView<Appointment?>(
                      reloadKey: _reload,
                      load: _loadNext,
                      isEmpty: (next) => next == null,
                      emptyText: 'Bạn chưa có lịch hẹn sắp tới',
                      builder: (context, next) => Align(
                        alignment: Alignment.topCenter,
                        child: _nextCard(next!),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// The lon mau xanh: dat lich va tu van AI.
  Widget _hero() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cobalt,
        borderRadius: BorderRadius.circular(26),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Chưa biết cắt kiểu gì?',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w900,
              color: AppColors.ivory,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Chụp ảnh, app đo khuôn mặt và mái tóc rồi gợi ý kiểu hợp.',
            style: TextStyle(color: AppColors.ivory),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: () => _open(const HairAdviceScreen()),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.ivory,
                    foregroundColor: AppColors.ink,
                    minimumSize: const Size(0, 48),
                  ),
                  icon: const Icon(Icons.auto_awesome),
                  label: const Text('Tư vấn AI'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: FilledButton.icon(
                  onPressed: () => _open(const BookingScreen()),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.coral,
                    foregroundColor: AppColors.ink,
                    minimumSize: const Size(0, 48),
                  ),
                  icon: const Icon(Icons.event_available),
                  label: const Text('Đặt lịch'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _tile(IconData icon, String label, VoidCallback onTap) {
    return Expanded(
      child: Material(
        color: AppColors.card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: AppColors.cobalt.withValues(alpha: 0.16)),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 4),
            child: Column(
              children: [
                Icon(icon, color: AppColors.cobalt),
                const SizedBox(height: 6),
                Text(
                  label,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _nextCard(Appointment a) {
    return AppCard(
      onTap: () => _open(const MyAppointmentsScreen()),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  '${formatTime(a.startTime)} · ${formatDate(a.startTime)}',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                    color: AppColors.cobalt,
                  ),
                ),
              ),
              StatusChip(a.status),
            ],
          ),
          const SizedBox(height: 4),
          Text('${a.serviceName} · thợ ${a.barberName}'),
        ],
      ),
    );
  }
}
