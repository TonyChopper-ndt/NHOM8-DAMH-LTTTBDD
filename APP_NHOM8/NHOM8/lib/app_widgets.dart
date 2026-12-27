// Cac thanh phan giao dien dung chung.
import 'dart:async';

// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import 'app_theme.dart';
import 'models/appointment_model.dart';
import 'screens/login_screen.dart';
import 'services/session.dart';

/// The, o nhap, nut lon tu canh le 2 ben. Nam trong AppCard thi khong can le.
double _sideMargin(BuildContext context) =>
    context.findAncestorWidgetOfExactType<AppCard>() == null ? 16 : 0;

/// Nut bam. Tu khoa trong luc ham [onPressed] dang chay de khong bam 2 lan.
class AppButton extends StatefulWidget {
  const AppButton({
    super.key,
    required this.label,
    this.onPressed,
    this.secondary = false,
    this.small = false,
  });

  final String label;

  /// null thi nut bi mo.
  final FutureOr<void> Function()? onPressed;

  /// true: nut xanh. false: nut cam.
  final bool secondary;
  final bool small;

  @override
  State<AppButton> createState() => _AppButtonState();
}

class _AppButtonState extends State<AppButton> {
  bool _busy = false;

  Future<void> _run() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await widget.onPressed?.call();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final small = widget.small;
    final background = widget.secondary ? AppColors.cobalt : AppColors.coral;
    final foreground = widget.secondary ? AppColors.ivory : AppColors.ink;
    // Dang hoi lai (hop thoai) hoac da sang man khac thi khong quay vong.
    final spinning = _busy && (ModalRoute.isCurrentOf(context) ?? true);

    final button = FilledButton(
      onPressed: widget.onPressed == null || _busy ? null : _run,
      style: FilledButton.styleFrom(
        backgroundColor: background,
        foregroundColor: foreground,
        disabledBackgroundColor: background.withValues(alpha: 0.45),
        disabledForegroundColor: foreground.withValues(alpha: 0.6),
        minimumSize: small ? const Size(48, 36) : const Size(64, 52),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        tapTargetSize: small ? MaterialTapTargetSize.shrinkWrap : null,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(small ? 13 : 18),
        ),
        textStyle: TextStyle(
          fontSize: small ? 13 : 15,
          fontWeight: FontWeight.w800,
        ),
      ),
      // Nut lon: Row chiem het be ngang (neu co cho).
      child: Row(
        mainAxisSize: small ? MainAxisSize.min : MainAxisSize.max,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              Opacity(opacity: spinning ? 0 : 1, child: Text(widget.label)),
              if (spinning)
                SizedBox.square(
                  dimension: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: foreground,
                  ),
                ),
            ],
          ),
        ],
      ),
    );

    if (small) return button;
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: _sideMargin(context),
        vertical: 6,
      ),
      child: button,
    );
  }
}

/// O nhap co nhan phia tren.
class AppField extends StatefulWidget {
  const AppField({
    super.key,
    required this.label,
    required this.controller,
    this.hint,
    this.errorText,
    this.suffixText,
    this.maxLines = 1,
    this.obscure = false,
    this.keyboardType,
    this.onChanged,
  });

  final String label;
  final TextEditingController controller;
  final String? hint;

  /// Cau bao loi mau do duoi o.
  final String? errorText;

  /// Chu o cuoi o, vi du "đ" hoac "phút".
  final String? suffixText;
  final int maxLines;

  /// O mat khau, co nut con mat.
  final bool obscure;
  final TextInputType? keyboardType;
  final ValueChanged<String>? onChanged;

  @override
  State<AppField> createState() => _AppFieldState();
}

class _AppFieldState extends State<AppField> {
  bool _hidden = true;

  @override
  Widget build(BuildContext context) {
    final side = _sideMargin(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(side, 0, side, 12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.label,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: AppColors.textMuted,
            ),
          ),
          const SizedBox(height: 6),
          TextField(
            controller: widget.controller,
            obscureText: widget.obscure && _hidden,
            maxLines: widget.obscure ? 1 : widget.maxLines,
            keyboardType: widget.keyboardType,
            onChanged: widget.onChanged,
            decoration: InputDecoration(
              hintText: widget.hint,
              errorText: widget.errorText,
              errorMaxLines: 3,
              suffixText: widget.suffixText,
              floatingLabelBehavior: FloatingLabelBehavior.always,
              suffixIcon: widget.obscure
                  ? IconButton(
                      tooltip: _hidden ? 'Hiện mật khẩu' : 'Ẩn mật khẩu',
                      icon: Icon(
                        _hidden ? Icons.visibility : Icons.visibility_off,
                      ),
                      onPressed: () => setState(() => _hidden = !_hidden),
                    )
                  : null,
            ),
          ),
        ],
      ),
    );
  }
}

/// The nen trang bo goc. Co [onTap] thi bam duoc.
class AppCard extends StatelessWidget {
  const AppCard({super.key, required this.child, this.onTap});

  final Widget child;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final side = _sideMargin(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(side, 0, side, 10),
      child: Material(
        color: AppColors.card,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(
            color: AppColors.cobalt.withValues(alpha: 0.16),
            width: 1.5,
          ),
        ),
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            // Row rong giup the luon rong het be ngang.
            child: Stack(children: [const Row(), child]),
          ),
        ),
      ),
    );
  }
}

/// Dong tieu de dau man hinh.
class ScreenHeader extends StatelessWidget {
  const ScreenHeader(
    this.title, {
    super.key,
    this.onReload,
    this.showLogout = false,
    this.showBack = false,
  });

  final String title;
  final VoidCallback? onReload;
  final bool showLogout;
  final bool showBack;

  Future<void> _logout(BuildContext context) async {
    final navigator = Navigator.of(context);
    await Session.clear();
    navigator.pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (_) => const LoginScreen()),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 56,
      child: Padding(
        padding: EdgeInsets.only(left: showBack ? 4 : 16, right: 4),
        child: Row(
          children: [
            if (showBack)
              IconButton(
                tooltip: 'Quay lại',
                icon: const Icon(Icons.arrow_back),
                onPressed: () => Navigator.maybePop(context),
              ),
            Expanded(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.w800,
                  color: AppColors.ink,
                ),
              ),
            ),
            if (onReload != null)
              IconButton(
                tooltip: 'Tải lại',
                icon: const Icon(Icons.refresh),
                onPressed: onReload,
              ),
            if (showLogout)
              IconButton(
                tooltip: 'Đăng xuất',
                icon: const Icon(Icons.logout),
                onPressed: () => _logout(context),
              ),
          ],
        ),
      ),
    );
  }
}

/// Nhan trang thai lich hen, vi du StatusChip(a.status).
class StatusChip extends StatelessWidget {
  const StatusChip(this.status, {super.key});

  final String status;

  @override
  Widget build(BuildContext context) {
    final (background, foreground, border) = switch (status) {
      AppointmentStatus.booked => (
        AppColors.primarySoft,
        AppColors.ink,
        const Color(0xFF93C5FD),
      ),
      AppointmentStatus.arrived => (
        const Color(0xFFFEF3C7),
        const Color(0xFF7C2D12),
        const Color(0xFFFCD34D),
      ),
      AppointmentStatus.cutting => (
        const Color(0xFFFFE8E2),
        const Color(0xFFB8381E),
        AppColors.coral,
      ),
      AppointmentStatus.done => (
        const Color(0xFFDCFCE7),
        AppColors.success,
        const Color(0xFF86EFAC),
      ),
      AppointmentStatus.cancelled => (
        const Color(0xFFFEE2E2),
        const Color(0xFF991B1B),
        const Color(0xFFFCA5A5),
      ),
      _ => (
        const Color(0xFFE5E7EB),
        const Color(0xFF1F2937),
        const Color(0xFFD1D5DB),
      ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 2),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(
              color: foreground,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 5),
          Text(
            AppointmentStatus.label(status),
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: foreground,
            ),
          ),
        ],
      ),
    );
  }
}

/// Chu thuong hieu NHOM8 HAIR STUDIO.
class AppLogo extends StatelessWidget {
  const AppLogo({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text.rich(
          TextSpan(
            text: 'NHOM8',
            children: [
              TextSpan(
                text: '✳',
                style: TextStyle(color: AppColors.coral),
              ),
            ],
          ),
          style: TextStyle(
            fontSize: 34,
            fontWeight: FontWeight.w900,
            color: AppColors.cobalt,
          ),
        ),
        Text(
          'HAIR STUDIO',
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w800,
            letterSpacing: 2,
            color: AppColors.ink,
          ),
        ),
      ],
    );
  }
}

/// Hien thong bao ngan o cuoi man hinh.
void showMessage(BuildContext context, String text) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));
}

/// Hoi lai truoc khi lam. Tra ve true neu nguoi dung dong y.
Future<bool> confirmDialog(
  BuildContext context,
  String text, {
  String okLabel = 'Xóa',
  String cancelLabel = 'Hủy',
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      content: Text(text, style: const TextStyle(fontSize: 16)),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, false),
          child: Text(cancelLabel),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(dialogContext, true),
          child: Text(okLabel),
        ),
      ],
    ),
  );
  return result ?? false;
}
