// TH-01 Giao dien tho cat toc: Thong tin tho, Thong ke, Lich hen, Lich su, Danh gia, Hinh anh.
import 'dart:convert';
import 'dart:io';

// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../api_view.dart';
import '../app_theme.dart';
import '../app_widgets.dart';
import '../formatters.dart';
import '../models/appointment_model.dart';
import '../services/api_client.dart';
import '../services/schedule_service.dart';
import '../services/session.dart';

class BarberScheduleScreen extends StatefulWidget {
  const BarberScheduleScreen({super.key});

  @override
  State<BarberScheduleScreen> createState() => _BarberScheduleScreenState();
}

class _BarberScheduleScreenState extends State<BarberScheduleScreen> {
  static const String _salonName = 'NHOM8 Hair Studio';
  static const String _salonAddress = 'Chi nhánh Trung tâm, TP.HCM';
  static const double _averageRating = 4.9;
  static const int _totalReviewCount = 28;

  final ScheduleService _service = ScheduleService();
  final ImagePicker _picker = ImagePicker();

  int _reload = 0;
  int _tabIndex = 0;
  String _statusFilter = 'all';
  String _historyRange = 'yesterday'; // 'today' | 'yesterday' | 'week' | 'custom'
  DateTimeRange? _customDateRange;
  int _starFilter = 0; // 0 = Tat ca

  late _BarberProfile _profile = _defaultProfile();
  List<_ServicePhoto> _photos = [];
  Map<int, String> _reviewReplies = {};
  final Set<int> _acceptedOrderIds = {};
  final Set<int> _rejectedOrderIds = {};

  static final List<_CustomerReview> _sampleReviews = [
    _CustomerReview(
      id: 1,
      customerName: 'Nguyễn Hoàng Nam',
      rating: 5,
      serviceName: 'Cắt Fade / Undercut chuẩn',
      hairStyle: 'Undercut',
      comment: 'Cắt rất tỉ mỉ, đường fade mịn, tư vấn kiểu hợp dáng mặt.',
      createdAt: DateTime(2026, 12, 29, 14, 10),
    ),
    _CustomerReview(
      id: 2,
      customerName: 'Phạm Văn Long',
      rating: 5,
      serviceName: 'Cắt Fade / Undercut chuẩn',
      hairStyle: 'Buzz Cut',
      comment: 'Đúng giờ, thao tác nhanh gọn và rất thân thiện.',
      createdAt: DateTime(2026, 12, 29, 11, 40),
    ),
    _CustomerReview(
      id: 3,
      customerName: 'Đỗ Gia Huy',
      rating: 5,
      serviceName: 'Cắt gội tạo kiểu',
      hairStyle: 'Side Part',
      comment: 'Gội thư giãn, sấy phom giữ nếp lâu cả ngày.',
      createdAt: DateTime(2026, 12, 28, 17, 20),
    ),
    _CustomerReview(
      id: 4,
      customerName: 'Võ Anh Khoa',
      rating: 4,
      serviceName: 'Gội đầu dưỡng sinh thảo dược',
      hairStyle: null,
      comment: 'Thoải mái, sạch sẽ. Cuối tuần hơi đông nhưng vẫn chu đáo.',
      createdAt: DateTime(2026, 12, 27, 15, 5),
    ),
  ];

  String get _prefsPrefix => 'barber_${Session.user?.id ?? 0}_';

  _BarberProfile _defaultProfile() => _BarberProfile(
    fullName: Session.user?.fullName ?? 'Nguyễn Minh Tuấn',
    roleTitle: 'Thợ cắt tóc chính',
    phone: '0902 000 001',
    email: 'tuan.barber@nhom8.vn',
    specialty: 'Cắt tóc, uốn, nhuộm, tạo kiểu',
    startDate: '10/03/2025',
    workSchedule: 'Thứ 2 – Chủ nhật',
    isWorking: true,
  );

  List<_HistoryEntry> _pastHistoryEntries() {
    final now = DateTime.now();
    final yesterday = DateTime(now.year, now.month, now.day - 1);
    final twoDaysAgo = DateTime(now.year, now.month, now.day - 2);
    final fourDaysAgo = DateTime(now.year, now.month, now.day - 4);

    return [
      _HistoryEntry(
        orderCode: '#DH0101',
        customerName: 'Ngọc',
        serviceName: 'Cắt tóc, gội đầu',
        time: yesterday.add(const Duration(hours: 9)),
        price: 120000,
      ),
      _HistoryEntry(
        orderCode: '#DH0102',
        customerName: 'Minh Anh',
        serviceName: 'Uốn tóc',
        time: yesterday.add(const Duration(hours: 10, minutes: 30)),
        price: 320000,
      ),
      _HistoryEntry(
        orderCode: '#DH0103',
        customerName: 'Hoàng',
        serviceName: 'Cắt tóc, tạo kiểu',
        time: yesterday.add(const Duration(hours: 13)),
        price: 120000,
      ),
      _HistoryEntry(
        orderCode: '#DH0104',
        customerName: 'Trần Quốc Hưng',
        serviceName: 'Cắt Fade / Undercut chuẩn',
        time: yesterday.add(const Duration(hours: 15, minutes: 30)),
        price: 100000,
      ),
      _HistoryEntry(
        orderCode: '#DH0105',
        customerName: 'Lê Minh Khang',
        serviceName: 'Nhuộm phủ bạc tự nhiên',
        time: yesterday.add(const Duration(hours: 17)),
        price: 250000,
      ),
      _HistoryEntry(
        orderCode: '#DH0094',
        customerName: 'Phan Thanh Tùng',
        serviceName: 'Cắt gội tạo kiểu',
        time: twoDaysAgo.add(const Duration(hours: 11)),
        price: 120000,
      ),
      _HistoryEntry(
        orderCode: '#DH0095',
        customerName: 'Đặng Bảo Long',
        serviceName: 'Phục hồi tóc hư tổn Keratin',
        time: twoDaysAgo.add(const Duration(hours: 16)),
        price: 280000,
      ),
      _HistoryEntry(
        orderCode: '#DH0082',
        customerName: 'Nguyễn Đức Thịnh',
        serviceName: 'Cắt tóc nam nhanh',
        time: fourDaysAgo.add(const Duration(hours: 14)),
        price: 70000,
      ),
    ];
  }

  @override
  void initState() {
    super.initState();
    _loadLocalState();
  }

  Future<void> _loadLocalState() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final profileRaw = prefs.getString('${_prefsPrefix}profile');
      final photoRaw = prefs.getString('${_prefsPrefix}photos');
      final replyRaw = prefs.getString('${_prefsPrefix}review_replies');

      final profile = profileRaw == null
          ? _defaultProfile()
          : _BarberProfile.fromJson(
              jsonDecode(profileRaw) as Map<String, dynamic>,
            );
      final photoList = photoRaw == null
          ? <_ServicePhoto>[]
          : (jsonDecode(photoRaw) as List)
                .map((e) => _ServicePhoto.fromJson(e as Map<String, dynamic>))
                .toList();
      final replyMap = replyRaw == null
          ? <int, String>{}
          : (jsonDecode(replyRaw) as Map<String, dynamic>).map(
              (k, v) => MapEntry(int.parse(k), v as String),
            );

      if (!mounted) return;
      setState(() {
        _profile = profile;
        _photos = photoList;
        _reviewReplies = replyMap;
      });
    } catch (_) {
      // Bo qua neu moi truong test chua khoi tao SharedPreferences.
    }
  }

  Future<void> _saveProfile() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        '${_prefsPrefix}profile',
        jsonEncode(_profile.toJson()),
      );
    } catch (_) {}
  }

  Future<void> _savePhotosState() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        '${_prefsPrefix}photos',
        jsonEncode(_photos.map((e) => e.toJson()).toList()),
      );
    } catch (_) {}
  }

  Future<void> _saveReviewReplies() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        '${_prefsPrefix}review_replies',
        jsonEncode(_reviewReplies.map((k, v) => MapEntry(k.toString(), v))),
      );
    } catch (_) {}
  }

  int _todayRevenue(List<Appointment> appointments) => appointments
      .where(
        (a) =>
            a.status == AppointmentStatus.done ||
            a.status == AppointmentStatus.paid,
      )
      .fold(0, (sum, a) => sum + a.price);

  int _completedCount(List<Appointment> appointments) => appointments
      .where(
        (a) =>
            a.status == AppointmentStatus.done ||
            a.status == AppointmentStatus.paid,
      )
      .length;

  List<_HistoryEntry> _historyEntriesForRange(List<Appointment> appointments) {
    final now = DateTime.now();
    final todayStart = DateTime(now.year, now.month, now.day);
    final tomorrowStart = todayStart.add(const Duration(days: 1));
    final yesterdayStart = todayStart.subtract(const Duration(days: 1));
    final weekStart = todayStart.subtract(const Duration(days: 6));

    final todayDone = appointments
        .where(
          (a) =>
              a.status == AppointmentStatus.done ||
              a.status == AppointmentStatus.paid,
        )
        .map(
          (a) => _HistoryEntry(
            orderCode: '#DH${a.id.toString().padLeft(4, '0')}',
            customerName: a.customerName,
            serviceName: a.serviceName,
            time: a.startTime,
            price: a.price,
          ),
        );

    final allEntries = [...todayDone, ..._pastHistoryEntries()]
      ..sort((a, b) => b.time.compareTo(a.time));

    final (DateTime from, DateTime to) = switch (_historyRange) {
      'today' => (todayStart, tomorrowStart),
      'yesterday' => (yesterdayStart, todayStart),
      'custom' when _customDateRange != null => (
        DateTime(
          _customDateRange!.start.year,
          _customDateRange!.start.month,
          _customDateRange!.start.day,
        ),
        DateTime(
          _customDateRange!.end.year,
          _customDateRange!.end.month,
          _customDateRange!.end.day + 1,
        ),
      ),
      _ => (weekStart, tomorrowStart),
    };

    return allEntries
        .where((e) => !e.time.isBefore(from) && e.time.isBefore(to))
        .toList();
  }

  Future<void> _pickCustomDateRange() async {
    final now = DateTime.now();
    final picked = await showDateRangePicker(
      context: context,
      firstDate: now.subtract(const Duration(days: 60)),
      lastDate: now,
      initialDateRange:
          _customDateRange ??
          DateTimeRange(
            start: now.subtract(const Duration(days: 6)),
            end: now,
          ),
    );
    if (picked == null || !mounted) return;
    setState(() {
      _customDateRange = picked;
      _historyRange = 'custom';
    });
  }

  Future<void> _editBarberProfile() async {
    final updated = await showDialog<_BarberProfile>(
      context: context,
      builder: (_) => _EditBarberProfileDialog(profile: _profile),
    );
    if (updated == null || !mounted) return;
    setState(() => _profile = updated);
    await _saveProfile();
    if (!mounted) return;
    showMessage(context, 'Đã cập nhật thông tin thợ.');
  }

  Future<void> _runStatusAction(Future<void> Function() action) async {
    try {
      await action();
      if (!mounted) return;
      setState(() => _reload++);
    } on ApiException catch (e) {
      if (!mounted) return;
      showMessage(context, e.message);
    }
  }

  Future<void> _replyToReview(_CustomerReview review) async {
    final reply = await showDialog<String>(
      context: context,
      builder: (_) => _ReviewReplyDialog(
        customerName: review.customerName,
        initialReply: _reviewReplies[review.id],
      ),
    );
    if (reply == null || !mounted) return;
    setState(() => _reviewReplies[review.id] = reply);
    await _saveReviewReplies();
    if (!mounted) return;
    showMessage(context, 'Đã gửi phản hồi tới ${review.customerName}.');
  }

  Future<void> _pickAndSavePhoto(
    ImageSource source, {
    String? initialHairStyle,
    String? customerName,
  }) async {
    try {
      final picked = await _picker.pickImage(
        source: source,
        maxWidth: 1280,
        imageQuality: 85,
      );
      if (picked == null || !mounted) return;

      final result = await showDialog<({String hairStyle, String? note})>(
        context: context,
        builder: (_) => _PhotoMetadataDialog(initialHairStyle: initialHairStyle),
      );

      if (result == null || !mounted) return;
      setState(() {
        _photos.insert(
          0,
          _ServicePhoto(
            path: picked.path,
            hairStyle: result.hairStyle,
            customerName: customerName,
            note: result.note,
            createdAt: DateTime.now(),
          ),
        );
      });
      await _savePhotosState();
      if (!mounted) return;
      showMessage(context, 'Đã lưu hình ảnh vào thư viện dịch vụ.');
    } catch (_) {
      if (!mounted) return;
      showMessage(context, 'Không thể mở máy ảnh hoặc thư viện ảnh.');
    }
  }

  Future<void> _handleRejectBooked(Appointment a) async {
    final confirmed = await confirmDialog(
      context,
      'Xác nhận hủy / từ chối đơn #DH${a.id.toString().padLeft(4, '0')} của ${a.customerName}?',
      okLabel: 'Xác nhận hủy',
    );
    if (!confirmed || !mounted) return;
    setState(() {
      _acceptedOrderIds.remove(a.id);
      _rejectedOrderIds.add(a.id);
    });
    showMessage(
      context,
      'Đã đánh dấu từ chối đơn #DH${a.id.toString().padLeft(4, '0')}.',
    );
  }

  List<Appointment> _filteredAppointments(List<Appointment> items) {
    return switch (_statusFilter) {
      'upcoming' =>
        items
            .where(
              (a) =>
                  a.status == AppointmentStatus.booked ||
                  a.status == AppointmentStatus.arrived,
            )
            .toList(),
      'cutting' =>
        items.where((a) => a.status == AppointmentStatus.cutting).toList(),
      'completed' =>
        items
            .where(
              (a) =>
                  a.status == AppointmentStatus.done ||
                  a.status == AppointmentStatus.paid,
            )
            .toList(),
      _ => items,
    };
  }

  String _headerTitle() => switch (_tabIndex) {
    1 => 'Lịch sử phục vụ',
    2 => 'Đánh giá khách hàng',
    3 => 'Hình ảnh dịch vụ',
    _ => 'Lịch của tôi',
  };

  @override
  Widget build(BuildContext context) {
    final userId = Session.user?.id ?? 0;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            ScreenHeader(
              _headerTitle(),
              showLogout: true,
              onReload: () => setState(() => _reload++),
            ),
            Expanded(
              child: ApiView<List<Appointment>>(
                reloadKey: _reload,
                load: () => _service.getToday(userId),
                builder: (context, appointments) => switch (_tabIndex) {
                  1 => _buildHistoryTab(appointments),
                  2 => _buildReviewsTab(),
                  3 => _buildGalleryTab(appointments),
                  _ => _buildMainTab(appointments, userId),
                },
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tabIndex,
        onDestinationSelected: (index) => setState(() => _tabIndex = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.calendar_today_outlined),
            selectedIcon: Icon(Icons.calendar_today),
            label: 'Lịch hẹn',
          ),
          NavigationDestination(
            icon: Icon(Icons.history_outlined),
            selectedIcon: Icon(Icons.history),
            label: 'Lịch sử',
          ),
          NavigationDestination(
            icon: Icon(Icons.star_outline_rounded),
            selectedIcon: Icon(Icons.star_rounded),
            label: 'Đánh giá',
          ),
          NavigationDestination(
            icon: Icon(Icons.photo_library_outlined),
            selectedIcon: Icon(Icons.photo_library),
            label: 'Hình ảnh',
          ),
        ],
      ),
    );
  }

  // Thu tu: 1. Thong tin tho -> 2. Thong ke ca nhan -> 3. Don sap dien ra -> 4. Lich su phuc vu -> 5. Danh gia khach hang.
  Widget _buildMainTab(List<Appointment> appointments, int userId) {
    final filtered = _filteredAppointments(appointments);

    return ListView(
      padding: const EdgeInsets.only(top: 4, bottom: 20),
      children: [
        _buildBarberProfileCard(),
        _buildPersonalStatsCard(appointments),
        _buildFilterBar(appointments),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
          child: Row(
            children: [
              const Expanded(
                child: Text(
                  'Đơn sắp diễn ra & hôm nay',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: AppColors.ink,
                  ),
                ),
              ),
              Text(
                '${filtered.length} đơn',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textMuted,
                ),
              ),
            ],
          ),
        ),
        if (filtered.isEmpty)
          AppCard(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: Center(
                child: Text(
                  appointments.isEmpty
                      ? 'Hôm nay chưa có lịch hẹn nào'
                      : 'Không có lịch hẹn nào trong mục này',
                  style: const TextStyle(color: AppColors.textMuted),
                ),
              ),
            ),
          )
        else
          for (final a in filtered) _buildAppointmentCard(a, userId),
        _buildHistorySummarySection(appointments),
        _buildReviewsPreviewSection(),
      ],
    );
  }

  String _barberInitials() {
    final parts = _profile.fullName.trim().split(RegExp(r'\s+'));
    return parts.length >= 2
        ? '${parts.first[0]}${parts.last[0]}'.toUpperCase()
        : (_profile.fullName.isNotEmpty
              ? _profile.fullName[0].toUpperCase()
              : 'T');
  }

  Widget _buildBarberProfileCard() {
    return AppCard(
      onTap: _showBarberProfileSheet,
      child: Row(
        children: [
          CircleAvatar(
            radius: 26,
            backgroundColor: AppColors.primarySoft,
            child: Text(
              _barberInitials(),
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w900,
                color: AppColors.cobalt,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _profile.fullName,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: AppColors.ink,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${_profile.roleTitle} · $_salonName',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textMuted,
                  ),
                ),
                const SizedBox(height: 4),
                const Row(
                  children: [
                    Icon(
                      Icons.star_rounded,
                      size: 16,
                      color: AppColors.coral,
                    ),
                    SizedBox(width: 3),
                    Text(
                      '$_averageRating/5 ($_totalReviewCount đánh giá)',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.ink,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: _profile.isWorking
                      ? const Color(0xFFDCFCE7)
                      : const Color(0xFFFEE2E2),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  _profile.isWorking ? 'Đang làm' : 'Tạm nghỉ',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: _profile.isWorking
                        ? AppColors.success
                        : AppColors.error,
                  ),
                ),
              ),
              const SizedBox(height: 6),
              const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Hồ sơ',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.cobalt,
                    ),
                  ),
                  Icon(
                    Icons.chevron_right,
                    size: 16,
                    color: AppColors.cobalt,
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _showBarberProfileSheet() async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.divider,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  CircleAvatar(
                    radius: 26,
                    backgroundColor: AppColors.primarySoft,
                    child: Text(
                      _barberInitials(),
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                        color: AppColors.cobalt,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _profile.fullName,
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                            color: AppColors.ink,
                          ),
                        ),
                        Text(
                          '${_profile.roleTitle} · $_salonName',
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppColors.textMuted,
                          ),
                        ),
                        const Text(
                          '$_averageRating/5 ($_totalReviewCount đánh giá)',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.cobalt,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: _profile.isWorking
                          ? const Color(0xFFDCFCE7)
                          : const Color(0xFFFEE2E2),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      _profile.isWorking ? 'Đang làm' : 'Tạm nghỉ',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: _profile.isWorking
                            ? AppColors.success
                            : AppColors.error,
                      ),
                    ),
                  ),
                ],
              ),
              const Divider(height: 22, color: AppColors.divider),
              const Text(
                'Thông tin cá nhân',
                style: TextStyle(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w800,
                  color: AppColors.ink,
                ),
              ),
              const SizedBox(height: 6),
              _InfoRow(
                Icons.phone_outlined,
                'Số điện thoại: ${_profile.phone}',
              ),
              _InfoRow(Icons.email_outlined, 'Email: ${_profile.email}'),
              _InfoRow(
                Icons.content_cut,
                'Chuyên môn: ${_profile.specialty}',
              ),
              _InfoRow(
                Icons.event_available_outlined,
                'Ngày vào làm: ${_profile.startDate}',
              ),
              _InfoRow(
                Icons.calendar_month_outlined,
                'Lịch làm việc: ${_profile.workSchedule}',
              ),
              const SizedBox(height: 16),
              AppButton(
                label: 'Chỉnh sửa thông tin ›',
                onPressed: () async {
                  Navigator.pop(sheetContext);
                  await _editBarberProfile();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPersonalStatsCard(List<Appointment> appointments) {
    final doneCount = _completedCount(appointments);
    final revenue = _todayRevenue(appointments);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [AppColors.ink, AppColors.cobalt],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(22),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.bar_chart_rounded,
                  color: AppColors.coral,
                  size: 20,
                ),
                const SizedBox(width: 6),
                const Expanded(
                  child: Text(
                    'Thống kê cá nhân',
                    style: TextStyle(
                      color: AppColors.ivory,
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () => setState(() => _tabIndex = 2),
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.coral,
                    padding: EdgeInsets.zero,
                    minimumSize: const Size(48, 28),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: const Text(
                    'Xem đánh giá >',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _PersonalStatBox(
                    icon: Icons.task_alt,
                    label: 'Đơn hoàn thành',
                    value: '$doneCount đơn',
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _PersonalStatBox(
                    icon: Icons.payments_outlined,
                    label: 'Doanh thu hôm nay',
                    value: formatMoney(revenue),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            const Row(
              children: [
                Expanded(
                  child: _PersonalStatBox(
                    icon: Icons.star_rounded,
                    label: 'Đánh giá trung bình',
                    value: '$_averageRating ★',
                  ),
                ),
                SizedBox(width: 10),
                Expanded(
                  child: _PersonalStatBox(
                    icon: Icons.rate_review_outlined,
                    label: 'Lượt nhận xét',
                    value: '$_totalReviewCount lượt',
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterBar(List<Appointment> appointments) {
    final filters = [
      ('all', 'Tất cả (${appointments.length})'),
      (
        'upcoming',
        'Sắp tới (${appointments.where((a) => a.status == AppointmentStatus.booked || a.status == AppointmentStatus.arrived).length})',
      ),
      (
        'cutting',
        'Đang cắt (${appointments.where((a) => a.status == AppointmentStatus.cutting).length})',
      ),
      ('completed', 'Hoàn thành (${_completedCount(appointments)})'),
    ];

    return SizedBox(
      height: 44,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        scrollDirection: Axis.horizontal,
        itemCount: filters.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (_, index) {
          final (key, label) = filters[index];
          final selected = _statusFilter == key;
          return ChoiceChip(
            label: Text(label),
            selected: selected,
            selectedColor: AppColors.cobalt,
            backgroundColor: AppColors.card,
            labelStyle: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: selected ? AppColors.ivory : AppColors.ink,
            ),
            onSelected: (_) => setState(() => _statusFilter = key),
          );
        },
      ),
    );
  }

  Widget _buildAppointmentCard(Appointment a, int userId) {
    final hairStyle = a.hairStyle?.trim();
    final hairStyleText = (hairStyle == null || hairStyle.isEmpty)
        ? 'Không chọn'
        : hairStyle;
    final orderCode = '#DH${a.id.toString().padLeft(4, '0')}';
    final isAccepted = _acceptedOrderIds.contains(a.id);
    final isRejected = _rejectedOrderIds.contains(a.id);

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.primarySoft,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  orderCode,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: AppColors.cobalt,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  '${formatTime(a.startTime)} - ${formatTime(a.endTime)}',
                  style: const TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w800,
                    color: AppColors.cobalt,
                  ),
                ),
              ),
              StatusChip(a.status),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Text(
                  a.customerName,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: AppColors.ink,
                  ),
                ),
              ),
              Text(
                formatMoney(a.price),
                style: const TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w800,
                  color: AppColors.ink,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          _InfoRow(Icons.content_cut, 'Dịch vụ: ${a.serviceName}'),
          _InfoRow(Icons.face_retouching_natural, 'Kiểu tóc: $hairStyleText'),
          _InfoRow(Icons.person_outline, 'Thợ phụ trách: ${a.barberName}'),
          _InfoRow(Icons.location_on_outlined, '$_salonName • $_salonAddress'),
          if (a.status == AppointmentStatus.booked) ...[
            const SizedBox(height: 8),
            if (isRejected)
              const Text(
                'Đã đánh dấu từ chối lịch hẹn này.',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.error,
                ),
              )
            else
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => _handleRejectBooked(a),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.error,
                        side: const BorderSide(color: Color(0xFFFCA5A5)),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: const Text(
                        'Hủy đơn',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: AppButton(
                      label: isAccepted ? 'Đã tiếp nhận' : 'Tiếp nhận',
                      secondary: true,
                      small: true,
                      onPressed: isAccepted
                          ? null
                          : () {
                              setState(() => _acceptedOrderIds.add(a.id));
                              showMessage(
                                context,
                                'Đã tiếp nhận đơn $orderCode. Chờ khách đến để bắt đầu.',
                              );
                            },
                    ),
                  ),
                ],
              ),
          ] else if (a.status == AppointmentStatus.arrived) ...[
            const SizedBox(height: 8),
            AppButton(
              label: 'Đang cắt',
              onPressed: () =>
                  _runStatusAction(() => _service.startCutting(a.id, userId)),
            ),
          ] else if (a.status == AppointmentStatus.cutting) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: AppButton(
                    label: 'Cắt xong',
                    secondary: true,
                    small: true,
                    onPressed: () => _runStatusAction(
                      () => _service.finishCutting(a.id, userId),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                OutlinedButton.icon(
                  onPressed: () => _pickAndSavePhoto(
                    ImageSource.camera,
                    initialHairStyle: a.hairStyle,
                    customerName: a.customerName,
                  ),
                  icon: const Icon(Icons.camera_alt_outlined, size: 17),
                  label: const Text('Ảnh'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.ink,
                    side: const BorderSide(color: AppColors.border),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(13),
                    ),
                  ),
                ),
              ],
            ),
          ] else if (a.status == AppointmentStatus.done ||
              a.status == AppointmentStatus.paid) ...[
            const SizedBox(height: 6),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: () => _pickAndSavePhoto(
                  ImageSource.gallery,
                  initialHairStyle: a.hairStyle,
                  customerName: a.customerName,
                ),
                icon: const Icon(Icons.add_a_photo_outlined, size: 17),
                label: const Text('Tải ảnh kết quả'),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildHistoryFilterChips({bool includeCustom = false}) {
    final ranges = [
      ('today', 'Hôm nay'),
      ('yesterday', 'Hôm qua'),
      ('week', '7 ngày'),
    ];

    return Wrap(
      spacing: 8,
      runSpacing: 6,
      children: [
        for (final (key, label) in ranges)
          ChoiceChip(
            label: Text(label),
            selected: _historyRange == key,
            selectedColor: AppColors.cobalt,
            backgroundColor: AppColors.primarySoft,
            labelStyle: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: _historyRange == key ? AppColors.ivory : AppColors.ink,
            ),
            onSelected: (_) => setState(() => _historyRange = key),
          ),
        if (includeCustom)
          ActionChip(
            avatar: const Icon(Icons.date_range, size: 16),
            label: Text(
              _historyRange == 'custom' && _customDateRange != null
                  ? '${formatDate(_customDateRange!.start)} - ${formatDate(_customDateRange!.end)}'
                  : 'Chọn ngày',
            ),
            onPressed: _pickCustomDateRange,
          ),
      ],
    );
  }

  Widget _buildHistorySummarySection(List<Appointment> appointments) {
    final entries = _historyEntriesForRange(appointments);
    final uniqueCustomers = entries.map((e) => e.customerName).toSet().length;
    final preview = entries.take(3).toList();

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Lịch sử phục vụ',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: AppColors.ink,
            ),
          ),
          const SizedBox(height: 8),
          _buildHistoryFilterChips(),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _HistoryStatTile(
                  label: 'Số khách phục vụ',
                  value: '$uniqueCustomers',
                  unit: 'Khách hàng',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _HistoryStatTile(
                  label: 'Đơn hoàn thành',
                  value: '${entries.length}',
                  unit: 'Đơn hàng',
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Text(
            'Danh sách khách đã phục vụ',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: AppColors.ink,
            ),
          ),
          const SizedBox(height: 6),
          if (preview.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 8),
              child: Text(
                'Không có khách nào trong khoảng thời gian này.',
                style: TextStyle(color: AppColors.textMuted),
              ),
            )
          else
            for (final item in preview)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 5),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.customerName,
                            style: const TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.ink,
                            ),
                          ),
                          Text(
                            item.serviceName,
                            style: const TextStyle(
                              fontSize: 12.5,
                              color: AppColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      formatTime(item.time),
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w800,
                        color: AppColors.cobalt,
                      ),
                    ),
                  ],
                ),
              ),
          const SizedBox(height: 4),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () => setState(() => _tabIndex = 1),
              style: TextButton.styleFrom(
                foregroundColor: AppColors.cobalt,
                padding: const EdgeInsets.symmetric(horizontal: 4),
                minimumSize: const Size(48, 32),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: const Text(
                'Xem toàn bộ lịch sử ›',
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReviewsPreviewSection() {
    final latest = _sampleReviews.take(2).toList();
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Đánh giá khách hàng',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: AppColors.ink,
                  ),
                ),
              ),
              const Icon(Icons.star_rounded, color: AppColors.coral, size: 18),
              const SizedBox(width: 3),
              const Text(
                '$_averageRating ($_totalReviewCount)',
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w800,
                  color: AppColors.ink,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          for (final r in latest)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.primarySoft.withValues(alpha: 0.6),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            r.customerName,
                            style: const TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w800,
                              color: AppColors.ink,
                            ),
                          ),
                        ),
                        Text(
                          '${r.rating} ★',
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w800,
                            color: AppColors.coral,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      r.comment,
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () => setState(() => _tabIndex = 2),
              style: TextButton.styleFrom(
                foregroundColor: AppColors.cobalt,
                padding: const EdgeInsets.symmetric(horizontal: 4),
                minimumSize: const Size(48, 32),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: const Text(
                'Xem tất cả đánh giá ›',
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHistoryTab(List<Appointment> appointments) {
    final entries = _historyEntriesForRange(appointments);
    final uniqueCustomers = entries.map((e) => e.customerName).toSet().length;
    final totalRevenue = entries.fold<int>(0, (sum, e) => sum + e.price);

    return ListView(
      padding: const EdgeInsets.only(top: 4, bottom: 20),
      children: [
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Lọc lịch sử theo thời gian',
                style: TextStyle(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w800,
                  color: AppColors.ink,
                ),
              ),
              const SizedBox(height: 8),
              _buildHistoryFilterChips(includeCustom: true),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _HistoryStatTile(
                      label: 'Số khách phục vụ',
                      value: '$uniqueCustomers',
                      unit: 'Khách hàng',
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _HistoryStatTile(
                      label: 'Đơn hoàn thành',
                      value: '${entries.length}',
                      unit: formatMoney(totalRevenue),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const Padding(
          padding: EdgeInsets.fromLTRB(16, 4, 16, 8),
          child: Text(
            'Chi tiết khách đã phục vụ',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: AppColors.ink,
            ),
          ),
        ),
        if (entries.isEmpty)
          const AppCard(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 20),
              child: Center(
                child: Text(
                  'Không có lịch sử phục vụ trong khoảng ngày đã chọn.',
                  style: TextStyle(color: AppColors.textMuted),
                ),
              ),
            ),
          )
        else
          for (final item in entries)
            AppCard(
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              item.orderCode,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                                color: AppColors.cobalt,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              '${formatTime(item.time)} • ${formatDate(item.time)}',
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.textMuted,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          item.customerName,
                          style: const TextStyle(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w800,
                            color: AppColors.ink,
                          ),
                        ),
                        Text(
                          item.serviceName,
                          style: const TextStyle(
                            fontSize: 13.5,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    formatMoney(item.price),
                    style: const TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w800,
                      color: AppColors.ink,
                    ),
                  ),
                ],
              ),
            ),
      ],
    );
  }

  Widget _buildReviewsTab() {
    final reviews = _starFilter == 0
        ? _sampleReviews
        : _sampleReviews.where((r) => r.rating == _starFilter).toList();
    const starBars = [(5, 25), (4, 3), (3, 0), (2, 0), (1, 0)];

    return ListView(
      padding: const EdgeInsets.only(top: 4, bottom: 20),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppColors.ink, AppColors.cobalt],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(22),
            ),
            child: Row(
              children: [
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$_averageRating',
                      style: TextStyle(
                        fontSize: 36,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                      ),
                    ),
                    Row(
                      children: [
                        Icon(
                          Icons.star_rounded,
                          color: AppColors.coral,
                          size: 18,
                        ),
                        Icon(
                          Icons.star_rounded,
                          color: AppColors.coral,
                          size: 18,
                        ),
                        Icon(
                          Icons.star_rounded,
                          color: AppColors.coral,
                          size: 18,
                        ),
                        Icon(
                          Icons.star_rounded,
                          color: AppColors.coral,
                          size: 18,
                        ),
                        Icon(
                          Icons.star_rounded,
                          color: AppColors.coral,
                          size: 18,
                        ),
                      ],
                    ),
                    SizedBox(height: 4),
                    Text(
                      '$_totalReviewCount lượt nhận xét',
                      style: TextStyle(fontSize: 12.5, color: Colors.white70),
                    ),
                  ],
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: Column(
                    children: [
                      for (final (star, count) in starBars)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 2),
                          child: Row(
                            children: [
                              Text(
                                '$star★',
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(999),
                                  child: LinearProgressIndicator(
                                    value: count / _totalReviewCount,
                                    minHeight: 6,
                                    backgroundColor: Colors.white24,
                                    color: AppColors.coral,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                              SizedBox(
                                width: 20,
                                child: Text(
                                  '$count',
                                  textAlign: TextAlign.right,
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: Colors.white70,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        SizedBox(
          height: 44,
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            scrollDirection: Axis.horizontal,
            children: [
              for (final (star, label) in [
                (0, 'Tất cả'),
                (5, '5 ★'),
                (4, '4 ★'),
                (3, '3 ★'),
              ])
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(label),
                    selected: _starFilter == star,
                    selectedColor: AppColors.cobalt,
                    backgroundColor: AppColors.card,
                    labelStyle: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: _starFilter == star
                          ? AppColors.ivory
                          : AppColors.ink,
                    ),
                    onSelected: (_) => setState(() => _starFilter = star),
                  ),
                ),
            ],
          ),
        ),
        const Padding(
          padding: EdgeInsets.fromLTRB(16, 4, 16, 8),
          child: Text(
            'Nhận xét từ khách hàng',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: AppColors.ink,
            ),
          ),
        ),
        if (reviews.isEmpty)
          const AppCard(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 20),
              child: Center(
                child: Text(
                  'Chưa có nhận xét nào ở mức sao này',
                  style: TextStyle(color: AppColors.textMuted),
                ),
              ),
            ),
          )
        else
          for (final r in reviews) _buildReviewCard(r),
      ],
    );
  }

  Widget _buildReviewCard(_CustomerReview review) {
    final reply = _reviewReplies[review.id];
    final styleText = review.hairStyle == null
        ? review.serviceName
        : '${review.serviceName} • ${review.hairStyle}';

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  review.customerName,
                  style: const TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w800,
                    color: AppColors.ink,
                  ),
                ),
              ),
              Row(
                children: [
                  for (var i = 0; i < 5; i++)
                    Icon(
                      Icons.star_rounded,
                      size: 16,
                      color: i < review.rating
                          ? AppColors.coral
                          : AppColors.divider,
                    ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            '$styleText • ${formatTime(review.createdAt)} ${formatDate(review.createdAt)}',
            style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
          ),
          const SizedBox(height: 8),
          Text(
            review.comment,
            style: const TextStyle(
              fontSize: 14,
              color: AppColors.textSecondary,
            ),
          ),
          if (reply != null) ...[
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.primarySoft,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                'Phản hồi của bạn: $reply',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.ink,
                ),
              ),
            ),
          ],
          const SizedBox(height: 4),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: () => _replyToReview(review),
              icon: const Icon(Icons.reply_outlined, size: 17),
              label: Text(reply == null ? 'Phản hồi' : 'Sửa phản hồi'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGalleryTab(List<Appointment> appointments) {
    final completedStyles = appointments
        .map((a) => a.hairStyle?.trim())
        .whereType<String>()
        .where((s) => s.isNotEmpty)
        .toSet()
        .toList();

    return ListView(
      padding: const EdgeInsets.only(top: 4, bottom: 20),
      children: [
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Tải hình ảnh kết quả dịch vụ',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: AppColors.ink,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Lưu trữ kiểu tóc đã thực hiện để làm mẫu thực tế cho khách hàng tham khảo.',
                style: TextStyle(fontSize: 13, color: AppColors.textMuted),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: AppButton(
                      label: 'Chụp ảnh',
                      small: true,
                      onPressed: () => _pickAndSavePhoto(ImageSource.camera),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: AppButton(
                      label: 'Chọn từ thư viện',
                      secondary: true,
                      small: true,
                      onPressed: () => _pickAndSavePhoto(ImageSource.gallery),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        if (completedStyles.isNotEmpty)
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Kiểu tóc khách đặt hôm nay',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: AppColors.ink,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    for (final style in completedStyles)
                      Chip(
                        label: Text(style),
                        backgroundColor: AppColors.primarySoft,
                      ),
                  ],
                ),
              ],
            ),
          ),
        const Padding(
          padding: EdgeInsets.fromLTRB(16, 4, 16, 8),
          child: Text(
            'Bộ sưu tập kiểu tóc đã lưu',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: AppColors.ink,
            ),
          ),
        ),
        if (_photos.isEmpty)
          const AppCard(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Column(
                children: [
                  Icon(
                    Icons.photo_camera_back_outlined,
                    size: 40,
                    color: AppColors.textMuted,
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Chưa có hình ảnh nào. Hãy chụp hoặc tải ảnh sau khi cắt xong.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: AppColors.textMuted),
                  ),
                ],
              ),
            ),
          )
        else
          for (var i = 0; i < _photos.length; i++)
            _buildPhotoCard(_photos[i], i),
      ],
    );
  }

  Widget _buildPhotoCard(_ServicePhoto photo, int index) {
    final file = File(photo.path);
    final exists = file.existsSync();

    return AppCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: SizedBox(
              width: 84,
              height: 84,
              child: exists
                  ? Image.file(file, fit: BoxFit.cover)
                  : Container(
                      color: AppColors.primarySoft,
                      child: const Icon(
                        Icons.image_outlined,
                        color: AppColors.cobalt,
                      ),
                    ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  photo.hairStyle,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: AppColors.ink,
                  ),
                ),
                if (photo.customerName != null)
                  Text(
                    'Khách: ${photo.customerName}',
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                    ),
                  ),
                if (photo.note != null)
                  Text(
                    photo.note!,
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: AppColors.textMuted,
                    ),
                  ),
                const SizedBox(height: 4),
                Text(
                  '${formatTime(photo.createdAt)} • ${formatDate(photo.createdAt)}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Xóa ảnh',
            icon: const Icon(Icons.delete_outline, color: AppColors.error),
            onPressed: () async {
              setState(() => _photos.removeAt(index));
              await _savePhotosState();
            },
          ),
        ],
      ),
    );
  }
}

class _PersonalStatBox extends StatelessWidget {
  const _PersonalStatBox({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withValues(alpha: 0.16)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 15, color: AppColors.coral),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: Colors.white70,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w900,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}

class _HistoryStatTile extends StatelessWidget {
  const _HistoryStatTile({
    required this.label,
    required this.value,
    required this.unit,
  });

  final String label;
  final String value;
  final String unit;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.primarySoft,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w900,
              color: AppColors.cobalt,
            ),
          ),
          Text(
            unit,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: AppColors.ink,
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow(this.icon, this.text);

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 3),
      child: Row(
        children: [
          Icon(icon, size: 15, color: AppColors.textMuted),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 13.5,
                color: AppColors.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EditBarberProfileDialog extends StatefulWidget {
  const _EditBarberProfileDialog({required this.profile});

  final _BarberProfile profile;

  @override
  State<_EditBarberProfileDialog> createState() =>
      _EditBarberProfileDialogState();
}

class _EditBarberProfileDialogState extends State<_EditBarberProfileDialog> {
  late final TextEditingController _nameCtrl = TextEditingController(
    text: widget.profile.fullName,
  );
  late final TextEditingController _phoneCtrl = TextEditingController(
    text: widget.profile.phone,
  );
  late final TextEditingController _emailCtrl = TextEditingController(
    text: widget.profile.email,
  );
  late final TextEditingController _specialtyCtrl = TextEditingController(
    text: widget.profile.specialty,
  );
  late final TextEditingController _scheduleCtrl = TextEditingController(
    text: widget.profile.workSchedule,
  );
  late bool _isWorking = widget.profile.isWorking;
  String? _error;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _emailCtrl.dispose();
    _specialtyCtrl.dispose();
    _scheduleCtrl.dispose();
    super.dispose();
  }

  void _save() {
    if (_nameCtrl.text.trim().isEmpty || _phoneCtrl.text.trim().isEmpty) {
      setState(() => _error = 'Họ tên và số điện thoại không được để trống.');
      return;
    }
    Navigator.pop(
      context,
      widget.profile.copyWith(
        fullName: _nameCtrl.text.trim(),
        phone: _phoneCtrl.text.trim(),
        email: _emailCtrl.text.trim(),
        specialty: _specialtyCtrl.text.trim(),
        workSchedule: _scheduleCtrl.text.trim(),
        isWorking: _isWorking,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Chỉnh sửa thông tin thợ'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _nameCtrl,
              decoration: const InputDecoration(labelText: 'Họ và tên'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _phoneCtrl,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(labelText: 'Số điện thoại'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _emailCtrl,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(labelText: 'Email'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _specialtyCtrl,
              decoration: const InputDecoration(labelText: 'Chuyên môn'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _scheduleCtrl,
              decoration: const InputDecoration(labelText: 'Lịch làm việc'),
            ),
            const SizedBox(height: 6),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Trạng thái đang làm'),
              value: _isWorking,
              onChanged: (v) => setState(() => _isWorking = v),
            ),
            if (_error != null)
              Text(
                _error!,
                style: const TextStyle(color: AppColors.error, fontSize: 12.5),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Hủy'),
        ),
        FilledButton(onPressed: _save, child: const Text('Lưu')),
      ],
    );
  }
}

class _ReviewReplyDialog extends StatefulWidget {
  const _ReviewReplyDialog({
    required this.customerName,
    this.initialReply,
  });

  final String customerName;
  final String? initialReply;

  @override
  State<_ReviewReplyDialog> createState() => _ReviewReplyDialogState();
}

class _ReviewReplyDialogState extends State<_ReviewReplyDialog> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.initialReply ?? '',
  );
  String? _errorText;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final text = _controller.text.trim();
    if (text.isEmpty) {
      setState(() => _errorText = 'Vui lòng nhập nội dung phản hồi.');
      return;
    }
    Navigator.pop(context, text);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Phản hồi ${widget.customerName}'),
      content: SingleChildScrollView(
        child: TextField(
          controller: _controller,
          maxLines: 3,
          decoration: InputDecoration(
            labelText: 'Nội dung phản hồi',
            hintText: 'Ví dụ: Cảm ơn anh đã tin tưởng ủng hộ!',
            errorText: _errorText,
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Hủy'),
        ),
        FilledButton(onPressed: _submit, child: const Text('Gửi')),
      ],
    );
  }
}

class _PhotoMetadataDialog extends StatefulWidget {
  const _PhotoMetadataDialog({this.initialHairStyle});

  final String? initialHairStyle;

  @override
  State<_PhotoMetadataDialog> createState() => _PhotoMetadataDialogState();
}

class _PhotoMetadataDialogState extends State<_PhotoMetadataDialog> {
  late final TextEditingController _styleCtrl = TextEditingController(
    text: widget.initialHairStyle ?? '',
  );
  final TextEditingController _noteCtrl = TextEditingController();

  @override
  void dispose() {
    _styleCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Lưu ảnh kết quả dịch vụ'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _styleCtrl,
              decoration: const InputDecoration(
                labelText: 'Tên kiểu tóc',
                hintText: 'Ví dụ: Side Part / Undercut',
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _noteCtrl,
              decoration: const InputDecoration(
                labelText: 'Ghi chú (tuỳ chọn)',
                hintText: 'Ví dụ: Sấy phồng nhẹ',
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Hủy'),
        ),
        FilledButton(
          onPressed: () {
            final style = _styleCtrl.text.trim();
            final note = _noteCtrl.text.trim();
            Navigator.pop(context, (
              hairStyle: style.isEmpty ? 'Kiểu tóc hoàn thiện' : style,
              note: note.isEmpty ? null : note,
            ));
          },
          child: const Text('Lưu ảnh'),
        ),
      ],
    );
  }
}

class _BarberProfile {
  const _BarberProfile({
    required this.fullName,
    required this.roleTitle,
    required this.phone,
    required this.email,
    required this.specialty,
    required this.startDate,
    required this.workSchedule,
    required this.isWorking,
  });

  final String fullName;
  final String roleTitle;
  final String phone;
  final String email;
  final String specialty;
  final String startDate;
  final String workSchedule;
  final bool isWorking;

  _BarberProfile copyWith({
    String? fullName,
    String? phone,
    String? email,
    String? specialty,
    String? workSchedule,
    bool? isWorking,
  }) => _BarberProfile(
    fullName: fullName ?? this.fullName,
    roleTitle: roleTitle,
    phone: phone ?? this.phone,
    email: email ?? this.email,
    specialty: specialty ?? this.specialty,
    startDate: startDate,
    workSchedule: workSchedule ?? this.workSchedule,
    isWorking: isWorking ?? this.isWorking,
  );

  factory _BarberProfile.fromJson(Map<String, dynamic> json) => _BarberProfile(
    fullName: json['fullName'] as String,
    roleTitle: json['roleTitle'] as String,
    phone: json['phone'] as String,
    email: json['email'] as String,
    specialty: json['specialty'] as String,
    startDate: json['startDate'] as String,
    workSchedule: json['workSchedule'] as String,
    isWorking: json['isWorking'] as bool,
  );

  Map<String, dynamic> toJson() => {
    'fullName': fullName,
    'roleTitle': roleTitle,
    'phone': phone,
    'email': email,
    'specialty': specialty,
    'startDate': startDate,
    'workSchedule': workSchedule,
    'isWorking': isWorking,
  };
}

class _HistoryEntry {
  const _HistoryEntry({
    required this.orderCode,
    required this.customerName,
    required this.serviceName,
    required this.time,
    required this.price,
  });

  final String orderCode;
  final String customerName;
  final String serviceName;
  final DateTime time;
  final int price;
}

class _CustomerReview {
  const _CustomerReview({
    required this.id,
    required this.customerName,
    required this.rating,
    required this.serviceName,
    this.hairStyle,
    required this.comment,
    required this.createdAt,
  });

  final int id;
  final String customerName;
  final int rating;
  final String serviceName;
  final String? hairStyle;
  final String comment;
  final DateTime createdAt;
}

class _ServicePhoto {
  const _ServicePhoto({
    required this.path,
    required this.hairStyle,
    this.customerName,
    this.note,
    required this.createdAt,
  });

  final String path;
  final String hairStyle;
  final String? customerName;
  final String? note;
  final DateTime createdAt;

  factory _ServicePhoto.fromJson(Map<String, dynamic> json) => _ServicePhoto(
    path: json['path'] as String,
    hairStyle: json['hairStyle'] as String,
    customerName: json['customerName'] as String?,
    note: json['note'] as String?,
    createdAt: DateTime.parse(json['createdAt'] as String),
  );

  Map<String, dynamic> toJson() => {
    'path': path,
    'hairStyle': hairStyle,
    'customerName': customerName,
    'note': note,
    'createdAt': createdAt.toIso8601String(),
  };
}
