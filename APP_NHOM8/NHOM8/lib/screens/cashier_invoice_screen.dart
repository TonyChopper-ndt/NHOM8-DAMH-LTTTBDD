// TN-03 Hoa don.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../api_view.dart';
import '../app_theme.dart';
import '../app_widgets.dart';
import '../formatters.dart';
import '../models/invoice_model.dart';
import '../services/cashier_service.dart';

class CashierInvoiceScreen extends StatefulWidget {
  const CashierInvoiceScreen({
    super.key,
    required this.paymentId,
    this.fromRevenue = false,
  });

  final int paymentId;

  /// true khi mo tu man Doanh thu (an nut "Ve lich trong ngay").
  final bool fromRevenue;

  @override
  State<CashierInvoiceScreen> createState() => _CashierInvoiceScreenState();
}

class _CashierInvoiceScreenState extends State<CashierInvoiceScreen> {
  final CashierService _service = CashierService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const ScreenHeader('Hóa đơn', showBack: true),
            Expanded(
              child: ApiView<Invoice>(
                reloadKey: widget.paymentId,
                load: () => _service.getInvoice(widget.paymentId),
                builder: (context, invoice) => SingleChildScrollView(
                  child: Column(
                    children: [
                      _invoiceCard(invoice),
                      const SizedBox(height: 6),
                      const Text(
                        'Cảm ơn quý khách, hẹn gặp lại!',
                        style: TextStyle(
                          fontSize: 13,
                          color: AppColors.textMuted,
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ),
            ),
            if (!widget.fromRevenue) ...[
              AppButton(
                label: 'VỀ LỊCH TRONG NGÀY',
                onPressed: () => Navigator.pop(context),
              ),
              const SizedBox(height: 10),
            ],
          ],
        ),
      ),
    );
  }

  Widget _invoiceCard(Invoice x) {
    return AppCard(
      child: Column(
        children: [
          const SizedBox(height: 8),
          const AppLogo(),
          const SizedBox(height: 4),
          const Text(
            '123 Nguyễn Huệ',
            style: TextStyle(fontSize: 13, color: AppColors.textMuted),
          ),
          const SizedBox(height: 10),
          _paidLabel(),
          const _DashedLine(),
          _row('Số hóa đơn', x.invoiceNo),
          _row('Ngày thu', '${formatDate(x.paidAt)} · ${formatTime(x.paidAt)}'),
          _row('Khách hàng', x.customerName),
          _row('Thợ phụ trách', x.barberName),
          _row('Người thu', x.cashierName),
          const _DashedLine(),
          _row(x.serviceName, formatMoney(x.amount), boldLabel: true),
          _row('Hình thức', 'Tiền mặt'),
          const _DashedLine(),
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Tổng cộng',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                ),
              ),
              Text(
                formatMoney(x.amount),
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w900,
                  color: AppColors.cobalt,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  Widget _paidLabel() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
      decoration: BoxDecoration(
        color: const Color(0xFFDCFCE7),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: const Color(0xFF86EFAC)),
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.check, size: 16, color: AppColors.success),
          SizedBox(width: 6),
          Text(
            'Đã thu tiền',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: AppColors.success,
            ),
          ),
        ],
      ),
    );
  }

  Widget _row(String label, String value, {bool boldLabel = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        // Nhan sat le trai, gia tri sat le phai.
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Flexible(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: boldLabel ? FontWeight.w700 : FontWeight.w400,
                color: boldLabel ? AppColors.ink : AppColors.textMuted,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Duong gach dut giua cac phan cua hoa don.
class _DashedLine extends StatelessWidget {
  const _DashedLine();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          for (var i = 0; i < 32; i++)
            Expanded(
              child: Container(
                height: 1.5,
                margin: const EdgeInsets.symmetric(horizontal: 2),
                color: AppColors.divider,
              ),
            ),
        ],
      ),
    );
  }
}
