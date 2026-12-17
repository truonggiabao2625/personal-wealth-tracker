const _groups = {
  'a': 'àáảãạăằắẳẵặâầấẩẫậ',
  'e': 'èéẻẽẹêềếểễệ',
  'i': 'ìíỉĩị',
  'o': 'òóỏõọôồốổỗộơờớởỡợ',
  'u': 'ùúủũụưừứửữự',
  'y': 'ỳýỷỹỵ',
  'd': 'đ',
};

final _plain = {
  for (final e in _groups.entries)
    for (final c in e.value.split('')) c: e.key,
};

/// Dấu thanh, dấu mũ gõ tách rời (một số bàn phím gõ kiểu này).
final _marks = RegExp('[̀-ͯ]');

/// Chuẩn hóa để tìm kiếm: chữ thường, bỏ dấu tiếng Việt, bỏ khoảng trắng
/// hai đầu. Nhờ vậy gõ "vang" vẫn tìm thấy "Vàng".
String searchKey(String text) => text
    .trim()
    .toLowerCase()
    .replaceAll(_marks, '')
    .split('')
    .map((c) => _plain[c] ?? c)
    .join();
