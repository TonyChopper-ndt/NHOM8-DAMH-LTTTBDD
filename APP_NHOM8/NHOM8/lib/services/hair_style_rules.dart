// Bang quy tac goi y kieu toc. Khong dung mo hinh hoc may: moi kieu ghi san
// hop dang mat nao, can toc dai bao nhieu, va ly do.
import '../models/ai_models.dart';

/// Toi da bao nhieu kieu duoc goi y.
const int kMaxSuggestions = 3;

class _Style {
  const _Style(
    this.name,
    this.group,
    this.needs,
    this.best,
    this.good,
    this.effect,
  );

  final String name;
  final StyleGroup group;

  /// Do dai toc it nhat phai co de cat duoc kieu nay.
  final HairLength needs;
  final Set<FaceShape> best;
  final Set<FaceShape> good;
  final String effect;
}

const _oval = FaceShape.oval;
const _round = FaceShape.round;
const _square = FaceShape.square;
const _long = FaceShape.long;
const _heart = FaceShape.heart;

const List<_Style> _styles = [
  // Kieu nam
  _Style(
    'Undercut',
    StyleGroup.male,
    HairLength.short,
    {_oval, _round},
    {_square},
    'Undercut cắt sát hai bên, giữ đỉnh dài nên mặt trông gọn và cao hơn',
  ),
  _Style(
    'Quiff vuốt phồng',
    StyleGroup.male,
    HairLength.short,
    {_round},
    {_oval, _square, _heart},
    'Quiff dựng phần mái lên cao, kéo dài khuôn mặt',
  ),
  _Style(
    'Side Part (rẽ ngôi)',
    StyleGroup.male,
    HairLength.short,
    {_square, _oval},
    {_round, _heart, _long},
    'Side Part rẽ ngôi lệch tạo đường chéo gọn gàng, hợp đi học đi làm',
  ),
  _Style(
    'Textured Crop (mái ngắn tỉa)',
    StyleGroup.male,
    HairLength.short,
    {_long, _heart},
    {_oval, _square},
    'Textured Crop để mái ngắn phủ trán nên mặt trông ngắn và cân hơn',
  ),
  _Style(
    'Buzz Cut (đầu đinh)',
    StyleGroup.male,
    HairLength.short,
    {_square},
    {_oval},
    'Buzz Cut cắt ngắn đều, làm rõ đường nét khuôn mặt, rất dễ chăm sóc',
  ),
  _Style(
    'Layer nam',
    StyleGroup.male,
    HairLength.medium,
    {_long, _heart},
    {_oval, _square},
    'Layer nam tỉa tầng phủ nhẹ hai bên, tạo độ rộng và mềm đường nét',
  ),
  _Style(
    'Mullet',
    StyleGroup.male,
    HairLength.medium,
    {_oval, _heart},
    {_long},
    'Mullet giữ gáy dài, thêm độ dày ở phần dưới khuôn mặt',
  ),
  // Kieu nu
  _Style(
    'Pixie',
    StyleGroup.female,
    HairLength.short,
    {_oval, _heart},
    {_square},
    'Pixie cắt ngắn ôm đầu, làm nổi bật mắt và gò má',
  ),
  _Style(
    'Tém mái lệch',
    StyleGroup.female,
    HairLength.short,
    {_round, _square},
    {_oval, _heart, _long},
    'Mái lệch che một phần trán, đường chéo làm khuôn mặt cân hơn',
  ),
  _Style(
    'Tém tỉa phồng mái thưa',
    StyleGroup.female,
    HairLength.short,
    {_long},
    {_oval, _round},
    'Mái thưa che bớt trán, phần tỉa phồng hai bên làm mặt bớt dài',
  ),
  _Style(
    'Bob ngang cằm',
    StyleGroup.female,
    HairLength.medium,
    {_oval, _heart},
    {_long},
    'Bob ngang cằm tăng độ dày quanh cằm, gọn và trẻ',
  ),
  _Style(
    'Lob (bob dài ngang vai)',
    StyleGroup.female,
    HairLength.medium,
    {_round, _square},
    {_oval, _heart},
    'Lob dài qua cằm kéo dài khuôn mặt và che bớt góc hàm',
  ),
  _Style(
    'Mái bay',
    StyleGroup.female,
    HairLength.medium,
    {_long, _square},
    {_oval, _round, _heart},
    'Mái bay rẽ hai bên che một phần trán và gò má, đường nét mềm hơn',
  ),
  _Style(
    'Layer dài',
    StyleGroup.female,
    HairLength.long,
    {_round, _square},
    {_oval, _heart},
    'Layer dài ôm hai bên mặt, giúp mặt trông thon mà vẫn giữ độ dài',
  ),
  _Style(
    'Uốn sóng lơi',
    StyleGroup.female,
    HairLength.long,
    {_long, _heart},
    {_oval, _square},
    'Sóng lơi tạo độ phồng hai bên, làm mặt bớt dài và cằm bớt nhọn',
  ),
];

const Map<FaceShape, String> _need = {
  _oval: 'Mặt trái xoan cân đối, hợp nhiều kiểu.',
  _round: 'Mặt tròn hợp kiểu thêm chiều cao, gọn hai bên.',
  _square: 'Mặt vuông hợp kiểu làm mềm góc hàm.',
  _long: 'Mặt dài hợp kiểu che bớt trán, thêm độ rộng.',
  _heart: 'Mặt trái tim hợp kiểu thêm độ dày quanh cằm.',
};

/// Goi y toi da 3 kieu. Thieu dang mat hoac do dai toc thi khong goi y.
List<StyleSuggestion> suggestStyles({
  required FaceShape? shape,
  required HairLength? length,
  required StyleGroup group,
}) {
  if (shape == null || length == null) return const [];

  final scored = <(int, int, _Style)>[];
  for (var i = 0; i < _styles.length; i++) {
    final style = _styles[i];
    // Toc chi cat ngan duoc, khong tu dai ra.
    if (style.group != group || style.needs.index > length.index) continue;
    var score = style.best.contains(shape)
        ? 6
        : style.good.contains(shape)
        ? 3
        : 0;
    if (score == 0) continue;
    // Cang it phai cat bo cang duoc uu tien (moi bac ngan di tru 2 diem).
    score -= 2 * (length.index - style.needs.index);
    scored.add((score, i, style));
  }
  scored.sort((a, b) => a.$1 != b.$1 ? b.$1 - a.$1 : a.$2 - b.$2);

  return [
    for (final (_, _, style) in scored.take(kMaxSuggestions))
      StyleSuggestion(
        style.name,
        '${_need[shape]} ${style.effect}. '
        '${style.needs == length ? 'Hợp độ dài tóc hiện tại.' : 'Cần cắt ngắn bớt so với tóc hiện tại.'}',
      ),
  ];
}

/// Nhom goi y mac dinh theo do dai toc. Khach doi duoc tren man hinh.
StyleGroup defaultGroup(HairLength length) =>
    length == HairLength.short ? StyleGroup.male : StyleGroup.female;

/// Mo ta kieu dang de. Day la suy ra tu so do, chi de tham khao.
String guessCurrentStyle(HairMeasure hair) {
  switch (hair.length) {
    case HairLength.long:
      return hair.fringe > 0.45
          ? 'Tóc dài thả, có mái che trán'
          : 'Tóc dài thả (gần kiểu Layer dài)';
    case HairLength.medium:
      return hair.sideCoverage > 0.4
          ? 'Tóc ngang vai ôm mặt (gần kiểu Bob, Lob)'
          : 'Tóc lỡ, hai bên gọn';
    case HairLength.short:
      if (hair.sideCoverage < 0.2 && hair.topVolume >= 0.3) {
        return 'Hai bên gọn, đỉnh phồng (gần kiểu Undercut, Quiff)';
      }
      if (hair.fringe > 0.45) return 'Tóc ngắn có mái phủ trán';
      if (hair.imbalance > 0.2) return 'Tóc ngắn rẽ lệch một bên';
      return hair.sideCoverage < 0.2
          ? 'Tóc ngắn gọn gàng'
          : 'Tóc ngắn phủ tai';
  }
}
