// Doi tien, gio, ngay thanh chu de hien len man hinh.

/// formatMoney(100000) -> "100.000 đ"
String formatMoney(num amount) {
  final digits = amount.round().abs().toString();
  final buffer = StringBuffer(amount < 0 ? '-' : '');
  for (var i = 0; i < digits.length; i++) {
    // Cu 3 chu so (dem tu phai sang) thi them dau cham.
    if (i > 0 && (digits.length - i) % 3 == 0) buffer.write('.');
    buffer.write(digits[i]);
  }
  return '$buffer đ';
}

/// formatTime -> "14:05"
String formatTime(DateTime time) => '${_two(time.hour)}:${_two(time.minute)}';

/// formatDate -> "27/12/2026"
String formatDate(DateTime date) =>
    '${_two(date.day)}/${_two(date.month)}/${date.year}';

String _two(int value) => value.toString().padLeft(2, '0');
