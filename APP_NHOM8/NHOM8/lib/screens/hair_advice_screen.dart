// Tu van kieu toc, mot luong duy nhat:
// quay camera hoac chon anh -> YOLOv8n tim nguoi -> ML Kit do khuon mat ->
// TensorFlow Lite tach toc -> bang quy tac goi y kieu -> dat lich.
// Tat ca chay tren dien thoai, khong goi API, anh khong gui di dau.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'dart:async';
import 'dart:typed_data';
import 'dart:ui' as ui;

import '../app_theme.dart';
import '../app_widgets.dart';
import '../models/ai_models.dart';
import '../services/face_analyzer.dart';
import '../services/hair_color_engine.dart';
import '../services/hair_style_rules.dart';
import '../services/yolo_worker.dart';
import 'booking_screen.dart';
import 'hair_camera_screen.dart';
import 'hair_color_screen.dart';

class HairAdviceScreen extends StatefulWidget {
  const HairAdviceScreen({super.key});

  @override
  State<HairAdviceScreen> createState() => _HairAdviceScreenState();
}

class _HairAdviceScreenState extends State<HairAdviceScreen> {
  final YoloWorker _yolo = YoloWorker();
  final FaceAnalyzer _faceAnalyzer = FaceAnalyzer();

  Uint8List? _bytes;
  ui.Image? _image;
  ui.Image? _tint;
  PersonDetection? _person;
  FaceScan? _face;
  FaceShapeResult? _shape;
  HairMask? _mask;
  HairMeasure? _hair;
  StyleGroup _group = StyleGroup.male;

  /// Buoc dang lam, null la khong ban.
  String? _step;

  /// Khong phan tich duoc (khong thay nguoi, mat...).
  String? _problem;

  /// Co mat nhung khong do duoc dang mat.
  String? _faceNote;
  bool _done = false;

  bool _showPerson = true;
  bool _showFace = true;
  bool _showHair = true;

  /// Tang moi lan phan tich anh moi, de bo ket qua cua anh cu.
  int _run = 0;

  @override
  void dispose() {
    _run++;
    _image?.dispose();
    _tint?.dispose();
    _yolo.dispose();
    unawaited(_faceAnalyzer.close());
    super.dispose();
  }

  /// Xoa het ket qua cu truoc khi phan tich anh moi.
  void _clear() {
    _image?.dispose();
    _tint?.dispose();
    _image = null;
    _tint = null;
    _person = null;
    _face = null;
    _shape = null;
    _mask = null;
    _hair = null;
    _problem = null;
    _faceNote = null;
    _done = false;
  }

  Future<void> _openCamera() async {
    final bytes = await Navigator.push<Uint8List>(
      context,
      MaterialPageRoute<Uint8List>(
        builder: (_) => HairCameraScreen(yolo: _yolo),
      ),
    );
    if (bytes != null && mounted) await _analyze(bytes);
  }

  Future<void> _pick(Future<Uint8List?> Function() source) async {
    final Uint8List? bytes;
    try {
      bytes = await source();
    } on AiException catch (e) {
      if (mounted) showMessage(context, e.message);
      return;
    }
    if (bytes != null && mounted) await _analyze(bytes);
  }

  Future<void> _analyze(Uint8List bytes) async {
    final run = ++_run;
    bool stale() => !mounted || run != _run;
    setState(() {
      _clear();
      _bytes = bytes;
      _step = 'Đang đọc ảnh...';
    });

    try {
      final photo = await decodePhoto(bytes);
      final image = await toUiImage(photo.rgba, photo.width, photo.height);
      if (stale()) return image.dispose();
      setState(() {
        _image = image;
        _step = 'YOLOv8n đang tìm người...';
      });

      final person = await _yolo.detectPhoto(photo);
      if (stale()) return;
      setState(() {
        _person = person;
        _step = 'ML Kit đang đo khuôn mặt...';
      });

      final face = await _faceAnalyzer.scan(photo);
      if (stale()) return;
      if (face == null) {
        setState(
          () => _problem = person == null
              ? 'Không thấy người trong ảnh.'
              : 'Không thấy khuôn mặt trong ảnh.',
        );
        return;
      }
      var note = faceProblem(face);
      final measure = note == null
          ? measureFace(
              face.contour,
              roll: eyeRoll(face.leftEye, face.rightEye),
            )
          : null;
      if (measure == null) note ??= 'Không đo được viền khuôn mặt.';
      setState(() {
        _face = face;
        _shape = measure == null ? null : shapeOf(measure);
        _faceNote = note;
        _step = 'TensorFlow Lite đang tách tóc...';
      });

      final mask = await segmentHair(
        photo,
        region: hairRegion(
          face.faceRect,
          person?.box,
          photo.width,
          photo.height,
        ),
      );
      final hair = measureHair(mask, face.faceRect);
      final tint = await _tintImage(mask);
      if (stale()) return tint.dispose();
      setState(() {
        _mask = mask;
        _tint = tint;
        _hair = hair;
        if (hair != null) _group = defaultGroup(hair.length);
        _done = true;
      });
    } on AiException catch (e) {
      if (!stale()) setState(() => _problem = e.message);
    } catch (e, stack) {
      debugPrint('Tu van kieu toc: $e\n$stack');
      if (!stale()) {
        setState(() => _problem = 'Không phân tích được ảnh này trên máy.');
      }
    } finally {
      if (!stale()) setState(() => _step = null);
    }
  }

  /// Lop mau tim trong suot len cac o la toc (chi de khach xem).
  Future<ui.Image> _tintImage(HairMask mask) {
    final rgba = Uint8List(mask.size * mask.size * 4);
    for (var i = 0; i < mask.classes.length; i++) {
      if (mask.classes[i] != HairMask.hairClass) continue;
      // Mau tim, da nhan san voi do trong alpha 130/255.
      rgba[i * 4] = 87;
      rgba[i * 4 + 1] = 31;
      rgba[i * 4 + 2] = 112;
      rgba[i * 4 + 3] = 130;
    }
    return toUiImage(rgba, mask.size, mask.size);
  }

  void _book(String style) {
    Navigator.push(
      context,
      MaterialPageRoute<void>(builder: (_) => BookingScreen(hairStyle: style)),
    );
  }

  void _openColor() {
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) =>
            HairColorScreen(initialPhoto: _hair == null ? null : _bytes),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final busy = _step != null;
    final image = _image;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            ScreenHeader('Tư vấn AI', showBack: Navigator.canPop(context)),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.only(bottom: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (image == null)
                      const Padding(
                        padding: EdgeInsets.fromLTRB(16, 4, 16, 8),
                        child: Text(
                          'Chụp hoặc chọn ảnh chân dung nhìn thẳng, thấy cả '
                          'mái tóc. App đo ngay trên điện thoại, ảnh không '
                          'được gửi đi đâu.',
                          style: TextStyle(color: AppColors.textSecondary),
                        ),
                      )
                    else
                      _photo(image),
                    if (busy)
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          children: [
                            const LinearProgressIndicator(),
                            const SizedBox(height: 8),
                            Text(_step!),
                          ],
                        ),
                      ),
                    if (_problem != null) _problemCard(_problem!),
                    if (_done) ..._results(),
                    AppButton(
                      label: 'QUAY CAMERA',
                      onPressed: busy ? null : _openCamera,
                    ),
                    AppButton(
                      label: 'CHỌN ẢNH CÓ SẴN',
                      secondary: true,
                      onPressed: busy ? null : () => _pick(pickGalleryPhoto),
                    ),
                    const SizedBox(height: 8),
                    SamplePhotoRow(
                      onPick: busy
                          ? null
                          : (asset) => _pick(() => loadSamplePhoto(asset)),
                    ),
                    const SizedBox(height: 14),
                    AppCard(
                      onTap: _openColor,
                      child: const Row(
                        children: [
                          Icon(Icons.palette_outlined, color: AppColors.cobalt),
                          SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Thử màu nhuộm trên ảnh',
                              style: TextStyle(fontWeight: FontWeight.w800),
                            ),
                          ),
                          Icon(Icons.chevron_right, color: AppColors.cobalt),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Anh kem cac lop "may da thay gi".
  Widget _photo(ui.Image image) {
    return Column(
      children: [
        ConstrainedBox(
          constraints: const BoxConstraints(maxHeight: 360),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: AspectRatio(
              aspectRatio: image.width / image.height,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: CustomPaint(
                  foregroundPainter: _FindingsPainter(
                    photoWidth: image.width,
                    person: _showPerson ? _person : null,
                    face: _showFace ? _face : null,
                    tint: _showHair ? _tint : null,
                    hairRegion: _mask?.region,
                  ),
                  child: RawImage(image: image, fit: BoxFit.fill),
                ),
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
          child: Wrap(
            spacing: 8,
            alignment: WrapAlignment.center,
            children: [
              if (_person != null)
                FilterChip(
                  label: Text(
                    'Người · YOLO ${(_person!.confidence * 100).round()}%',
                  ),
                  selected: _showPerson,
                  onSelected: (v) => setState(() => _showPerson = v),
                ),
              if (_face != null)
                FilterChip(
                  label: const Text('Mặt · ML Kit'),
                  selected: _showFace,
                  onSelected: (v) => setState(() => _showFace = v),
                ),
              if (_tint != null)
                FilterChip(
                  label: const Text('Tóc · TensorFlow Lite'),
                  selected: _showHair,
                  onSelected: (v) => setState(() => _showHair = v),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _problemCard(String problem) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Chưa xác định',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 4),
          Text(problem),
          const SizedBox(height: 4),
          const Text(
            'Hãy chụp lại: nhìn thẳng, đủ sáng, thấy cả khuôn mặt và mái tóc.',
            style: TextStyle(color: AppColors.textMuted),
          ),
        ],
      ),
    );
  }

  List<Widget> _results() {
    final shape = _shape;
    final hair = _hair;
    final mask = _mask;
    final suggestions = suggestStyles(
      shape: shape?.shape,
      length: hair?.length,
      group: _group,
    );
    return [
      AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Kết quả (ước lượng)',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 8),
            _Fact(
              'Khuôn mặt',
              shape == null
                  ? 'Chưa xác định'
                  : shape.near == null
                  ? shape.shape.label
                  : '${shape.shape.label} (gần ${shape.near!.label})',
            ),
            if (shape != null)
              _Note(
                'Số đo: dài/rộng ${shape.measure.lengthToWidth.toStringAsFixed(2)}'
                ' · hàm ${shape.measure.jawToWidth.toStringAsFixed(2)}'
                ' · trán ${shape.measure.foreheadToWidth.toStringAsFixed(2)}',
              ),
            if (_faceNote != null) _Note(_faceNote!),
            if (_person == null)
              const _Note(
                'YOLOv8n chưa nhận ra người trong ảnh, app đo theo khuôn mặt.',
              ),
            _Fact('Độ dài tóc', hair?.length.label ?? 'Chưa xác định'),
            if (hair != null && mask != null) ...[
              _Fact(
                'Màu tóc',
                describeHairColor(mask.red, mask.green, mask.blue),
                swatch: Color.fromARGB(255, mask.red, mask.green, mask.blue),
              ),
              _Fact(
                'Phần đỉnh',
                hair.topVolume >= 0.35
                    ? 'Dày, phồng'
                    : hair.topVolume >= 0.15
                    ? 'Vừa'
                    : 'Sát đầu',
              ),
              _Fact('Kiểu đang để', guessCurrentStyle(hair)),
            ] else
              const _Note(
                'Không thấy rõ tóc trong ảnh nên không đo được mái tóc.',
              ),
          ],
        ),
      ),
      if (shape == null || hair == null)
        const AppCard(
          child: Text(
            'Chưa đủ dữ liệu để gợi ý. Hãy chụp lại: nhìn thẳng, đủ sáng, '
            'thấy cả khuôn mặt và mái tóc.',
          ),
        )
      else ...[
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
          child: Row(
            children: [
              const Expanded(
                child: Text(
                  'Kiểu gợi ý',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
                ),
              ),
              for (final g in StyleGroup.values)
                Padding(
                  padding: const EdgeInsets.only(left: 8),
                  child: ChoiceChip(
                    label: Text(g.label),
                    selected: g == _group,
                    onSelected: (_) => setState(() => _group = g),
                  ),
                ),
            ],
          ),
        ),
        for (final s in suggestions)
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  s.name,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                    color: AppColors.cobalt,
                  ),
                ),
                const SizedBox(height: 4),
                Text(s.reason),
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerRight,
                  child: AppButton(
                    label: 'Đặt lịch kiểu này',
                    small: true,
                    onPressed: () => _book(s.name),
                  ),
                ),
              ],
            ),
          ),
      ],
    ];
  }
}

/// Mot dong "ten: gia tri" trong the ket qua.
class _Fact extends StatelessWidget {
  const _Fact(this.name, this.value, {this.swatch});

  final String name;
  final String value;
  final Color? swatch;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 108,
            child: Text(
              name,
              style: const TextStyle(color: AppColors.textMuted),
            ),
          ),
          if (swatch != null)
            Container(
              width: 16,
              height: 16,
              margin: const EdgeInsets.only(right: 6, top: 2),
              decoration: BoxDecoration(
                color: swatch,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.divider),
              ),
            ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
    );
  }
}

class _Note extends StatelessWidget {
  const _Note(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Text(
        text,
        style: const TextStyle(fontSize: 12.5, color: AppColors.textMuted),
      ),
    );
  }
}

/// Ve khung nguoi (YOLO), vien mat (ML Kit) va vung toc (TensorFlow Lite).
class _FindingsPainter extends CustomPainter {
  const _FindingsPainter({
    required this.photoWidth,
    this.person,
    this.face,
    this.tint,
    this.hairRegion,
  });

  final int photoWidth;
  final PersonDetection? person;
  final FaceScan? face;
  final ui.Image? tint;
  final Rect? hairRegion;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / photoWidth;
    Rect onScreen(Rect r) => Rect.fromLTRB(
      r.left * scale,
      r.top * scale,
      r.right * scale,
      r.bottom * scale,
    );

    if (tint != null && hairRegion != null) {
      canvas.drawImageRect(
        tint!,
        Rect.fromLTWH(0, 0, tint!.width.toDouble(), tint!.height.toDouble()),
        onScreen(hairRegion!),
        Paint()..filterQuality = FilterQuality.medium,
      );
    }
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5;
    if (person != null) {
      final box = person!.box;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTRB(
            box.left * size.width,
            box.top * size.height,
            box.right * size.width,
            box.bottom * size.height,
          ).deflate(2),
          const Radius.circular(14),
        ),
        line..color = AppColors.cobalt,
      );
    }
    if (face != null) {
      final points = [for (final p in face!.contour) p * scale];
      if (points.isEmpty) {
        canvas.drawRect(onScreen(face!.box), line..color = AppColors.coral);
      } else {
        canvas.drawPath(
          Path()..addPolygon(points, true),
          line..color = AppColors.coral,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_FindingsPainter old) =>
      old.person != person || old.face != face || old.tint != tint;
}
