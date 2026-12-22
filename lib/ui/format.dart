// 화면에 보여줄 숫자 형식.

/// 천 단위 쉼표: 1234567 → "1,234,567".
String formatCount(int n) {
  final s = n.abs().toString();
  final buf = StringBuffer(n < 0 ? '-' : '');
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) buf.write(',');
    buf.write(s[i]);
  }
  return buf.toString();
}

/// 큰 수는 만·억 단위로 줄인다: 99,999까지는 쉼표, 334921 → "33.5만",
/// 488822692 → "4.9억". 소수점 아래 0은 뺀다.
String formatCompact(int n) {
  final abs = n.abs();
  if (abs < 100000) return formatCount(n);
  final (value, unit) = abs >= 100000000
      ? (abs / 100000000, '억')
      : (abs / 10000, '만');
  var text = value >= 100
      ? formatCount(value.floor())
      : ((value * 10).floor() / 10).toStringAsFixed(1);
  if (text.endsWith('.0')) text = text.substring(0, text.length - 2);
  return '${n < 0 ? '-' : ''}$text$unit';
}
