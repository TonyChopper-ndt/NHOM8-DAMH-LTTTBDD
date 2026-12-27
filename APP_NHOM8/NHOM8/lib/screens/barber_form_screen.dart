// QL-04 Them / sua tho.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../app_theme.dart';
import '../app_widgets.dart';
import '../models/barber_model.dart';
import '../services/api_client.dart';
import '../services/barber_service.dart';

class BarberFormScreen extends StatefulWidget {
  const BarberFormScreen({super.key, this.barber});

  /// null = them moi.
  final Barber? barber;

  @override
  State<BarberFormScreen> createState() => _BarberFormScreenState();
}

class _BarberFormScreenState extends State<BarberFormScreen> {
  // 10 so, bat dau bang 03, 05, 07, 08, 09 (giong API).
  static final RegExp _phonePattern = RegExp(r'^0[35789][0-9]{8}$');

  final BarberService _service = BarberService();
  final TextEditingController _name = TextEditingController();
  final TextEditingController _phone = TextEditingController();
  final TextEditingController _password = TextEditingController();
  String? _nameError;
  String? _phoneError;
  String? _passwordError;

  bool get _isNew => widget.barber == null;

  @override
  void initState() {
    super.initState();
    _name.text = widget.barber?.fullName ?? '';
    _phone.text = widget.barber?.phone ?? '';
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = _name.text.trim();
    final phone = _phone.text.trim();
    // De trong thi gui null, khong gui chu rong.
    final password = _password.text.trim().isEmpty ? null : _password.text;

    setState(() {
      _nameError = name.length < 2 || name.length > 60
          ? 'Họ tên phải từ 2 đến 60 ký tự.'
          : null;
      _phoneError = _phonePattern.hasMatch(phone)
          ? null
          : 'Số điện thoại phải có 10 số, bắt đầu bằng 03, 05, 07, 08 hoặc 09.';
      if (password == null) {
        _passwordError = _isNew ? 'Vui lòng nhập mật khẩu.' : null;
      } else {
        _passwordError = password.length < 6 || password.length > 50
            ? 'Mật khẩu phải từ 6 đến 50 ký tự.'
            : null;
      }
    });
    if (_nameError != null || _phoneError != null || _passwordError != null) {
      return;
    }

    try {
      if (_isNew) {
        await _service.addBarber(
          fullName: name,
          phone: phone,
          password: password!,
        );
      } else {
        await _service.updateBarber(
          widget.barber!.id,
          fullName: name,
          phone: phone,
          password: password,
        );
      }
      if (!mounted) return;
      showMessage(context, 'Đã lưu thợ.');
      Navigator.pop(context);
    } on ApiException catch (e) {
      if (!mounted) return;
      showMessage(context, e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            ScreenHeader(_isNew ? 'Thêm thợ' : 'Sửa thợ', showBack: true),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    BarberAvatar(_name.text, size: 84),
                    const SizedBox(height: 14),
                    AppField(
                      label: 'Họ và tên',
                      controller: _name,
                      errorText: _nameError,
                      // Ve lai de doi chu cai tren o vuong.
                      onChanged: (_) => setState(() {}),
                    ),
                    AppField(
                      label: 'Số điện thoại (dùng để đăng nhập)',
                      controller: _phone,
                      errorText: _phoneError,
                      keyboardType: TextInputType.phone,
                    ),
                    AppField(
                      label: _isNew ? 'Mật khẩu' : 'Mật khẩu mới',
                      controller: _password,
                      errorText: _passwordError,
                      hint: _isNew
                          ? 'Ít nhất 6 ký tự'
                          : 'Để trống nếu giữ mật khẩu cũ',
                      obscure: true,
                    ),
                    _note(),
                  ],
                ),
              ),
            ),
            AppButton(label: 'LƯU THỢ', onPressed: _save),
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }

  Widget _note() {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.primarySoft,
        borderRadius: BorderRadius.circular(15),
      ),
      child: const Text(
        'Thợ đăng nhập bằng số điện thoại và mật khẩu này để xem lịch của mình.',
        style: TextStyle(fontSize: 13),
      ),
    );
  }
}

/// O vuong hien chu cai dau cua ten, vi du "Lê Hoàng Nam" -> N.
class BarberAvatar extends StatelessWidget {
  const BarberAvatar(this.fullName, {super.key, required this.size});

  final String fullName;
  final double size;

  @override
  Widget build(BuildContext context) {
    final firstName = fullName.trim().split(' ').last;
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.primarySoft,
        borderRadius: BorderRadius.circular(size * 0.3),
      ),
      child: Text(
        firstName.isEmpty ? '?' : firstName.substring(0, 1).toUpperCase(),
        style: TextStyle(
          fontSize: size * 0.42,
          fontWeight: FontWeight.w900,
          color: AppColors.cobalt,
        ),
      ),
    );
  }
}
