// Thu mau nhuom tren anh. Chay tren dien thoai, khong goi API:
// TensorFlow Lite tach vung toc, app to mau len vung do.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import '../app_theme.dart';
import '../app_widgets.dart';
import '../models/ai_models.dart';
import '../services/hair_color_engine.dart';

/// Mo thu vien anh. Tra ve null neu nguoi dung khong chon.
Future<Uint8List?> pickGalleryPhoto() async {
  try {
    final file = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 1600,
      maxHeight: 1600,
      imageQuality: 92,
    );
    return await file?.readAsBytes();
  } on PlatformException {
    throw const AiException('Không mở được thư viện ảnh trên máy này.');
  }
}

Future<Uint8List> loadSamplePhoto(String asset) async {
  final data = await rootBundle.load(asset);
  return data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
}

/// Hang nut chon anh mau.
class SamplePhotoRow extends StatelessWidget {
  const SamplePhotoRow({super.key, required this.onPick});

  /// null thi khong bam duoc.
  final void Function(String asset)? onPick;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          const Expanded(
            child: Text(
              'Dùng ảnh mẫu',
              style: TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
          for (var i = 0; i < kSamplePhotos.length; i++)
            Padding(
              padding: const EdgeInsets.only(left: 10),
              child: Semantics(
                button: true,
                label: 'Ảnh mẫu ${i + 1}',
                child: InkWell(
                  onTap: onPick == null
                      ? null
                      : () => onPick!(kSamplePhotos[i]),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.asset(
                      kSamplePhotos[i],
                      width: 54,
                      height: 68,
                      fit: BoxFit.cover,
                      cacheWidth: 160,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class HairColorScreen extends StatefulWidget {
  const HairColorScreen({super.key, this.initialPhoto});

  /// Anh dang xem o man tu van (neu mo tu do).
  final Uint8List? initialPhoto;

  @override
  State<HairColorScreen> createState() => _HairColorScreenState();
}

class _HairColorScreenState extends State<HairColorScreen> {
  PhotoPixels? _photo;
  Uint8List? _alpha;
  ui.Image? _original;

  /// Anh da nhuom cua tung mau, tinh mot lan roi giu lai.
  final Map<HairDyePreset, ui.Image> _dyed = {};
  HairDyePreset _preset = kHairDyePresets.first;
  double _intensity = 0.75;
  double _split = 0.5;
  bool _busy = false;
  String? _error;

  /// Tang moi lan doi anh, de bo ket qua cua anh cu.
  int _run = 0;

  @override
  void initState() {
    super.initState();
    final bytes = widget.initialPhoto;
    if (bytes != null) _open(() async => bytes);
  }

  @override
  void dispose() {
    _run++;
    _clearImages();
    super.dispose();
  }

  void _clearImages() {
    _original?.dispose();
    _original = null;
    for (final image in _dyed.values) {
      image.dispose();
    }
    _dyed.clear();
    _photo = null;
    _alpha = null;
  }

  Future<void> _open(Future<Uint8List?> Function() source) async {
    final Uint8List? bytes;
    try {
      bytes = await source();
    } on AiException catch (e) {
      if (mounted) showMessage(context, e.message);
      return;
    }
    if (bytes == null || !mounted) return;

    final run = ++_run;
    setState(() {
      _clearImages();
      _busy = true;
      _error = null;
    });
    try {
      final photo = await decodePhoto(bytes);
      final mask = await segmentHair(photo);
      if (mask.hairRatio < kMinHairRatio) {
        throw const AiException(
          'Không thấy rõ tóc trong ảnh này. Hãy chọn ảnh chân dung đủ sáng, '
          'thấy rõ mái tóc.',
        );
      }
      final alpha = await buildHairAlpha(photo, mask);
      final original = await toUiImage(photo.rgba, photo.width, photo.height);
      if (!mounted || run != _run) {
        original.dispose();
        return;
      }
      _photo = photo;
      _alpha = alpha;
      _original = original;
      await _dye(_preset);
    } on AiException catch (e) {
      if (mounted && run == _run) setState(() => _error = e.message);
    } catch (e, stack) {
      debugPrint('Thu mau toc: $e\n$stack');
      if (mounted && run == _run) {
        setState(() => _error = 'Không xử lý được ảnh này trên máy.');
      }
    } finally {
      if (mounted && run == _run) setState(() => _busy = false);
    }
  }

  Future<void> _dye(HairDyePreset preset) async {
    setState(() => _preset = preset);
    final photo = _photo, alpha = _alpha;
    if (photo == null || alpha == null || _dyed.containsKey(preset)) return;
    final run = _run;
    final rgba = await recolorHair(photo, alpha, preset);
    final image = await toUiImage(rgba, photo.width, photo.height);
    if (!mounted || run != _run || _dyed.containsKey(preset)) {
      image.dispose();
      return;
    }
    setState(() => _dyed[preset] = image);
  }

  @override
  Widget build(BuildContext context) {
    final original = _original;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const ScreenHeader('Thử màu tóc', showBack: true),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.only(bottom: 20),
                children: [
                  if (original != null) ...[
                    _compare(original),
                    _swatches(),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Row(
                        children: [
                          const Text('Độ đậm'),
                          Expanded(
                            child: Slider(
                              value: _intensity,
                              onChanged: (v) => setState(() => _intensity = v),
                            ),
                          ),
                          Text('${(_intensity * 100).round()}%'),
                        ],
                      ),
                    ),
                    const Padding(
                      padding: EdgeInsets.fromLTRB(16, 0, 16, 12),
                      child: Text(
                        'Màu mô phỏng, thợ sẽ tư vấn khi xem tóc',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ] else
                    const Padding(
                      padding: EdgeInsets.fromLTRB(16, 4, 16, 12),
                      child: Text(
                        'Chọn một ảnh chân dung thấy rõ mái tóc. Ảnh chỉ xử lý '
                        'trên điện thoại, không gửi đi đâu.',
                        style: TextStyle(color: AppColors.textSecondary),
                      ),
                    ),
                  if (_busy)
                    const Padding(
                      padding: EdgeInsets.all(20),
                      child: Column(
                        children: [
                          CircularProgressIndicator(),
                          SizedBox(height: 8),
                          Text('Đang tách tóc bằng TensorFlow Lite...'),
                        ],
                      ),
                    ),
                  if (_error != null)
                    AppCard(
                      child: Text(
                        _error!,
                        style: const TextStyle(color: AppColors.error),
                      ),
                    ),
                  AppButton(
                    label: 'CHỌN ẢNH',
                    secondary: true,
                    onPressed: _busy ? null : () => _open(pickGalleryPhoto),
                  ),
                  const SizedBox(height: 8),
                  SamplePhotoRow(
                    onPick: _busy
                        ? null
                        : (asset) => _open(() => loadSamplePhoto(asset)),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Ben trai vach la anh goc, ben phai la anh da nhuom. Keo de so sanh.
  Widget _compare(ui.Image original) {
    final dyed = _dyed[_preset];
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxHeight: 420),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: AspectRatio(
            aspectRatio: original.width / original.height,
            child: LayoutBuilder(
              builder: (context, box) {
                void drag(Offset at) => setState(
                  () => _split = (at.dx / box.maxWidth).clamp(0.0, 1.0),
                );
                return GestureDetector(
                  onTapDown: (d) => drag(d.localPosition),
                  onHorizontalDragUpdate: (d) => drag(d.localPosition),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        RawImage(image: original, fit: BoxFit.fill),
                        if (dyed != null)
                          ClipRect(
                            clipper: _RightPart(_split),
                            child: Opacity(
                              opacity: _intensity,
                              child: RawImage(image: dyed, fit: BoxFit.fill),
                            ),
                          )
                        else
                          const Center(child: CircularProgressIndicator()),
                        Positioned(
                          left: box.maxWidth * _split - 1,
                          top: 0,
                          bottom: 0,
                          width: 2,
                          child: const ColoredBox(color: Colors.white),
                        ),
                        const Positioned(left: 8, top: 8, child: _Tag('Trước')),
                        const Positioned(right: 8, top: 8, child: _Tag('Sau')),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _swatches() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            _preset.name,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              for (final p in kHairDyePresets)
                Semantics(
                  button: true,
                  selected: p == _preset,
                  label: p.name,
                  child: GestureDetector(
                    onTap: () => _dye(p),
                    child: Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: p.color,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: p == _preset
                              ? AppColors.coral
                              : AppColors.divider,
                          width: p == _preset ? 4 : 2,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Cat lay phan ben phai vach so sanh.
class _RightPart extends CustomClipper<Rect> {
  const _RightPart(this.split);

  final double split;

  @override
  Rect getClip(Size size) =>
      Rect.fromLTRB(size.width * split, 0, size.width, size.height);

  @override
  bool shouldReclip(_RightPart old) => old.split != split;
}

class _Tag extends StatelessWidget {
  const _Tag(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.ink.withValues(alpha: 0.75),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: AppColors.ivory,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
