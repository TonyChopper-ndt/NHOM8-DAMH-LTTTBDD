// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'api_view.dart';
import 'app_theme.dart';
import 'screens/login_screen.dart';
import 'screens/main_menu_screen.dart';
import 'services/session.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Session.load();
  runApp(const Nhom8App());
}

class Nhom8App extends StatelessWidget {
  const Nhom8App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'NHOM8',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.build(),
      // Tieng Viet cho lich chon ngay va cac nut co san.
      locale: const Locale('vi', 'VN'),
      supportedLocales: const [Locale('vi', 'VN')],
      // ignore: deprecated_member_use
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      // Giup ApiView tai lai du lieu khi quay lai man hinh.
      navigatorObservers: [routeObserver],
      home: Session.user == null ? const LoginScreen() : const MainMenuScreen(),
    );
  }
}
