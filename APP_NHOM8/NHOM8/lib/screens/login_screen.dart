// Man dang nhap.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../app_widgets.dart';
import '../services/api_client.dart';
import '../services/auth_service.dart';
import '../services/session.dart';
import 'main_menu_screen.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final AuthService _auth = AuthService();
  final TextEditingController _phone = TextEditingController();
  final TextEditingController _password = TextEditingController();
  String? _phoneError;
  String? _passwordError;

  @override
  void dispose() {
    _phone.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    final phone = _phone.text.trim();
    final password = _password.text;
    setState(() {
      _phoneError = phone.isEmpty ? 'Vui lòng nhập số điện thoại.' : null;
      _passwordError = password.isEmpty ? 'Vui lòng nhập mật khẩu.' : null;
    });
    if (_phoneError != null || _passwordError != null) return;

    try {
      final user = await _auth.login(phone: phone, password: password);
      await Session.save(user);
      if (!mounted) return;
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
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Center(child: AppLogo()),
                const SizedBox(height: 28),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  child: Text(
                    'Đăng nhập',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
                  ),
                ),
                const SizedBox(height: 16),
                AppField(
                  label: 'Số điện thoại',
                  controller: _phone,
                  errorText: _phoneError,
                  keyboardType: TextInputType.phone,
                ),
                AppField(
                  label: 'Mật khẩu',
                  controller: _password,
                  errorText: _passwordError,
                  obscure: true,
                ),
                AppButton(label: 'ĐĂNG NHẬP', onPressed: _login),
                TextButton(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (_) => const RegisterScreen(),
                    ),
                  ),
                  child: const Text('Chưa có tài khoản? Đăng ký'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
