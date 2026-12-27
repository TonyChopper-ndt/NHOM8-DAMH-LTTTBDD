// Cac kieu du lieu dung chung cho phan AI (tu van kieu toc, thu mau).
import 'dart:typed_data';
import 'dart:ui';

/// Loi cua phan AI. [message] la cau tieng Viet de hien len man hinh.
class AiException implements Exception {
  const AiException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Anh da giai ma va xoay dung chieu. Moi diem anh 4 byte: R, G, B, A.
class PhotoPixels {
  const PhotoPixels(this.width, this.height, this.rgba);

  final int width;
  final int height;
  final Uint8List rgba;

  /// Mau cua diem (x, y) dang 0xRRGGBB.
  int rgbAt(int x, int y) {
    final i = (y * width + x) * 4;
    return (rgba[i] << 16) | (rgba[i + 1] << 8) | rgba[i + 2];
  }
}

/// Ket qua YOLOv8n: khung nguoi, toa do 0..1 so voi anh.
class PersonDetection {
  const PersonDetection(this.box, this.confidence);

  final Rect box;
  final double confidence;
}

/// Ket qua do mat cua ML Kit, toa do la diem anh tren anh goc.
class FaceScan {
  const FaceScan({
    required this.box,
    required this.contour,
    this.leftEye,
    this.rightEye,
    this.yaw = 0,
    this.pitch = 0,
  });

  final Rect box;

  /// Vien khuon mat (khoang 36 diem), rong neu ML Kit khong ve duoc.
  final List<Offset> contour;
  final Offset? leftEye;
  final Offset? rightEye;

  /// Goc quay trai/phai va ngua/cui cua dau (do).
  final double yaw;
  final double pitch;

  /// Khung sat mat: lay theo vien mat neu co.
  Rect get faceRect {
    if (contour.isEmpty) return box;
    var rect = Rect.fromPoints(contour.first, contour.first);
    for (final p in contour) {
      rect = rect.expandToInclude(Rect.fromPoints(p, p));
    }
    return rect;
  }
}

enum FaceShape {
  oval('Trái xoan'),
  round('Tròn'),
  square('Vuông'),
  long('Dài'),
  heart('Trái tim');

  const FaceShape(this.label);

  final String label;
}

/// Ba ty le do tren vien mat, deu chia cho chieu rong o go ma.
class FaceMeasure {
  const FaceMeasure({
    required this.lengthToWidth,
    required this.jawToWidth,
    required this.foreheadToWidth,
  });

  final double lengthToWidth;
  final double jawToWidth;
  final double foreheadToWidth;
}

class FaceShapeResult {
  const FaceShapeResult(this.shape, this.measure, {this.near});

  final FaceShape shape;

  /// Dang mat thu hai neu so do nam sat ranh gioi.
  final FaceShape? near;
  final FaceMeasure measure;
}

/// Ket qua tach vung cua TensorFlow Lite tren luoi size x size.
class HairMask {
  const HairMask({
    required this.region,
    required this.size,
    required this.classes,
    required this.hairProb,
    required this.luma,
    required this.red,
    required this.green,
    required this.blue,
  });

  /// So lop toc trong mo hinh selfie multiclass.
  static const int hairClass = 1;

  /// Vung anh goc (diem anh) da dua vao mo hinh.
  final Rect region;
  final int size;

  /// Lop thang o moi o: 0 nen, 1 toc, 2 da than, 3 da mat, 4 ao, 5 khac.
  final Uint8List classes;
  final Float32List hairProb;

  /// Do sang cua anh dua vao mo hinh, dung de lam net vien toc.
  final Uint8List luma;

  /// Mau trung binh cua toc (0..255).
  final int red;
  final int green;
  final int blue;

  /// Ty le o la toc tren toan vung.
  double get hairRatio {
    var count = 0;
    for (final c in classes) {
      if (c == hairClass) count++;
    }
    return classes.isEmpty ? 0 : count / classes.length;
  }
}

enum HairLength {
  short('Ngắn'),
  medium('Ngang cằm đến vai'),
  long('Dài qua vai');

  const HairLength(this.label);

  final String label;
}

/// So do toc so voi khuon mat (don vi: chieu cao mat).
class HairMeasure {
  const HairMeasure({
    required this.length,
    required this.belowChin,
    required this.topVolume,
    required this.sideCoverage,
    required this.fringe,
    required this.imbalance,
  });

  final HairLength length;

  /// Duoi toc thap hon cam bao nhieu (am: toc ket thuc phia tren cam).
  final double belowChin;

  /// Do cao phan toc phia tren tran.
  final double topVolume;

  /// Phan toc che hai ben mat, ngang tai (0..1).
  final double sideCoverage;

  /// Phan toc che tran (0..1).
  final double fringe;

  /// Do lech toc giua hai ben dinh dau (0..1).
  final double imbalance;
}

/// Nhom kieu toc de goi y. Khach tu chon, app khong doan gioi tinh.
enum StyleGroup {
  male('Kiểu nam'),
  female('Kiểu nữ');

  const StyleGroup(this.label);

  final String label;
}

class StyleSuggestion {
  const StyleSuggestion(this.name, this.reason);

  final String name;
  final String reason;
}

/// Mot mau nhuom. [lift] la muc keo do sang cua toc ve do sang cua mau moi.
class HairDyePreset {
  const HairDyePreset(this.name, this.color, this.lift);

  final String name;
  final Color color;
  final double lift;
}

const List<HairDyePreset> kHairDyePresets = [
  HairDyePreset('Nâu hạt dẻ', Color(0xFF6D4C3D), 0.50),
  HairDyePreset('Nâu tây', Color(0xFF8A6240), 0.55),
  HairDyePreset('Nâu khói', Color(0xFF6B6661), 0.62),
  HairDyePreset('Nâu mật ong', Color(0xFFA87232), 0.65),
  HairDyePreset('Đỏ rượu vang', Color(0xFF7A1F2B), 0.55),
  HairDyePreset('Đỏ cherry', Color(0xFF9E2A3B), 0.60),
  HairDyePreset('Xanh đen khói', Color(0xFF243E5C), 0.35),
  HairDyePreset('Rêu khói', Color(0xFF3E5641), 0.58),
  HairDyePreset('Tím khói', Color(0xFF6D4C7D), 0.62),
  HairDyePreset('Xám bạch kim', Color(0xFF8C9099), 0.85),
];

/// Anh chan dung mau trong app, de thu khi khong co camera.
const List<String> kSamplePhotos = [
  'assets/images/sample_hair_1.png',
  'assets/images/sample_hair_2.png',
];
