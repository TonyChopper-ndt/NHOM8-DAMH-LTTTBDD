// Dat lich: chon dich vu, tho, ngay, gio roi xac nhan.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../api_view.dart';
import '../app_theme.dart';
import '../app_widgets.dart';
import '../formatters.dart';
import '../models/barber_model.dart';
import '../models/service_model.dart';
import '../models/slot_model.dart';
import '../services/api_client.dart';
import '../services/appointment_service.dart';
import '../services/barber_service.dart';
import '../services/service_service.dart';
import '../services/session.dart';
import 'my_appointments_screen.dart';

/// Cho dat truoc toi da 14 ngay (giong API).
const int kMaxDaysAhead = 14;

class BookingScreen extends StatefulWidget {
  const BookingScreen({
    super.key,
    this.hairStyle,
    this.serviceId,
    this.barberId,
  });

  /// Kieu toc khach chon tu man tu van (co the null).
  final String? hairStyle;

  /// Chon san khi mo tu danh sach dich vu, danh sach tho.
  final int? serviceId;
  final int? barberId;

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  final ServiceService _services = ServiceService();
  final BarberService _barbers = BarberService();
  final AppointmentService _appointments = AppointmentService();

  late int? _serviceId = widget.serviceId;
  late int? _barberId = widget.barberId;
  late String? _hairStyle = widget.hairStyle;
  DateTime _day = DateUtils.dateOnly(DateTime.now());
  DateTime? _slot;
  int _reload = 0;

  Future<(List<ServiceModel>, List<Barber>)> _loadChoices() async {
    final services = await _services.getServices();
    final barbers = await _barbers.getBarbers();
    return (services, barbers);
  }

  Future<void> _book(ServiceModel service, Barber barber) async {
    final start = _slot!;
    final agreed = await confirmDialog(
      context,
      'Đặt ${service.name} với thợ ${barber.fullName} '
      'lúc ${formatTime(start)} ngày ${formatDate(start)}, '
      'giá ${formatMoney(service.price)}?',
      okLabel: 'Đặt lịch',
      cancelLabel: 'Xem lại',
    );
    if (!agreed || !mounted) return;

    try {
      await _appointments.book(
        customerId: Session.user!.id,
        barberId: barber.id,
        serviceId: service.id,
        startTime: start,
        hairStyle: _hairStyle,
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      showMessage(context, e.message);
      // Gio co the vua bi nguoi khac dat: tai lai cac khung gio.
      setState(() {
        _slot = null;
        _reload++;
      });
      return;
    }
    if (!mounted) return;
    showMessage(context, 'Đã đặt lịch thành công.');
    final pushed = Navigator.canPop(context);
    setState(() {
      _slot = null;
      _hairStyle = null;
      _reload++;
    });
    final route = MaterialPageRoute<void>(
      builder: (_) => const MyAppointmentsScreen(),
    );
    if (pushed) {
      await Navigator.pushReplacement(context, route);
    } else {
      await Navigator.push(context, route);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            ScreenHeader(
              'Đặt lịch',
              showBack: Navigator.canPop(context),
              onReload: () => setState(() => _reload++),
            ),
            Expanded(
              child: ApiView<(List<ServiceModel>, List<Barber>)>(
                reloadKey: _reload,
                load: _loadChoices,
                isEmpty: (data) => data.$1.isEmpty || data.$2.isEmpty,
                emptyText: 'Tiệm chưa có dịch vụ hoặc thợ để đặt',
                builder: (context, data) => _form(data.$1, data.$2),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _form(List<ServiceModel> services, List<Barber> barbers) {
    final service = services.where((s) => s.id == _serviceId).firstOrNull;
    final barber = barbers.where((b) => b.id == _barberId).firstOrNull;
    final ready = service != null && barber != null && _slot != null;
    final today = DateUtils.dateOnly(DateTime.now());

    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_hairStyle != null)
            AppCard(
              child: Row(
                children: [
                  const Icon(Icons.auto_awesome, color: AppColors.coral),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Kiểu tóc muốn cắt: $_hairStyle',
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Bỏ kiểu tóc',
                    icon: const Icon(Icons.close),
                    onPressed: () => setState(() => _hairStyle = null),
                  ),
                ],
              ),
            ),
          const _Step('1. Chọn dịch vụ'),
          for (final s in services)
            _Choice(
              title: s.name,
              subtitle: '${s.durationMinutes} phút',
              trailing: formatMoney(s.price),
              selected: s.id == _serviceId,
              onTap: () => setState(() {
                _serviceId = s.id;
                _slot = null;
              }),
            ),
          const _Step('2. Chọn thợ'),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final b in barbers)
                  _Pill(
                    label: b.fullName,
                    selected: b.id == _barberId,
                    onTap: () => setState(() {
                      _barberId = b.id;
                      _slot = null;
                    }),
                  ),
              ],
            ),
          ),
          const _Step('3. Chọn ngày'),
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                for (var i = 0; i <= kMaxDaysAhead; i++)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: _Pill(
                      label: _dayLabel(DateUtils.addDaysToDate(today, i), i),
                      selected: DateUtils.addDaysToDate(today, i) == _day,
                      onTap: () => setState(() {
                        _day = DateUtils.addDaysToDate(today, i);
                        _slot = null;
                      }),
                    ),
                  ),
              ],
            ),
          ),
          const _Step('4. Chọn giờ'),
          if (service == null || barber == null)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                'Chọn dịch vụ và thợ để xem giờ còn trống.',
                style: TextStyle(color: AppColors.textMuted),
              ),
            )
          else
            ApiView<List<Slot>>(
              // Doi dich vu, tho, ngay thi tao moi de khong hien gio cu.
              key: ValueKey('${service.id}|${barber.id}|$_day'),
              reloadKey: _reload,
              load: () => _appointments.getSlots(
                barberId: barber.id,
                serviceId: service.id,
                date: _day,
              ),
              onLoaded: (slots) {
                final gone = !slots.any(
                  (s) => s.available && s.startTime == _slot,
                );
                if (_slot != null && gone) setState(() => _slot = null);
              },
              builder: (context, slots) => _slotGrid(slots),
            ),
          const SizedBox(height: 16),
          if (ready)
            AppCard(
              child: Text(
                '${service.name}\n'
                'Thợ ${barber.fullName}\n'
                '${formatTime(_slot!)} ngày ${formatDate(_slot!)}\n'
                'Trả tại tiệm: ${formatMoney(service.price)}',
                style: const TextStyle(height: 1.5),
              ),
            ),
          AppButton(
            label: 'XÁC NHẬN ĐẶT LỊCH',
            onPressed: ready ? () => _book(service, barber) : null,
          ),
        ],
      ),
    );
  }

  Widget _slotGrid(List<Slot> slots) {
    final none = !slots.any((s) => s.available);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (none)
            const Padding(
              padding: EdgeInsets.only(bottom: 8),
              child: Text('Ngày này đã hết giờ trống, hãy chọn ngày khác.'),
            ),
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: EdgeInsets.zero,
            crossAxisCount: 4,
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            childAspectRatio: 2,
            children: [
              for (final s in slots)
                _Pill(
                  label: formatTime(s.startTime),
                  selected: s.startTime == _slot,
                  onTap: s.available
                      ? () => setState(() => _slot = s.startTime)
                      : null,
                ),
            ],
          ),
        ],
      ),
    );
  }

  static String _dayLabel(DateTime day, int offset) {
    if (offset == 0) return 'Hôm nay';
    if (offset == 1) return 'Ngày mai';
    const names = ['T2', 'T3', 'T4', 'T5', 'T6', 'T7', 'CN'];
    return '${names[day.weekday - 1]} ${day.day}/${day.month}';
  }
}

class _Step extends StatelessWidget {
  const _Step(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: Text(
        text,
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
      ),
    );
  }
}

/// The dich vu chon duoc.
class _Choice extends StatelessWidget {
  const _Choice({
    required this.title,
    required this.subtitle,
    required this.trailing,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final String trailing;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      child: Row(
        children: [
          Icon(
            selected ? Icons.check_circle : Icons.circle_outlined,
            color: selected ? AppColors.cobalt : AppColors.border,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            trailing,
            style: const TextStyle(
              fontWeight: FontWeight.w800,
              color: AppColors.cobalt,
            ),
          ),
        ],
      ),
    );
  }
}

/// Nut bo tron de chon tho, ngay, gio. onTap null: khong chon duoc.
class _Pill extends StatelessWidget {
  const _Pill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final off = onTap == null;
    return Material(
      color: selected
          ? AppColors.cobalt
          : off
          ? AppColors.divider.withValues(alpha: 0.5)
          : AppColors.card,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(13),
        side: BorderSide(color: off ? AppColors.divider : AppColors.border),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(13),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 1,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              decoration: off ? TextDecoration.lineThrough : null,
              color: selected
                  ? AppColors.ivory
                  : off
                  ? AppColors.textMuted.withValues(alpha: 0.6)
                  : AppColors.ink,
            ),
          ),
        ),
      ),
    );
  }
}
