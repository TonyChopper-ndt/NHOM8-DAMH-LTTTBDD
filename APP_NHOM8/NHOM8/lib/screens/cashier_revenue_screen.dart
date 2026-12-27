// TN-04 Doanh thu theo ngay.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../api_view.dart';
import '../app_theme.dart';
import '../app_widgets.dart';
import '../formatters.dart';
import '../models/invoice_model.dart';
import '../models/revenue_model.dart';
import '../services/cashier_service.dart';
import 'cashier_invoice_screen.dart';

class CashierRevenueScreen extends StatefulWidget {
  const CashierRevenueScreen({super.key});

  @override
  State<CashierRevenueScreen> createState() => _CashierRevenueScreenState();
}

class _CashierRevenueScreenState extends State<CashierRevenueScreen> {
  final CashierService _service = CashierService();
  DateTime _date = DateUtils.dateOnly(DateTime.now());
  int _reload = 0;

  bool get _isToday => !_date.isBefore(DateUtils.dateOnly(DateTime.now()));

  // Lui hoac toi mot so ngay.
  void _moveDate(int days) {
    setState(() => _date = DateUtils.addDaysToDate(_date, days));
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked == null || !mounted) return;
    setState(() => _date = picked);
  }

  void _openInvoice(Invoice x) {
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => CashierInvoiceScreen(paymentId: x.id, fromRevenue: true),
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
              'Doanh thu',
              onReload: () => setState(() => _reload++),
            ),
            _dateBar(),
            const SizedBox(height: 12),
            Expanded(
              child: ApiView<Revenue>(
                // Doi ngay thi khoa doi theo, ApiView tai lai so moi.
                reloadKey: '${formatDate(_date)}|$_reload',
                load: () => _service.getRevenue(date: _date),
                builder: (context, data) => ListView(
                  children: [
                    _totalBox(data),
                    const Padding(
                      padding: EdgeInsets.fromLTRB(16, 16, 16, 10),
                      child: Text(
                        'Hóa đơn trong ngày',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    if (data.invoices.isEmpty)
                      const Padding(
                        padding: EdgeInsets.all(24),
                        child: Text(
                          'Chưa có hóa đơn nào trong ngày này',
                          textAlign: TextAlign.center,
                        ),
                      ),
                    for (final x in data.invoices) _invoiceCard(x),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _dateBar() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          IconButton(
            tooltip: 'Ngày trước',
            icon: const Icon(Icons.chevron_left),
            onPressed: () => _moveDate(-1),
          ),
          Expanded(
            child: TextButton.icon(
              onPressed: _pickDate,
              icon: const Icon(Icons.calendar_today, size: 18),
              label: Text(
                formatDate(_date),
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                ),
              ),
              style: TextButton.styleFrom(foregroundColor: AppColors.ink),
            ),
          ),
          IconButton(
            tooltip: 'Ngày sau',
            icon: const Icon(Icons.chevron_right),
            // Khong xem ngay chua toi.
            onPressed: _isToday ? null : () => _moveDate(1),
          ),
        ],
      ),
    );
  }

  Widget _totalBox(Revenue data) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.cobalt,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '✳ TỔNG DOANH THU TRONG NGÀY',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.2,
              color: AppColors.ivory,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            formatMoney(data.total),
            style: const TextStyle(
              fontSize: 34,
              fontWeight: FontWeight.w900,
              color: AppColors.ivory,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '${data.count} hóa đơn · Tiền mặt',
            style: const TextStyle(fontSize: 13, color: AppColors.ivory),
          ),
        ],
      ),
    );
  }

  Widget _invoiceCard(Invoice x) {
    return AppCard(
      onTap: () => _openInvoice(x),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${x.invoiceNo} · ${x.customerName}',
                  style: const TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  '${formatTime(x.paidAt)} · ${x.serviceName}',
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
            formatMoney(x.amount),
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: AppColors.cobalt,
            ),
          ),
        ],
      ),
    );
  }
}
