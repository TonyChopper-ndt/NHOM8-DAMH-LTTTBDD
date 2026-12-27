// Man dang ky (tai khoan khach).
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../app_widgets.dart';
import '../services/api_client.dart';
import '../services/auth_service.dart';
import '../services/session.dart';
import 'main_menu_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final AuthService _auth = AuthService();
  final TextEditingController _fullName = TextEditingController();
  final TextEditingController _phone = TextEditingController();
  final TextEditingController _password = TextEditingController();
  String? _nameError;
  String? _phoneError;
  String? _passwordError;

  @override
  void dispose() {
    _fullName.dispose();
    _phone.dispose();
    _password.dispose();
    super.dispose();
  }

  /// Kiem giong API de bao loi ngay tren o nhap.
  bool _validate() {
    final name = _fullName.text.trim();
    final phone = _phone.text.trim();
    final password = _password.text;
    setState(() {
      _nameError = name.length < 2 || name.length > 60
          ? 'Họ tên phải từ 2 đến 60 ký tự.'
          : null;
      _phoneError = RegExp(r'^0[35789][0-9]{8}$').hasMatch(phone)
          ? null
          : 'Số điện thoại phải có 10 số, bắt đầu bằng 03, 05, 07, 08 hoặc 09.';
      _passwordError = password.length < 6 || password.length > 50
          ? 'Mật khẩu phải từ 6 đến 50 ký tự.'
          : null;
    });
    return _nameError == null && _phoneError == null && _passwordError == null;
  }

  Future<void> _register() async {
    if (!_validate()) return;
    try {
      final user = await _auth.register(
        fullName: _fullName.text.trim(),
        phone: _phone.text.trim(),
        password: _password.text,
      );
      await Session.save(user);
      if (!mounted) return;
      showMessage(context, 'Đăng ký thành công');
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute<void>(builder: (_) => const MainMenuScreen()),
        (_) => false,
      );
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
            const ScreenHeader('Đăng ký', showBack: true),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.only(top: 8, bottom: 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AppField(
                      label: 'Họ và tên',
                      controller: _fullName,
                      errorText: _nameError,
                    ),
                    AppField(
                      label: 'Số điện thoại',
                      controller: _phone,
                      errorText: _phoneError,
                      keyboardType: TextInputType.phone,
                    ),
                    AppField(
                      label: 'Mật khẩu',
                      controller: _password,
                      hint: 'Từ 6 ký tự',
                      errorText: _passwordError,
                      obscure: true,
                    ),
                    AppButton(label: 'ĐĂNG KÝ', onPressed: _register),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
