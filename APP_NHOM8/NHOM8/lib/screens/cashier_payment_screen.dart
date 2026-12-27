// TN-02 Tinh tien.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../app_theme.dart';
import '../app_widgets.dart';
import '../formatters.dart';
import '../models/appointment_model.dart';
import '../services/api_client.dart';
import '../services/cashier_service.dart';
import '../services/session.dart';
import 'cashier_invoice_screen.dart';

class CashierPaymentScreen extends StatefulWidget {
  const CashierPaymentScreen({super.key, required this.appointment});

  final Appointment appointment;

  @override
  State<CashierPaymentScreen> createState() => _CashierPaymentScreenState();
}

class _CashierPaymentScreenState extends State<CashierPaymentScreen> {
  final CashierService _service = CashierService();
  final TextEditingController _cash = TextEditingController();

  @override
  void dispose() {
    _cash.dispose();
    super.dispose();
  }

  Future<void> _pay() async {
    try {
      final invoice = await _service.pay(
        appointmentId: widget.appointment.id,
        cashierId: Session.user!.id,
      );
      if (!mounted) return;
      // Thay man Tinh tien bang Hoa don, bam quay lai se ve Lich trong ngay.
      Navigator.pushReplacement(
        context,
        MaterialPageRoute<void>(
          builder: (_) => CashierInvoiceScreen(paymentId: invoice.id),
        ),
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      showMessage(context, e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final a = widget.appointment;
    // Tien thoi chi tinh trong app. Nhap sai (khong phai so) thi cash = null.
    final cash = int.tryParse(_cash.text.trim());
    final enough = cash != null && cash >= a.price;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const ScreenHeader('Tính tiền', showBack: true),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    _appointmentBox(a),
                    const SizedBox(height: 14),
                    AppField(
                      label: 'Tiền khách đưa (tiền mặt)',
                      controller: _cash,
                      suffixText: 'đ',
                      keyboardType: TextInputType.number,
                      onChanged: (_) => setState(() {}),
                    ),
                    AppCard(
                      child: Row(
                        children: [
                          const Expanded(
                            child: Text(
                              'Tiền thối lại',
                              style: TextStyle(fontWeight: FontWeight.w700),
                            ),
                          ),
                          Text(
                            enough
                                ? formatMoney(cash - a.price)
                                : 'Chưa đủ tiền',
                            style: TextStyle(
                              fontSize: enough ? 21 : 15,
                              fontWeight: FontWeight.w800,
                              color: enough
                                  ? AppColors.success
                                  : AppColors.error,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Text(
                      'Tiệm chỉ nhận tiền mặt.',
                      style: TextStyle(
                        fontSize: 13,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            AppButton(label: 'THU TIỀN', onPressed: enough ? _pay : null),
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }

  Widget _appointmentBox(Appointment a) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cobalt,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '✳ LỊCH HẸN CẦN THANH TOÁN',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.2,
              color: AppColors.ivory,
            ),
          ),
          const SizedBox(height: 6),
          _row('Khách hàng', a.customerName),
          _row('Số điện thoại', a.customerPhone),
          _row('Dịch vụ', a.serviceName),
          _row('Thợ phụ trách', a.barberName),
          _row(
            'Thời gian',
            '${formatTime(a.startTime)} – ${formatTime(a.endTime)}'
                ' · ${formatDate(a.startTime)}',
          ),
          const Divider(height: 24, color: AppColors.border),
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Tổng tiền',
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    color: AppColors.ivory,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: AppColors.ivory,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  formatMoney(a.price),
                  style: const TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                    color: AppColors.cobalt,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _row(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 13, color: AppColors.ivory),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
                color: AppColors.ivory,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
