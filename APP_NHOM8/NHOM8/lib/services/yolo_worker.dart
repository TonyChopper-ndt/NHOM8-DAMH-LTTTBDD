// YOLOv8n (mo hinh co san, 80 lop COCO) chi dung de TIM NGUOI trong anh
// va trong khung hinh camera. Mo hinh khong nhan dien kieu toc.
// Chay trong isolate rieng de man hinh khong bi giat.
import 'dart:async';
import 'dart:isolate';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter/foundation.dart' show debugPrint;
import 'package:flutter/services.dart' show rootBundle;
import 'package:tflite_flutter/tflite_flutter.dart';

import '../models/ai_models.dart';

/// Ten tep cu, ben trong la YOLOv8n goc.
const String kYoloModelAsset = 'assets/models/yolov8n.tflite';

/// Duoi nguong nay coi nhu khong thay nguoi.
const double kPersonThreshold = 0.45;

/// Mot khung hinh camera dang YUV (chua xoay).
class CameraFrame {
  const CameraFrame({
    required this.width,
    required this.height,
    required this.planes,
    required this.rowStrides,
    required this.pixelStrides,
    required this.rotation,
  });

  final int width;
  final int height;
  final List<Uint8List> planes;
  final List<int> rowStrides;
  final List<int> pixelStrides;

  /// Can xoay theo chieu kim dong ho bao nhieu do de anh dung dung.
  final int rotation;

  int get uprightWidth => rotation % 180 == 0 ? width : height;
  int get uprightHeight => rotation % 180 == 0 ? height : width;

  /// Mau 0xRRGGBB tai diem (x, y) cua anh sau khi xoay.
  int rgbAt(int x, int y) {
    final (sx, sy) = switch (rotation) {
      90 => (y, height - 1 - x),
      180 => (width - 1 - x, height - 1 - y),
      270 => (width - 1 - y, x),
      _ => (x, y),
    };
    final luma = _at(0, sy * rowStrides[0] + sx, 0);
    var u = 0;
    var v = 0;
    if (planes.length >= 3) {
      final row = sy >> 1;
      final column = sx >> 1;
      u = _at(1, row * rowStrides[1] + column * pixelStrides[1], 128) - 128;
      v = _at(2, row * rowStrides[2] + column * pixelStrides[2], 128) - 128;
    } else {
      // NV21 mot khoi: phan Y roi den cac cap V, U.
      final i = rowStrides[0] * height + (sy >> 1) * rowStrides[0] + (sx & ~1);
      v = _at(0, i, 128) - 128;
      u = _at(0, i + 1, 128) - 128;
    }
    final r = (luma + ((359 * v) >> 8)).clamp(0, 255);
    final g = (luma - ((88 * u + 183 * v) >> 8)).clamp(0, 255);
    final b = (luma + ((454 * u) >> 8)).clamp(0, 255);
    return (r << 16) | (g << 8) | b;
  }

  int _at(int plane, int index, int fallback) =>
      index < planes[plane].length ? planes[plane][index] : fallback;
}

/// Tim "person" trong dau ra YOLOv8 [84, anchors]: 4 hang khung + 80 hang lop,
/// lop 0 la nguoi. [content] la phan anh that trong o vuong dau vao.
/// Tra ve nguoi ro va lon nhat, hoac null neu khong thay.
PersonDetection? decodeYoloPerson(
  Float32List output, {
  required int anchors,
  required int inputSize,
  required Rect content,
  double threshold = kPersonThreshold,
}) {
  Rect? best;
  var bestScore = 0.0;
  var bestRank = 0.0;
  for (var a = 0; a < anchors; a++) {
    final score = output[4 * anchors + a];
    if (score < threshold) continue;
    var cx = output[a];
    var cy = output[anchors + a];
    var w = output[2 * anchors + a];
    var h = output[3 * anchors + a];
    // Co ban xuat toa do 0..1, co ban xuat theo diem anh.
    if (w <= 1.5 && h <= 1.5) {
      cx *= inputSize;
      cy *= inputSize;
      w *= inputSize;
      h *= inputSize;
    }
    final rank = score * math.sqrt(math.max(0, w * h));
    if (rank > bestRank) {
      bestRank = rank;
      bestScore = score;
      best = Rect.fromCenter(center: Offset(cx, cy), width: w, height: h);
    }
  }
  if (best == null) return null;

  double x(double v) => ((v - content.left) / content.width).clamp(0.0, 1.0);
  double y(double v) => ((v - content.top) / content.height).clamp(0.0, 1.0);
  return PersonDetection(
    Rect.fromLTRB(x(best.left), y(best.top), x(best.right), y(best.bottom)),
    bestScore,
  );
}

/// Isolate giu mo hinh YOLO suot thoi gian man hinh con mo.
class YoloWorker {
  final ReceivePort _replies = ReceivePort();
  final Map<int, Completer<PersonDetection?>> _pending = {};
  Future<SendPort>? _starting;
  SendPort? _commands;
  int _nextId = 0;
  bool _disposed = false;

  Future<PersonDetection?> detectPhoto(PhotoPixels photo) => _detect(photo);

  Future<PersonDetection?> detectFrame(CameraFrame frame) => _detect(frame);

  Future<PersonDetection?> _detect(Object image) async {
    if (_disposed) return null;
    final SendPort commands;
    try {
      commands = await (_starting ??= _start());
    } catch (e) {
      debugPrint('YOLOv8n: $e');
      throw const AiException('Không tải được mô hình YOLOv8n trên máy này.');
    }
    if (_disposed) return null;
    final id = _nextId++;
    final completer = Completer<PersonDetection?>();
    _pending[id] = completer;
    commands.send((id, image));
    return completer.future;
  }

  Future<SendPort> _start() async {
    final asset = await rootBundle.load(kYoloModelAsset);
    final model = asset.buffer.asUint8List(
      asset.offsetInBytes,
      asset.lengthInBytes,
    );
    final ready = Completer<SendPort>();
    _replies.listen((message) {
      if (message is SendPort) {
        _commands = message;
        // Man hinh da dong trong luc dang nap mo hinh.
        if (_disposed) {
          message.send(null);
          _replies.close();
        }
        ready.complete(message);
      } else if (message is String) {
        ready.completeError(AiException(message));
      } else {
        final (id, result, error) = message as (int, PersonDetection?, String?);
        final completer = _pending.remove(id);
        if (error == null) {
          completer?.complete(result);
        } else {
          completer?.completeError(AiException('YOLOv8n bị lỗi: $error'));
        }
      }
    });
    await Isolate.spawn(_yoloMain, (_replies.sendPort, model));
    return ready.future;
  }

  void dispose() {
    _disposed = true;
    for (final completer in _pending.values) {
      completer.complete(null);
    }
    _pending.clear();
    // null: bao isolate dong mo hinh roi tu thoat. Neu dang nap thi viec nay
    // duoc lam khi nap xong.
    final commands = _commands;
    if (commands != null) {
      commands.send(null);
      _replies.close();
    } else if (_starting == null) {
      _replies.close();
    }
  }
}

/// Chay trong isolate.
void _yoloMain((SendPort, Uint8List) boot) {
  final (replies, model) = boot;
  final Interpreter interpreter;
  try {
    final options = InterpreterOptions()..threads = 4;
    interpreter = Interpreter.fromBuffer(model, options: options);
    options.delete();
  } catch (e) {
    replies.send('$e');
    return;
  }
  final size = interpreter.getInputTensor(0).shape[1]; // [1, 512, 512, 3]
  final anchors = interpreter.getOutputTensor(0).shape[2]; // [1, 84, 5376]
  final input = Float32List(size * size * 3);

  final commands = ReceivePort();
  replies.send(commands.sendPort);
  commands.listen((message) {
    if (message == null) {
      interpreter.close();
      commands.close();
      return;
    }
    final (id, image) = message as (int, Object);
    try {
      final content = _fillInput(image, input, size);
      interpreter.runInference([input.buffer.asUint8List()]);
      final bytes = Uint8List.fromList(interpreter.getOutputTensor(0).data);
      final result = decodeYoloPerson(
        bytes.buffer.asFloat32List(),
        anchors: anchors,
        inputSize: size,
        content: content,
      );
      replies.send((id, result, null));
    } catch (e) {
      replies.send((id, null, '$e'));
    }
  });
}

/// Thu nho anh vao o vuong, giu ty le, phan du to xam (letterbox).
/// Tra ve vung chua anh that trong o vuong.
Rect _fillInput(Object image, Float32List input, int size) {
  final (width, height, rgbAt) = switch (image) {
    PhotoPixels p => (p.width, p.height, p.rgbAt),
    CameraFrame f => (f.uprightWidth, f.uprightHeight, f.rgbAt),
    _ => throw ArgumentError('Loai anh khong ho tro'),
  };
  final scale = size / math.max(width, height);
  final contentWidth = (width * scale).round();
  final contentHeight = (height * scale).round();
  final left = (size - contentWidth) ~/ 2;
  final top = (size - contentHeight) ~/ 2;

  input.fillRange(0, input.length, 114 / 255);
  for (var dy = 0; dy < contentHeight; dy++) {
    final y = ((dy + 0.5) / scale).floor().clamp(0, height - 1);
    var i = ((top + dy) * size + left) * 3;
    for (var dx = 0; dx < contentWidth; dx++) {
      final x = ((dx + 0.5) / scale).floor().clamp(0, width - 1);
      final rgb = rgbAt(x, y);
      input[i++] = (rgb >> 16) / 255;
      input[i++] = ((rgb >> 8) & 0xFF) / 255;
      input[i++] = (rgb & 0xFF) / 255;
    }
  }
  return Rect.fromLTWH(
    left.toDouble(),
    top.toDouble(),
    contentWidth.toDouble(),
    contentHeight.toDouble(),
  );
}
