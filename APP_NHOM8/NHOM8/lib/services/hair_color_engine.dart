// Xu ly toc tren anh, chay hoan toan tren dien thoai:
// - TensorFlow Lite (mo hinh selfie multiclass 256x256) tach vung toc.
// - Do do dai, do phong, mau toc so voi khuon mat.
// - To mau nhuom mo phong len vung toc.
import 'dart:isolate';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show debugPrint;
import 'package:flutter/services.dart' show rootBundle;
import 'package:image/image.dart' as img;
import 'package:tflite_flutter/tflite_flutter.dart';

import '../models/ai_models.dart';

const String kSegmenterAsset = 'assets/models/hair_segmenter.tflite';

/// Canh lon nhat cua anh dem di phan tich.
const int kMaxPhotoSide = 1024;

/// Vung toc nho hon muc nay (so voi vung anh) thi coi nhu khong thay toc.
const double kMinHairRatio = 0.015;

// ---------------------------------------------------------------- Doc anh

/// Giai ma JPG/PNG, xoay theo EXIF, thu nho. Chay ngoai luong giao dien.
Future<PhotoPixels> decodePhoto(Uint8List bytes) =>
    Isolate.run(() => decodePhotoSync(bytes));

PhotoPixels decodePhotoSync(Uint8List bytes) {
  img.Image? image;
  try {
    image = img.decodeImage(bytes);
  } catch (_) {
    image = null;
  }
  if (image == null) {
    throw const AiException(
      'Không đọc được ảnh này. Hãy chọn ảnh JPG hoặc PNG khác.',
    );
  }
  image = img.bakeOrientation(image);
  final longest = math.max(image.width, image.height);
  if (longest > kMaxPhotoSide) {
    image = img.copyResize(
      image,
      width: image.width >= image.height ? kMaxPhotoSide : null,
      height: image.height > image.width ? kMaxPhotoSide : null,
      interpolation: img.Interpolation.average,
    );
  }
  image = image.convert(format: img.Format.uint8, numChannels: 4, alpha: 255);
  return PhotoPixels(
    image.width,
    image.height,
    image.getBytes(order: img.ChannelOrder.rgba),
  );
}

/// Doi RGBA thanh anh cua Flutter de ve len man hinh.
Future<ui.Image> toUiImage(Uint8List rgba, int width, int height) async {
  final buffer = await ui.ImmutableBuffer.fromUint8List(rgba);
  final descriptor = ui.ImageDescriptor.raw(
    buffer,
    width: width,
    height: height,
    pixelFormat: ui.PixelFormat.rgba8888,
  );
  final codec = await descriptor.instantiateCodec();
  final frame = await codec.getNextFrame();
  codec.dispose();
  descriptor.dispose();
  buffer.dispose();
  return frame.image;
}

// ---------------------------------------------------------------- Tach toc

Uint8List? _segmenterModel;

/// Tach toc trong [region] cua anh (bo trong: ca anh).
Future<HairMask> segmentHair(PhotoPixels photo, {ui.Rect? region}) async {
  var model = _segmenterModel;
  if (model == null) {
    final asset = await rootBundle.load(kSegmenterAsset);
    model = _segmenterModel = asset.buffer.asUint8List(
      asset.offsetInBytes,
      asset.lengthInBytes,
    );
  }
  final area =
      region ??
      ui.Rect.fromLTWH(0, 0, photo.width.toDouble(), photo.height.toDouble());
  try {
    return await _runSegmenter(model, photo, area);
  } catch (e) {
    debugPrint('TensorFlow Lite (tach toc): $e');
    throw const AiException('Mô hình tách tóc không chạy được trên máy này.');
  }
}

// Ham rieng de isolate chi nhan dung nhung gi can gui.
Future<HairMask> _runSegmenter(
  Uint8List model,
  PhotoPixels photo,
  ui.Rect area,
) => Isolate.run(() => _segment(model, photo, area));

HairMask _segment(Uint8List model, PhotoPixels photo, ui.Rect area) {
  final options = InterpreterOptions()..threads = 4;
  final interpreter = Interpreter.fromBuffer(model, options: options);
  try {
    final size = interpreter.getInputTensor(0).shape[1]; // [1, 256, 256, 3]
    final channels = interpreter.getOutputTensor(0).shape[3]; // [.., 6]
    final input = sampleRegion(photo, area, size);
    interpreter.runInference([input.buffer.asUint8List()]);
    final bytes = Uint8List.fromList(interpreter.getOutputTensor(0).data);
    return readSegmentation(
      bytes.buffer.asFloat32List(),
      input,
      area,
      channels: channels,
    );
  } finally {
    interpreter.close();
    options.delete();
  }
}

/// Lay [area] cua anh, keo ve size x size, gia tri 0..1.
/// Moi o lay trung binh 4 diem de bot rang cua.
Float32List sampleRegion(PhotoPixels photo, ui.Rect area, int size) {
  final input = Float32List(size * size * 3);
  final stepX = area.width / size;
  final stepY = area.height / size;
  var i = 0;
  for (var y = 0; y < size; y++) {
    for (var x = 0; x < size; x++) {
      var r = 0, g = 0, b = 0;
      for (final dy in const [0.25, 0.75]) {
        final sy = (area.top + (y + dy) * stepY).floor().clamp(
          0,
          photo.height - 1,
        );
        for (final dx in const [0.25, 0.75]) {
          final sx = (area.left + (x + dx) * stepX).floor().clamp(
            0,
            photo.width - 1,
          );
          final rgb = photo.rgbAt(sx, sy);
          r += rgb >> 16;
          g += (rgb >> 8) & 0xFF;
          b += rgb & 0xFF;
        }
      }
      input[i++] = r / 1020;
      input[i++] = g / 1020;
      input[i++] = b / 1020;
    }
  }
  return input;
}

/// Doc dau ra cua mo hinh (diem tho cua 6 lop) thanh lop thang va
/// xac suat toc (softmax), kem mau trung binh cua toc.
HairMask readSegmentation(
  Float32List logits,
  Float32List input,
  ui.Rect region, {
  int channels = 6,
}) {
  final pixels = input.length ~/ 3;
  final size = math.sqrt(pixels).round();
  final classes = Uint8List(pixels);
  final prob = Float32List(pixels);
  final luma = Uint8List(pixels);
  var red = 0.0, green = 0.0, blue = 0.0, weight = 0.0;

  for (var i = 0; i < pixels; i++) {
    final base = i * channels;
    var best = 0;
    for (var c = 1; c < channels; c++) {
      if (logits[base + c] > logits[base + best]) best = c;
    }
    final top = logits[base + best];
    var sum = 0.0;
    for (var c = 0; c < channels; c++) {
      sum += math.exp(logits[base + c] - top);
    }
    final p = math.exp(logits[base + HairMask.hairClass] - top) / sum;
    classes[i] = best;
    prob[i] = p;

    final r = input[i * 3], g = input[i * 3 + 1], b = input[i * 3 + 2];
    luma[i] = ((0.299 * r + 0.587 * g + 0.114 * b) * 255).round().clamp(0, 255);
    if (p > 0.8) {
      red += r * p;
      green += g * p;
      blue += b * p;
      weight += p;
    }
  }

  int mean(double v) => weight == 0 ? 0 : (v / weight * 255).round();
  return HairMask(
    region: region,
    size: size,
    classes: classes,
    hairProb: prob,
    luma: luma,
    red: mean(red),
    green: mean(green),
    blue: mean(blue),
  );
}

// ---------------------------------------------------------------- Do toc

/// Vung dua vao mo hinh tach toc: quanh khuon mat (ML Kit), gioi han trong
/// khung nguoi YOLO tim duoc, gan vuong de anh it bi meo.
ui.Rect hairRegion(ui.Rect face, ui.Rect? person, int width, int height) {
  final image = ui.Rect.fromLTWH(0, 0, width.toDouble(), height.toDouble());
  var area = ui.Rect.fromLTRB(
    face.center.dx - face.width * 1.7,
    face.top - face.height * 0.9,
    face.center.dx + face.width * 1.7,
    face.bottom + face.height * 1.6,
  );
  if (person != null) {
    final body = ui.Rect.fromLTRB(
      person.left * width,
      person.top * height,
      person.right * width,
      person.bottom * height,
    ).inflate(width * 0.08);
    // Khung nguoi sai (khong chua mat) thi bo qua.
    if (body.contains(face.center)) area = area.intersect(body);
  }
  area = area.expandToInclude(face).intersect(image);
  if (area.width < area.height * 0.8) {
    final extra = (area.height * 0.8 - area.width) / 2;
    area = ui.Rect.fromLTRB(
      area.left - extra,
      area.top,
      area.right + extra,
      area.bottom,
    );
  }
  return area.intersect(image);
}

/// Do toc so voi khuon mat [face] (diem anh tren anh goc).
/// Tra ve null neu khong co du toc de do.
HairMeasure? measureHair(HairMask mask, ui.Rect face) {
  final size = mask.size;
  final region = mask.region;
  final cellWidth = region.width / size;
  final cellHeight = region.height / size;
  final faceHeight = face.height;
  final faceWidth = face.width;

  var hairArea = 0.0;
  double? hairTop, hairBottom;
  var sideHair = 0, sideTotal = 0;
  var fringeHair = 0, fringeTotal = 0;
  var leftTop = 0, rightTop = 0;

  for (var row = 0; row < size; row++) {
    final y = region.top + (row + 0.5) * cellHeight;
    var rowHair = 0;
    for (var column = 0; column < size; column++) {
      final x = region.left + (column + 0.5) * cellWidth;
      final isHair = mask.classes[row * size + column] == HairMask.hairClass;

      // Dai hai ben mat, ngang mat - tai.
      if (y >= face.top + faceHeight * 0.35 &&
          y <= face.top + faceHeight * 0.75 &&
          ((x >= face.left - faceWidth * 0.25 && x < face.left) ||
              (x > face.right && x <= face.right + faceWidth * 0.25))) {
        sideTotal++;
        if (isHair) sideHair++;
      }
      // Dai tran.
      if (y >= face.top &&
          y <= face.top + faceHeight * 0.18 &&
          (x - face.center.dx).abs() <= faceWidth * 0.3) {
        fringeTotal++;
        if (isHair) fringeHair++;
      }
      if (!isHair) continue;
      rowHair++;
      if (y < face.top + faceHeight * 0.1) {
        x < face.center.dx ? leftTop++ : rightTop++;
      }
    }
    hairArea += rowHair * cellWidth * cellHeight;
    // Bo qua hang chi co vai o le (nhieu).
    if (rowHair * cellWidth >= faceWidth * 0.04) {
      hairTop ??= y;
      hairBottom = y;
    }
  }

  if (hairTop == null || hairArea < faceWidth * faceHeight * 0.08) return null;

  final belowChin = (hairBottom! - face.bottom) / faceHeight;
  final length = belowChin <= -0.2
      ? HairLength.short
      : belowChin <= 0.45
      ? HairLength.medium
      : HairLength.long;
  final crown = leftTop + rightTop;
  return HairMeasure(
    length: length,
    belowChin: belowChin,
    topVolume: math.max(0, (face.top - hairTop) / faceHeight),
    sideCoverage: sideTotal == 0 ? 0 : sideHair / sideTotal,
    fringe: fringeTotal == 0 ? 0 : fringeHair / fringeTotal,
    imbalance: crown == 0 ? 0 : (leftTop - rightTop).abs() / crown,
  );
}

/// Ten mau toc uoc luong tu mau trung binh (anh huong boi anh sang).
String describeHairColor(int red, int green, int blue) {
  final high = math.max(red, math.max(green, blue));
  final low = math.min(red, math.min(green, blue));
  final value = high / 255;
  final saturation = high == 0 ? 0.0 : (high - low) / high;
  var hue = 0.0;
  if (high != low) {
    final d = (high - low).toDouble();
    if (high == red) {
      hue = 60 * ((green - blue) / d % 6);
    } else if (high == green) {
      hue = 60 * ((blue - red) / d + 2);
    } else {
      hue = 60 * ((red - green) / d + 4);
    }
  }

  if (value < 0.24) return 'Đen';
  if (saturation < 0.16) {
    if (value > 0.65) return 'Bạc, bạch kim';
    return value > 0.38 ? 'Xám khói' : 'Đen';
  }
  if (hue >= 340 || hue < 10) return 'Đỏ';
  if (hue >= 250) return 'Tím, hồng';
  if (hue >= 70) return 'Xanh';
  if (value < 0.38) return 'Nâu đậm';
  return value < 0.65 ? 'Nâu' : 'Nâu sáng, vàng';
}

// ---------------------------------------------------------------- Nhuom mau

/// Do phu toc (0..255) cho tung diem anh goc. Phong mask 256x256 len co chu y
/// do sang (joint bilateral) de vien mau bam sat vien toc.
Future<Uint8List> buildHairAlpha(PhotoPixels photo, HairMask mask) =>
    Isolate.run(() => buildHairAlphaSync(photo, mask));

Uint8List buildHairAlphaSync(PhotoPixels photo, HairMask mask) {
  final alpha = Uint8List(photo.width * photo.height);
  final size = mask.size;
  final region = mask.region;
  final scaleX = size / region.width;
  final scaleY = size / region.height;
  final similar = Float32List(256);
  for (var d = 0; d < 256; d++) {
    similar[d] = math.exp(-d * d / (2 * 24 * 24)) + 0.001;
  }

  final left = region.left.floor().clamp(0, photo.width);
  final right = region.right.ceil().clamp(0, photo.width);
  final top = region.top.floor().clamp(0, photo.height);
  final bottom = region.bottom.ceil().clamp(0, photo.height);

  for (var y = top; y < bottom; y++) {
    final my = (y + 0.5 - region.top) * scaleY - 0.5;
    final y0 = my.floor().clamp(0, size - 1);
    final y1 = math.min(y0 + 1, size - 1);
    final wy = (my - y0).clamp(0.0, 1.0);
    for (var x = left; x < right; x++) {
      final mx = (x + 0.5 - region.left) * scaleX - 0.5;
      final x0 = mx.floor().clamp(0, size - 1);
      final x1 = math.min(x0 + 1, size - 1);
      final wx = (mx - x0).clamp(0.0, 1.0);

      final p00 = mask.hairProb[y0 * size + x0];
      final p10 = mask.hairProb[y0 * size + x1];
      final p01 = mask.hairProb[y1 * size + x0];
      final p11 = mask.hairProb[y1 * size + x1];
      // Ca 4 o deu khong phai toc: khoi tinh.
      if (p00 < 0.05 && p10 < 0.05 && p01 < 0.05 && p11 < 0.05) continue;

      final rgb = photo.rgbAt(x, y);
      final luma =
          (77 * (rgb >> 16) + 150 * ((rgb >> 8) & 0xFF) + 29 * (rgb & 0xFF)) >>
          8;
      final w00 =
          (1 - wx) * (1 - wy) * similar[(luma - mask.luma[y0 * size + x0]).abs()];
      final w10 =
          wx * (1 - wy) * similar[(luma - mask.luma[y0 * size + x1]).abs()];
      final w01 =
          (1 - wx) * wy * similar[(luma - mask.luma[y1 * size + x0]).abs()];
      final w11 = wx * wy * similar[(luma - mask.luma[y1 * size + x1]).abs()];
      final total = w00 + w10 + w01 + w11;
      if (total <= 0) continue;
      final p = (p00 * w00 + p10 * w10 + p01 * w01 + p11 * w11) / total;
      final t = ((p - 0.3) / 0.45).clamp(0.0, 1.0);
      alpha[y * photo.width + x] = (t * t * (3 - 2 * t) * 255).round();
    }
  }
  return alpha;
}

/// Anh da nhuom o do dam toi da. Do dam tren man hinh chinh bang do trong suot.
Future<Uint8List> recolorHair(
  PhotoPixels photo,
  Uint8List alpha,
  HairDyePreset preset,
) => _runRecolor(
  photo,
  alpha,
  (preset.color.r * 255).round(),
  (preset.color.g * 255).round(),
  (preset.color.b * 255).round(),
  preset.lift,
);

Future<Uint8List> _runRecolor(
  PhotoPixels photo,
  Uint8List alpha,
  int r,
  int g,
  int b,
  double lift,
) => Isolate.run(() => recolorHairSync(photo, alpha, r, g, b, lift));

/// Doi mau trong khong gian CIE LAB: doi sac do (a, b) sang mau moi va dich
/// do sang trung binh cua toc, nen van giu duoc tung lon toc sang toi.
Uint8List recolorHairSync(
  PhotoPixels photo,
  Uint8List alpha,
  int red,
  int green,
  int blue,
  double lift,
) {
  final source = photo.rgba;
  final output = Uint8List.fromList(source);

  var lightSum = 0.0, weight = 0.0;
  for (var i = 0; i < alpha.length; i++) {
    if (alpha[i] < 128) continue;
    final p = i * 4;
    lightSum += _toLab(source[p], source[p + 1], source[p + 2]).$1;
    weight++;
  }
  if (weight == 0) return output;
  final meanLight = lightSum / weight;
  final target = _toLab(red, green, blue);
  final shift = (target.$1 - meanLight) * lift;

  for (var i = 0; i < alpha.length; i++) {
    final a = alpha[i];
    if (a == 0) continue;
    final p = i * 4;
    final lab = _toLab(source[p], source[p + 1], source[p + 2]);
    final rgb = _fromLab(
      (lab.$1 + shift).clamp(0.0, 100.0),
      lab.$2 + (target.$2 - lab.$2) * 0.85,
      lab.$3 + (target.$3 - lab.$3) * 0.85,
    );
    final k = a / 255;
    output[p] = (source[p] + (rgb.$1 - source[p]) * k).round();
    output[p + 1] = (source[p + 1] + (rgb.$2 - source[p + 1]) * k).round();
    output[p + 2] = (source[p + 2] + (rgb.$3 - source[p + 2]) * k).round();
  }
  return output;
}

final Float64List _linear = Float64List.fromList(
  List.generate(256, (i) {
    final c = i / 255;
    return c <= 0.04045
        ? c / 12.92
        : math.pow((c + 0.055) / 1.055, 2.4).toDouble();
  }),
);

(double, double, double) _toLab(int r, int g, int b) {
  double f(double t) =>
      t > 0.008856 ? math.pow(t, 1 / 3).toDouble() : 7.787 * t + 16 / 116;
  final lr = _linear[r], lg = _linear[g], lb = _linear[b];
  final fx = f((0.4125 * lr + 0.3576 * lg + 0.1804 * lb) / 0.95047);
  final fy = f(0.2127 * lr + 0.7152 * lg + 0.0722 * lb);
  final fz = f((0.0193 * lr + 0.1192 * lg + 0.9503 * lb) / 1.08883);
  return (116 * fy - 16, 500 * (fx - fy), 200 * (fy - fz));
}

(int, int, int) _fromLab(double l, double a, double b) {
  double f(double t) => t > 6 / 29 ? t * t * t : 0.12842 * (t - 4 / 29);
  final fy = (l + 16) / 116;
  final x = 0.95047 * f(fy + a / 500);
  final y = f(fy);
  final z = 1.08883 * f(fy - b / 200);

  int srgb(double c) {
    final v = c <= 0.0031308
        ? 12.92 * c
        : 1.055 * math.pow(c, 1 / 2.4) - 0.055;
    return (v * 255).round().clamp(0, 255);
  }

  return (
    srgb(3.2405 * x - 1.5371 * y - 0.4985 * z),
    srgb(-0.9693 * x + 1.8760 * y + 0.0416 * z),
    srgb(0.0556 * x - 0.2040 * y + 1.0572 * z),
  );
}
