// Quay camera truc tiep: YOLOv8n bao co thay nguoi trong khung hay chua,
// bam nut de chup mot tam dem di phan tich.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'dart:io';
import 'dart:typed_data';

import 'package:camera/camera.dart';

import '../app_theme.dart';
import '../app_widgets.dart';
import '../models/ai_models.dart';
import '../services/yolo_worker.dart';

/// Dong man hinh va tra ve anh vua chup (Uint8List), hoac null.
class HairCameraScreen extends StatefulWidget {
  const HairCameraScreen({super.key, required this.yolo});

  final YoloWorker yolo;

  @override
  State<HairCameraScreen> createState() => _HairCameraScreenState();
}

class _HairCameraScreenState extends State<HairCameraScreen>
    with WidgetsBindingObserver {
  List<CameraDescription> _cameras = const [];
  int _index = 0;
  CameraController? _controller;
  bool _capturing = false;

  /// Camera la tai nguyen dung chung cua ca app: mo, chup, dong xep hang trong
  /// mot chuoi (chung cho moi lan vao man). Neu khong, man cu dong cham se tat
  /// luon camera cua man moi.
  static Future<void> _queue = Future.value();

  /// Camera bi tat vi app roi man hinh, quay lai thi mo lai.
  bool _paused = false;
  String? _error;

  String _status = 'Đang tìm người...';
  bool _busyFrame = false;
  DateTime _lastFrame = DateTime.fromMillisecondsSinceEpoch(0);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _open();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _close();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.inactive && _controller != null) {
      _paused = true;
      _close();
      setState(() {});
    } else if (state == AppLifecycleState.resumed && _paused) {
      _paused = false;
      _open();
    }
  }

  static Future<void> _enqueue(Future<void> Function() job) {
    final result = _queue.then((_) => job());
    // Viec loi khong lam ket ca hang.
    _queue = result.catchError((Object _) {});
    return result;
  }

  void _close() {
    final old = _controller;
    _controller = null;
    if (old != null) _enqueue(old.dispose);
  }

  Future<void> _open() async {
    setState(() => _error = null);
    try {
      await _enqueue(_start);
    } catch (e) {
      debugPrint('Camera: $e');
      if (!mounted) return;
      setState(() {
        _error = e is CameraException && e.code.startsWith('CameraAccess')
            ? 'Bạn chưa cho phép dùng camera. Hãy bật quyền Camera cho NHOM8 '
                  'trong Cài đặt, hoặc quay lại và chọn ảnh có sẵn.'
            : 'Không mở được camera. Hãy thử lại, hoặc quay lại và chọn ảnh '
                  'có sẵn.';
      });
    }
  }

  /// Chi goi qua _enqueue.
  Future<void> _start() async {
    if (!mounted || _paused || _controller != null) return;
    if (_cameras.isEmpty) {
      _cameras = await availableCameras();
      final front = _cameras.indexWhere(
        (c) => c.lensDirection == CameraLensDirection.front,
      );
      if (front >= 0) _index = front;
    }
    if (_cameras.isEmpty) {
      throw CameraException('NoCamera', 'Khong co camera');
    }
    final controller = CameraController(
      _cameras[_index],
      ResolutionPreset.high,
      enableAudio: false,
      imageFormatGroup: ImageFormatGroup.yuv420,
    );
    try {
      // Buoc nay he thong hoi quyen camera.
      await controller.initialize();
      if (!mounted || _paused) {
        await controller.dispose();
        return;
      }
      setState(() => _controller = controller);
      await controller.startImageStream(_onFrame);
    } catch (_) {
      if (_controller == controller) _controller = null;
      await controller.dispose();
      rethrow;
    }
  }

  /// Moi 0,4 giay dua mot khung hinh cho YOLO, khong xep hang.
  Future<void> _onFrame(CameraImage image) async {
    final now = DateTime.now();
    if (_busyFrame ||
        _capturing ||
        now.difference(_lastFrame).inMilliseconds < 400) {
      return;
    }
    _busyFrame = true;
    _lastFrame = now;
    String status;
    try {
      final person = await widget.yolo.detectFrame(
        CameraFrame(
          width: image.width,
          height: image.height,
          planes: [
            for (final p in image.planes) Uint8List.fromList(p.bytes),
          ],
          rowStrides: [for (final p in image.planes) p.bytesPerRow],
          pixelStrides: [for (final p in image.planes) p.bytesPerPixel ?? 1],
          rotation: _cameras[_index].sensorOrientation,
        ),
      );
      status = person == null
          ? 'Chưa thấy người. Đưa mặt và tóc vào giữa khung.'
          : 'YOLOv8n đã thấy người (${(person.confidence * 100).round()}%)';
    } on AiException catch (e) {
      status = e.message;
    }
    _busyFrame = false;
    if (mounted) setState(() => _status = status);
  }

  Future<void> _capture() async {
    final controller = _controller;
    if (controller == null || _capturing) return;
    setState(() => _capturing = true);
    Uint8List? bytes;
    try {
      // Xep cung hang de camera khong bi dong giua luc dang chup.
      await _enqueue(() async {
        if (_controller != controller) return;
        if (controller.value.isStreamingImages) {
          await controller.stopImageStream();
        }
        try {
          final file = await controller.takePicture().timeout(
            const Duration(seconds: 10),
          );
          bytes = await file.readAsBytes();
          // Khong giu anh khuon mat lai tren may.
          try {
            await File(file.path).delete();
          } on FileSystemException {
            // Tep tam, he thong se tu don.
          }
        } finally {
          if (bytes == null && _controller == controller) {
            await controller.startImageStream(_onFrame);
          }
        }
      });
    } catch (e) {
      debugPrint('Camera: $e');
    }
    // Nguoi dung da bam quay lai trong luc chup: khong dong them man nao nua.
    if (!mounted || !(ModalRoute.of(context)?.isCurrent ?? false)) return;
    if (bytes != null) {
      Navigator.pop(context, bytes);
      return;
    }
    showMessage(context, 'Chụp không được, hãy thử lại.');
    setState(() => _capturing = false);
  }

  Future<void> _switchCamera() async {
    if (_cameras.length < 2 || _controller == null || _capturing) return;
    _close();
    setState(() {
      _index = (_index + 1) % _cameras.length;
      _status = 'Đang tìm người...';
    });
    await _open();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const ScreenHeader('Quay camera', showBack: true),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Center(
                  child: _error != null
                      ? Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(_error!, textAlign: TextAlign.center),
                            const SizedBox(height: 12),
                            AppButton(
                              label: 'Thử lại',
                              secondary: true,
                              small: true,
                              onPressed: _open,
                            ),
                          ],
                        )
                      : controller == null
                      ? const CircularProgressIndicator()
                      : ClipRRect(
                          borderRadius: BorderRadius.circular(20),
                          child: CameraPreview(controller),
                        ),
                ),
              ),
            ),
            if (controller != null) ...[
              Padding(
                padding: const EdgeInsets.all(8),
                child: Text(
                  _status,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    color: AppColors.cobalt,
                  ),
                ),
              ),
              Row(
                children: [
                  Expanded(
                    child: AppButton(
                      label: _capturing ? 'ĐANG CHỤP...' : 'CHỤP VÀ PHÂN TÍCH',
                      onPressed: _capturing ? null : _capture,
                    ),
                  ),
                  if (_cameras.length > 1)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: IconButton(
                        tooltip: 'Đổi camera',
                        icon: const Icon(Icons.cameraswitch),
                        onPressed: _switchCamera,
                      ),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
