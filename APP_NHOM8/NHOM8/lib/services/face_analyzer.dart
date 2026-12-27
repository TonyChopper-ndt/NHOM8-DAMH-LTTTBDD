// Do hinh dang khuon mat:
// - Google ML Kit (chay tren may) tim khuon mat va ve vien mat.
// - App tinh ty le tren vien mat roi xep vao 5 dang theo nguong co dinh.
// Ket qua la UOC LUONG, khong phai mo hinh duoc huan luyen de phan loai mat.
import 'dart:isolate';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter/foundation.dart' show debugPrint;
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';

import '../models/ai_models.dart';

class FaceAnalyzer {
  FaceDetector? _detector;
  bool _closed = false;

  /// Tra ve khuon mat ro nhat trong anh, null neu khong thay mat nao
  /// (hoac da goi close).
  Future<FaceScan?> scan(PhotoPixels photo) async {
    // NV21 can chieu rong, chieu cao chan.
    final width = photo.width & ~1;
    final height = photo.height & ~1;
    final bytes = await _runNv21(photo, width, height);
    // Man hinh dong trong luc doi anh: khong tao bo do moi nua.
    if (_closed) return null;

    final detector = _detector ??= FaceDetector(
      options: FaceDetectorOptions(
        enableContours: true,
        enableLandmarks: true,
        performanceMode: FaceDetectorMode.accurate,
        minFaceSize: 0.15,
      ),
    );
    final List<Face> faces;
    try {
      faces = await detector.processImage(
        InputImage.fromBytes(
          bytes: bytes,
          metadata: InputImageMetadata(
            size: Size(width.toDouble(), height.toDouble()),
            rotation: InputImageRotation.rotation0deg,
            format: InputImageFormat.nv21,
            bytesPerRow: width,
          ),
        ),
      );
    } catch (e) {
      if (_closed) return null;
      debugPrint('ML Kit: $e');
      throw const AiException('ML Kit không chạy được trên máy này.');
    }
    if (_closed || faces.isEmpty) return null;

    // Uu tien mat co vien, roi den mat lon nhat.
    double score(Face f) =>
        f.boundingBox.width * f.boundingBox.height +
        (f.contours[FaceContourType.face] == null ? 0 : 1e9);
    final face = faces.reduce((a, b) => score(a) >= score(b) ? a : b);

    Offset? eye(FaceLandmarkType type) {
      final p = face.landmarks[type]?.position;
      return p == null ? null : Offset(p.x.toDouble(), p.y.toDouble());
    }

    return FaceScan(
      box: face.boundingBox,
      contour: [
        for (final p
            in face.contours[FaceContourType.face]?.points ??
                const <math.Point<int>>[])
          Offset(p.x.toDouble(), p.y.toDouble()),
      ],
      leftEye: eye(FaceLandmarkType.leftEye),
      rightEye: eye(FaceLandmarkType.rightEye),
      yaw: face.headEulerAngleY ?? 0,
      pitch: face.headEulerAngleX ?? 0,
    );
  }

  Future<void> close() async {
    _closed = true;
    final detector = _detector;
    _detector = null;
    await detector?.close();
  }
}

Future<Uint8List> _runNv21(PhotoPixels photo, int width, int height) =>
    Isolate.run(() => rgbaToNv21(photo, width, height));

/// Doi RGBA sang NV21 (dinh dang anh ML Kit nhan tren Android).
Uint8List rgbaToNv21(PhotoPixels photo, int width, int height) {
  final out = Uint8List(width * height * 3 ~/ 2);
  var uv = width * height;
  for (var y = 0; y < height; y++) {
    for (var x = 0; x < width; x++) {
      final rgb = photo.rgbAt(x, y);
      final r = rgb >> 16, g = (rgb >> 8) & 0xFF, b = rgb & 0xFF;
      final luma = (77 * r + 150 * g + 29 * b) >> 8;
      out[y * width + x] = luma;
      if (y.isEven && x.isEven) {
        out[uv++] = (((r - luma) * 182 >> 8) + 128).clamp(0, 255); // V
        out[uv++] = (((b - luma) * 144 >> 8) + 128).clamp(0, 255); // U
      }
    }
  }
  return out;
}

// ---------------------------------------------------------------- Tinh toan

/// Dau quay qua muc nay (do) thi so do tren anh khong con dung.
const double kMaxHeadAngle = 20;

/// Cau nhac neu khong do duoc dang mat, null neu do duoc.
String? faceProblem(FaceScan face) {
  if (face.contour.length < 20) {
    return 'Không thấy rõ viền khuôn mặt. Hãy chụp gần hơn và đủ sáng.';
  }
  if (face.yaw.abs() > kMaxHeadAngle || face.pitch.abs() > kMaxHeadAngle) {
    return 'Mặt đang quay nghiêng. Hãy nhìn thẳng vào máy ảnh.';
  }
  return null;
}

/// Goc nghieng dau tinh theo duong noi hai mat (radian).
double eyeRoll(Offset? first, Offset? second) {
  if (first == null || second == null) return 0;
  var d = second - first;
  if (d.dx < 0) d = -d;
  return math.atan2(d.dy, d.dx);
}

/// Do ba ty le tren vien mat, sau khi xoay cho dau dung thang.
FaceMeasure? measureFace(List<Offset> contour, {double roll = 0}) {
  if (contour.length < 8) return null;
  final cos = math.cos(-roll), sin = math.sin(-roll);
  final points = [
    for (final p in contour)
      Offset(p.dx * cos - p.dy * sin, p.dx * sin + p.dy * cos),
  ];
  var top = points.first.dy, bottom = points.first.dy;
  for (final p in points) {
    top = math.min(top, p.dy);
    bottom = math.max(bottom, p.dy);
  }
  final length = bottom - top;
  double widthAt(double t) => _widthAt(points, top + length * t);

  var cheek = 0.0;
  for (var t = 0.3; t <= 0.6; t += 0.05) {
    cheek = math.max(cheek, widthAt(t));
  }
  if (cheek <= 0 || length <= 0) return null;
  return FaceMeasure(
    lengthToWidth: length / cheek,
    jawToWidth: widthAt(0.8) / cheek,
    foreheadToWidth: widthAt(0.2) / cheek,
  );
}

/// Be rong cua da giac tai do cao [y]: khoang cach giao diem xa nhat.
double _widthAt(List<Offset> polygon, double y) {
  double? left, right;
  for (var i = 0; i < polygon.length; i++) {
    final a = polygon[i], b = polygon[(i + 1) % polygon.length];
    if ((a.dy - y) * (b.dy - y) > 0 || a.dy == b.dy) continue;
    final x = a.dx + (b.dx - a.dx) * (y - a.dy) / (b.dy - a.dy);
    left = left == null ? x : math.min(left, x);
    right = right == null ? x : math.max(right, x);
  }
  return left == null ? 0 : right! - left;
}

/// Bang nguong (cong ty tu dat, chua hieu chinh tren du lieu that).
FaceShape classifyShape(FaceMeasure m) {
  if (m.lengthToWidth >= 1.45) return FaceShape.long;
  if (m.lengthToWidth <= 1.18) {
    return m.jawToWidth >= 0.82 ? FaceShape.square : FaceShape.round;
  }
  if (m.jawToWidth >= 0.84) return FaceShape.square;
  if (m.jawToWidth <= 0.70 && m.foreheadToWidth - m.jawToWidth >= 0.14) {
    return FaceShape.heart;
  }
  return FaceShape.oval;
}

/// Dang mat kem dang "sat ranh gioi" (xe dich nhe so do thi ra dang khac).
FaceShapeResult shapeOf(FaceMeasure m) {
  final shape = classifyShape(m);
  const d = 0.03;
  for (final (length, jaw) in const [(d, 0.0), (-d, 0.0), (0.0, d), (0.0, -d)]) {
    final other = classifyShape(
      FaceMeasure(
        lengthToWidth: m.lengthToWidth + length,
        jawToWidth: m.jawToWidth + jaw,
        foreheadToWidth: m.foreheadToWidth,
      ),
    );
    if (other != shape) return FaceShapeResult(shape, m, near: other);
  }
  return FaceShapeResult(shape, m);
}
