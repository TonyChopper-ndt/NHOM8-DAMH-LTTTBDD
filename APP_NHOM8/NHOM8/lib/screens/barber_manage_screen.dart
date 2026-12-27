// QL-03 Danh sach tho.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../api_view.dart';
import '../app_theme.dart';
import '../app_widgets.dart';
import '../models/barber_model.dart';
import '../services/api_client.dart';
import '../services/barber_service.dart';
import 'barber_form_screen.dart';

class BarberManageScreen extends StatefulWidget {
  const BarberManageScreen({super.key});

  @override
  State<BarberManageScreen> createState() => _BarberManageScreenState();
}

class _BarberManageScreenState extends State<BarberManageScreen> {
  // Ma gui len API va chu tren nut.
  static const Map<String, String> _sorts = {
    'name_asc': 'Tên A – Z',
    'name_desc': 'Tên Z – A',
  };

  final BarberService _service = BarberService();
  String _search = '';
  String _sort = 'name_asc';
  int _reload = 0;
  int? _count; // so dong, hien canh tieu de

  // barber = null la them moi. Dong form thi ApiView tu tai lai danh sach.
  void _openForm([Barber? barber]) {
    Navigator.push(
      context,
      MaterialPageRoute<void>(builder: (_) => BarberFormScreen(barber: barber)),
    );
  }

  Future<void> _delete(Barber barber) async {
    if (!await confirmDialog(context, 'Xóa thợ "${barber.fullName}"?')) return;
    try {
      await _service.deleteBarber(barber.id);
    } on ApiException catch (e) {
      if (!mounted) return;
      showMessage(context, e.message);
      return;
    }
    if (!mounted) return;
    showMessage(context, 'Đã xóa thợ.');
    setState(() => _reload++);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            ScreenHeader(
              _count == null ? 'Thợ cắt tóc' : 'Thợ cắt tóc ($_count)',
              onReload: () => setState(() => _reload++),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: TextField(
                decoration: const InputDecoration(
                  hintText: 'Tìm theo tên thợ',
                  prefixIcon: Icon(Icons.search),
                ),
                onChanged: (value) => setState(() => _search = value.trim()),
              ),
            ),
            _sortBar(),
            Expanded(
              child: ApiView<List<Barber>>(
                // Doi chu tim, cach sap xep hoac bam tai lai thi goi API lai.
                reloadKey: '$_search|$_sort|$_reload',
                load: () => _service.getBarbers(search: _search, sort: _sort),
                onLoaded: (data) => setState(() => _count = data.length),
                isEmpty: (data) => data.isEmpty,
                emptyText: _search.isEmpty
                    ? 'Chưa có thợ nào'
                    : 'Không tìm thấy thợ nào',
                builder: (context, data) =>
                    ListView(children: [for (final barber in data) _card(barber)]),
              ),
            ),
            AppButton(label: '+  THÊM THỢ', onPressed: () => _openForm()),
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

  Widget _card(Barber barber) {
    return AppCard(
      child: Row(
        children: [
          BarberAvatar(barber.fullName, size: 46),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  barber.fullName,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  barber.phone,
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Sửa',
            icon: const Icon(Icons.edit_outlined, color: AppColors.cobalt),
            onPressed: () => _openForm(barber),
          ),
          IconButton(
            tooltip: 'Xóa',
            icon: const Icon(Icons.delete_outline, color: AppColors.error),
            onPressed: () => _delete(barber),
          ),
        ],
      ),
    );
  }
}
