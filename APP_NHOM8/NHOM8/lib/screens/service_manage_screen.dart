// QL-01 Danh sach dich vu.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../api_view.dart';
import '../app_theme.dart';
import '../app_widgets.dart';
import '../formatters.dart';
import '../models/service_model.dart';
import '../services/api_client.dart';
import '../services/service_service.dart';
import 'service_form_screen.dart';

class ServiceManageScreen extends StatefulWidget {
  const ServiceManageScreen({super.key});

  @override
  State<ServiceManageScreen> createState() => _ServiceManageScreenState();
}

class _ServiceManageScreenState extends State<ServiceManageScreen> {
  // Ma gui len API va chu tren nut.
  static const Map<String, String> _sorts = {
    'name': 'Tên A – Z',
    'price_asc': 'Giá thấp trước',
    'price_desc': 'Giá cao trước',
  };

  final ServiceService _service = ServiceService();
  String _search = '';
  String _sort = 'name';
  int _reload = 0;
  int? _count; // so dong, hien canh tieu de

  // service = null la them moi. Dong form thi ApiView tu tai lai danh sach.
  void _openForm([ServiceModel? service]) {
    Navigator.push(
      context,
      MaterialPageRoute<void>(builder: (_) => ServiceFormScreen(service: service)),
    );
  }

  Future<void> _delete(ServiceModel service) async {
    if (!await confirmDialog(context, 'Xóa dịch vụ "${service.name}"?')) return;
    try {
      await _service.deleteService(service.id);
    } on ApiException catch (e) {
      if (!mounted) return;
      showMessage(context, e.message);
      return;
    }
    if (!mounted) return;
    showMessage(context, 'Đã xóa dịch vụ.');
    setState(() => _reload++);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            ScreenHeader(
              _count == null ? 'Dịch vụ' : 'Dịch vụ ($_count)',
              onReload: () => setState(() => _reload++),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: TextField(
                decoration: const InputDecoration(
                  hintText: 'Tìm theo tên dịch vụ',
                  prefixIcon: Icon(Icons.search),
                ),
                onChanged: (value) => setState(() => _search = value.trim()),
              ),
            ),
            _sortBar(),
            Expanded(
              child: ApiView<List<ServiceModel>>(
                // Doi chu tim, cach sap xep hoac bam tai lai thi goi API lai.
                reloadKey: '$_search|$_sort|$_reload',
                load: () => _service.getServices(search: _search, sort: _sort),
                onLoaded: (data) => setState(() => _count = data.length),
                isEmpty: (data) => data.isEmpty,
                emptyText: _search.isEmpty
                    ? 'Chưa có dịch vụ nào'
                    : 'Không tìm thấy dịch vụ nào',
                builder: (context, data) =>
                    ListView(children: [for (final service in data) _card(service)]),
              ),
            ),
            AppButton(label: '+  THÊM DỊCH VỤ', onPressed: () => _openForm()),
          ],
        ),
      ),
    );
  }

  Widget _sortBar() {
    return SizedBox(
      width: double.infinity,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
        child: Row(
          children: [
            for (final MapEntry(key: code, value: label) in _sorts.entries)
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(label),
                  selected: _sort == code,
                  onSelected: (_) => setState(() => _sort = code),
                  showCheckmark: false,
                  backgroundColor: AppColors.card,
                  selectedColor: AppColors.cobalt,
                  shape: const StadiumBorder(),
                  side: const BorderSide(color: AppColors.border),
                  labelStyle: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: _sort == code ? AppColors.ivory : AppColors.ink,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _card(ServiceModel service) {
    return AppCard(
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  service.name,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 3),
                Text.rich(
                  TextSpan(
                    text: formatMoney(service.price),
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColors.cobalt,
                    ),
                    children: [
                      TextSpan(
                        text: ' · ${service.durationMinutes} phút',
                        style: const TextStyle(
                          fontWeight: FontWeight.w400,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Sửa',
            icon: const Icon(Icons.edit_outlined, color: AppColors.cobalt),
            onPressed: () => _openForm(service),
          ),
          IconButton(
            tooltip: 'Xóa',
            icon: const Icon(Icons.delete_outline, color: AppColors.error),
            onPressed: () => _delete(service),
          ),
        ],
      ),
    );
  }
}
