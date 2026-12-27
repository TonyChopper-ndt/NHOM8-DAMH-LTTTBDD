// Menu theo vai. Moi man ben trong tu co Scaffold rieng.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../models/user_model.dart';
import '../services/session.dart';
import 'barber_manage_screen.dart';
import 'barber_schedule_screen.dart';
import 'booking_screen.dart';
import 'cashier_day_screen.dart';
import 'cashier_revenue_screen.dart';
import 'customer_home_screen.dart';
import 'hair_advice_screen.dart';
import 'my_appointments_screen.dart';
import 'service_manage_screen.dart';

class MainMenuScreen extends StatefulWidget {
  const MainMenuScreen({super.key});

  @override
  State<MainMenuScreen> createState() => _MainMenuScreenState();
}

class _MainMenuScreenState extends State<MainMenuScreen> {
  int _index = 0;

  static const List<(Widget, IconData, String)> _cashierTabs = [
    (CashierDayScreen(), Icons.calendar_today, 'Lịch ngày'),
    (CashierRevenueScreen(), Icons.bar_chart, 'Doanh thu'),
    (ServiceManageScreen(), Icons.content_cut, 'Dịch vụ'),
    (BarberManageScreen(), Icons.person_outline, 'Thợ'),
  ];

  static const List<(Widget, IconData, String)> _customerTabs = [
    (CustomerHomeScreen(), Icons.home_outlined, 'Trang chủ'),
    (BookingScreen(), Icons.event_available, 'Đặt lịch'),
    (MyAppointmentsScreen(), Icons.list_alt, 'Lịch của tôi'),
    (HairAdviceScreen(), Icons.auto_awesome, 'Tư vấn AI'),
  ];

  @override
  Widget build(BuildContext context) {
    final role = Session.user?.role;

    // Tho chi co mot man, khong co thanh menu.
    if (role == UserRole.barber) return const BarberScheduleScreen();

    final tabs = role == UserRole.cashier ? _cashierTabs : _customerTabs;
    return Scaffold(
      // Doi muc thi man duoc dung lai tu dau (de tai du lieu moi).
      body: tabs[_index].$1,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: [
          for (final (_, icon, label) in tabs)
            NavigationDestination(icon: Icon(icon), label: label),
        ],
      ),
    );
  }
}
