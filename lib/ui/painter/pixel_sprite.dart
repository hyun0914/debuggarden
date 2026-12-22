/// 스프라이트 픽셀 하나가 맡는 역할. 실제 색은 팔레트가 정한다.
enum PixelRole {
  outline('O'),
  pupil('K'),
  bodyDark('D'),
  body('G'),
  bodyLight('L'),
  mouth('R'),
  throat('P'),
  teeth('T'),
  eyeWhite('W'),
  soil('S'),
  soilDark('Z'),
  petal('F'),
  flowerCenter('C'),
  pollen('Y'),
  aura('A'),
  sparkle('E'),
  moss('M'),
  mossDark('N'),
  root('X'),
  bug('B'),
  bugWing('V');

  const PixelRole(this.code);

  /// 격자 문자열에서 이 역할을 나타내는 문자.
  final String code;

  static final Map<String, PixelRole> _byCode = {
    for (final r in values) r.code: r,
  };

  /// 문자 → 역할. 투명('.')이나 모르는 문자는 null.
  static PixelRole? fromCode(String code) => _byCode[code];
}

/// 투명 픽셀 문자.
const String transparentCode = '.';

/// 문자열 격자로 정의한 스프라이트. 모든 행의 길이가 같아야 한다.
class PixelSprite {
  const PixelSprite(this.rows);

  final List<String> rows;

  int get width => rows.isEmpty ? 0 : rows.first.length;
  int get height => rows.length;

  /// 좌우 반전.
  PixelSprite mirrored() =>
      PixelSprite([for (final r in rows) r.split('').reversed.join()]);
}
