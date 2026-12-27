// Khung tai du lieu dung chung cho cac man hinh.
import 'dart:async';

// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import 'app_widgets.dart';
import 'services/api_client.dart';

/// Gan vao MaterialApp de ApiView biet khi nao nguoi dung quay lai man hinh.
final RouteObserver<PageRoute<dynamic>> routeObserver =
    RouteObserver<PageRoute<dynamic>>();

/// Tai du lieu bang [load] roi ve bang [builder].
///
/// - Dang tai: hien vong quay.
/// - Loi: bo du lieu cu, hien cau bao loi va nut "Thu lai".
/// - Mat ket noi (hoac may chu loi 500): 5 giay tu thu lai.
/// - Tu tai lai khi doi [reloadKey], khi quay lai man, khi mo lai app.
class ApiView<T> extends StatefulWidget {
  const ApiView({
    super.key,
    this.reloadKey,
    required this.load,
    this.isEmpty,
    this.emptyText = 'Chưa có dữ liệu',
    this.onLoaded,
    required this.builder,
  });

  /// Doi gia tri nay thi du lieu duoc tai lai.
  final Object? reloadKey;
  final Future<T> Function() load;
  final bool Function(T data)? isEmpty;
  final String emptyText;

  /// Goi sau khi tai xong (duoc phep setState).
  final void Function(T data)? onLoaded;
  final Widget Function(BuildContext context, T data) builder;

  @override
  State<ApiView<T>> createState() => _ApiViewState<T>();
}

class _ApiViewState<T> extends State<ApiView<T>>
    with RouteAware, WidgetsBindingObserver {
  static const Duration _retryDelay = Duration(seconds: 5);

  T? _data;
  bool _hasData = false;
  ApiException? _error;
  bool _loading = false;
  int _latest = 0; // so thu tu lan tai moi nhat
  Timer? _retry;
  PageRoute<dynamic>? _route;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _load();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (route is PageRoute<dynamic> && route != _route) {
      _route = route;
      routeObserver.subscribe(this, route);
    }
  }

  @override
  void didUpdateWidget(ApiView<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.reloadKey != widget.reloadKey) _load();
  }

  /// Man hinh phia tren vua dong, man nay hien lai.
  @override
  void didPopNext() => _load();

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _retryNow();
    } else if (state == AppLifecycleState.paused) {
      _retry?.cancel();
    }
  }

  @override
  void dispose() {
    _retry?.cancel();
    routeObserver.unsubscribe(this);
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// Tu thu lai, chi khi man nay dang o tren cung.
  void _retryNow() {
    if (!mounted) return;
    if (_route == null || _route!.isCurrent) {
      _load();
    } else if (_error != null) {
      _scheduleRetry(_error!);
    }
  }

  void _scheduleRetry(ApiException error) {
    _retry?.cancel();
    if (error.statusCode == 0 || error.statusCode == 500) {
      _retry = Timer(_retryDelay, _retryNow);
    }
  }

  Future<void> _load() async {
    _retry?.cancel();
    final number = ++_latest;
    setState(() => _loading = true);
    try {
      final data = await widget.load();
      // Bo ket qua cua lan tai cu, hoac khi da roi man.
      if (!mounted || number != _latest) return;
      setState(() {
        _data = data;
        _hasData = true;
        _error = null;
        _loading = false;
      });
      if (widget.onLoaded != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted && number == _latest) widget.onLoaded?.call(data);
        });
        WidgetsBinding.instance.scheduleFrame();
      }
    } catch (e, stack) {
      if (!mounted || number != _latest) return;
      final ApiException error;
      if (e is ApiException) {
        error = e;
      } else {
        // Thuong la loi code (vi du sai ten truong). Xem chi tiet o cua so Run.
        debugPrint('ApiView: $e\n$stack');
        error = const ApiException('Không đọc được dữ liệu.', -1);
      }
      setState(() {
        _data = null;
        _hasData = false;
        _error = error;
        _loading = false;
      });
      _scheduleRetry(error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final error = _error;
    if (error != null) {
      return Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                error.statusCode == 0
                    ? 'Không kết nối được máy chủ. Đang thử lại...'
                    : error.message,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              AppButton(
                label: 'Thử lại',
                secondary: true,
                small: true,
                onPressed: _loading ? null : _load,
              ),
              const SizedBox(height: 12),
              SizedBox.square(
                dimension: 20,
                child: _loading
                    ? const CircularProgressIndicator(strokeWidth: 2)
                    : null,
              ),
            ],
          ),
        ),
      );
    }

    if (!_hasData) return const Center(child: CircularProgressIndicator());

    final data = _data as T;
    final Widget content = widget.isEmpty?.call(data) ?? false
        ? Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(widget.emptyText, textAlign: TextAlign.center),
            ),
          )
        : widget.builder(context, data);

    // Dang tai lai: giu du lieu, them vach nho phia tren.
    return Stack(
      fit: StackFit.passthrough,
      children: [
        content,
        if (_loading)
          const Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: LinearProgressIndicator(minHeight: 2),
          ),
      ],
    );
  }
}
