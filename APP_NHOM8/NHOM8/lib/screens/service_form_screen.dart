// QL-02 Them / sua dich vu.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../app_widgets.dart';
import '../models/service_model.dart';
import '../services/api_client.dart';
import '../services/service_service.dart';

class ServiceFormScreen extends StatefulWidget {
  const ServiceFormScreen({super.key, this.service});

  /// null = them moi.
  final ServiceModel? service;

  @override
  State<ServiceFormScreen> createState() => _ServiceFormScreenState();
}

class _ServiceFormScreenState extends State<ServiceFormScreen> {
  final ServiceService _service = ServiceService();
  final TextEditingController _name = TextEditingController();
  final TextEditingController _price = TextEditingController();
  final TextEditingController _minutes = TextEditingController();
  final TextEditingController _description = TextEditingController();
  String? _nameError;
  String? _priceError;
  String? _minutesError;
  String? _descriptionError;

  @override
  void initState() {
    super.initState();
    // Sua thi dien san du lieu cu.
    final s = widget.service;
    if (s == null) return;
    _name.text = s.name;
    _price.text = '${s.price}';
    _minutes.text = '${s.durationMinutes}';
    _description.text = s.description ?? '';
  }

  @override
  void dispose() {
    _name.dispose();
    _price.dispose();
    _minutes.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = _name.text.trim();
    final price = int.tryParse(_price.text.trim()) ?? 0;
    final minutes = int.tryParse(_minutes.text.trim()) ?? 0;
    final description = _description.text.trim();

    setState(() {
      _nameError = name.isEmpty
          ? 'Tên dịch vụ không được để trống.'
          : name.length > 100
          ? 'Tên dịch vụ tối đa 100 ký tự.'
          : null;
      _priceError = price <= 0
          ? 'Giá phải là số lớn hơn 0.'
          : price > 100000000
          ? 'Giá tối đa 100.000.000 đ.'
          : null;
      _minutesError = minutes < 10 || minutes > 240
          ? 'Thời lượng phải từ 10 đến 240 phút.'
          : null;
      _descriptionError = description.length > 300
          ? 'Mô tả tối đa 300 ký tự.'
          : null;
    });
    if (_nameError != null ||
        _priceError != null ||
        _minutesError != null ||
        _descriptionError != null) {
      return;
    }

    final service = ServiceModel(
      id: widget.service?.id ?? 0,
      name: name,
      price: price,
      durationMinutes: minutes,
      description: description.isEmpty ? null : description,
    );
    try {
      if (widget.service == null) {
        await _service.addService(service);
      } else {
        await _service.updateService(service);
      }
      if (!mounted) return;
      showMessage(context, 'Đã lưu dịch vụ.');
      Navigator.pop(context);
    } on ApiException catch (e) {
      if (!mounted) return;
      showMessage(context, e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            ScreenHeader(
              widget.service == null ? 'Thêm dịch vụ' : 'Sửa dịch vụ',
              showBack: true,
            ),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    AppField(
                      label: 'Tên dịch vụ',
                      controller: _name,
                      errorText: _nameError,
                    ),
                    AppField(
                      label: 'Giá tiền',
                      controller: _price,
                      errorText: _priceError,
                      suffixText: 'đ',
                      keyboardType: TextInputType.number,
                    ),
                    AppField(
                      label: 'Thời lượng',
                      controller: _minutes,
                      errorText: _minutesError,
                      suffixText: 'phút',
                      keyboardType: TextInputType.number,
                    ),
                    AppField(
                      label: 'Mô tả (không bắt buộc)',
                      controller: _description,
                      errorText: _descriptionError,
                      maxLines: 3,
                    ),
                  ],
                ),
              ),
            ),
            AppButton(label: 'LƯU DỊCH VỤ', onPressed: _save),
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }
}
