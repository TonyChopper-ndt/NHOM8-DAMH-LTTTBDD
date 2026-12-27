// Dia chi API.
class ApiConfig {
  /// Dung Conveyor (dien thoai that) thi dan URL vao day,
  /// vi du: 'https://abc.conveyor.cloud/api'.
  /// De rong: may ao Android goi API tren may tinh qua 10.0.2.2.
  static String customBaseUrl = '';

  static String get baseUrl {
    final url = customBaseUrl.trim();
    if (url.isEmpty) return 'http://10.0.2.2:5190/api';
    return url.endsWith('/') ? url.substring(0, url.length - 1) : url;
  }
}
