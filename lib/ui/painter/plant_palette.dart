import 'package:flutter/painting.dart';

import '../../domain/plant_traits.dart';
import 'pixel_sprite.dart';

/// 역할 → 색. 품종마다 몸 색(어두움/기본/밝음)과 필요하면 입 색만 바꾼다.
class PlantPalette {
  const PlantPalette({
    required this.bodyDark,
    required this.body,
    required this.bodyLight,
    this.mouth = const Color(0xFFC62828),
    this.throat = const Color(0xFF6D0F0F),
    this.aura = defaultAura,
  });

  final Color bodyDark;
  final Color body;
  final Color bodyLight;
  final Color mouth;
  final Color throat;

  /// 황금 오라 색. 몸 색과 겹치는 품종만 바꾼다.
  final Color aura;

  static const outline = Color(0xFF1D2B1F);
  static const teeth = Color(0xFFFFF8E1);
  static const eyeWhite = Color(0xFFFFFFFF);
  static const soil = Color(0xFF8D6E63);
  static const soilDark = Color(0xFF5D4037);
  static const petal = Color(0xFFF06292);
  static const flowerCenter = Color(0xFFFFD54F);
  static const pollen = Color(0xFFFFB300);
  static const defaultAura = Color(0xFFFFC107);
  static const sparkle = Color(0xFFFFFDE7);
  static const moss = Color(0xFF8BC34A);
  static const mossDark = Color(0xFF558B2F);
  static const root = Color(0xFFD7B98E);
  static const bug = Color(0xFF263238);
  static const bugWing = Color(0xFFB3E5FC);

  /// 시들 때 몸 색이 섞여 드는 마른 갈색.
  static const witheredBrown = Color(0xFF8D7B5A);

  /// 컨디션에 맞게 몸·입 색을 바랜다. 활기참·보통은 그대로.
  PlantPalette forCondition(Condition condition) => switch (condition) {
    Condition.lively || Condition.normal => this,
    Condition.droopy => _map((c) => _desaturate(c, 0.45)),
    Condition.withered => _map(
      (c) => Color.lerp(_desaturate(c, 0.7), witheredBrown, 0.5)!,
    ),
  };

  PlantPalette _map(Color Function(Color) f) => PlantPalette(
    bodyDark: f(bodyDark),
    body: f(body),
    bodyLight: f(bodyLight),
    mouth: f(mouth),
    throat: f(throat),
    aura: aura,
  );

  static Color _desaturate(Color c, double amount) {
    final hsl = HSLColor.fromColor(c);
    return hsl.withSaturation(hsl.saturation * (1 - amount)).toColor();
  }

  Color colorOf(PixelRole role) => switch (role) {
    PixelRole.outline || PixelRole.pupil => outline,
    PixelRole.bodyDark => bodyDark,
    PixelRole.body => body,
    PixelRole.bodyLight => bodyLight,
    PixelRole.mouth => mouth,
    PixelRole.throat => throat,
    PixelRole.teeth => teeth,
    PixelRole.eyeWhite => eyeWhite,
    PixelRole.soil => soil,
    PixelRole.soilDark => soilDark,
    PixelRole.petal => petal,
    PixelRole.flowerCenter => flowerCenter,
    PixelRole.pollen => pollen,
    PixelRole.aura => aura,
    PixelRole.sparkle => sparkle,
    PixelRole.moss => moss,
    PixelRole.mossDark => mossDark,
    PixelRole.root => root,
    PixelRole.bug => bug,
    PixelRole.bugWing => bugWing,
  };
}

/// 품종별 팔레트.
const Map<Breed, PlantPalette> breedPalettes = {
  // 기본 초록
  Breed.basic: PlantPalette(
    bodyDark: Color(0xFF2E7D32),
    body: Color(0xFF4CAF50),
    bodyLight: Color(0xFFA5D6A7),
  ),
  // Dart: 청록
  Breed.dart: PlantPalette(
    bodyDark: Color(0xFF00695C),
    body: Color(0xFF26A69A),
    bodyLight: Color(0xFF80CBC4),
  ),
  // Python: 노랑. 노란 몸에 금색 오라가 묻혀서 오라는 주황으로.
  Breed.python: PlantPalette(
    bodyDark: Color(0xFFB28704),
    body: Color(0xFFFBC02D),
    bodyLight: Color(0xFFFFF176),
    aura: Color(0xFFFF6D00),
  ),
  // JavaScript/TypeScript: 주황
  Breed.javascript: PlantPalette(
    bodyDark: Color(0xFFBF5000),
    body: Color(0xFFFB8C00),
    bodyLight: Color(0xFFFFCC80),
    mouth: Color(0xFFAD1457),
    throat: Color(0xFF560027),
  ),
  // Rust: 녹슨 철색. 입이 몸과 겹치지 않게 보라 계열로.
  Breed.rust: PlantPalette(
    bodyDark: Color(0xFF6D3415),
    body: Color(0xFFA9501F),
    bodyLight: Color(0xFFD9925C),
    mouth: Color(0xFF7B1FA2),
    throat: Color(0xFF38006B),
  ),
  // Go: 하늘색
  Breed.go: PlantPalette(
    bodyDark: Color(0xFF0277BD),
    body: Color(0xFF29B6F6),
    bodyLight: Color(0xFFB3E5FC),
  ),
  // Kotlin: 보라
  Breed.kotlin: PlantPalette(
    bodyDark: Color(0xFF4A148C),
    body: Color(0xFF8E24AA),
    bodyLight: Color(0xFFCE93D8),
  ),
  // Swift: 주홍. 빨간 입이 묻혀서 입은 보라 계열로.
  Breed.swift: PlantPalette(
    bodyDark: Color(0xFFBF360C),
    body: Color(0xFFF4511E),
    bodyLight: Color(0xFFFFAB91),
    mouth: Color(0xFF6A1B9A),
    throat: Color(0xFF2A0045),
  ),
  // Java: 빨강. 입은 남색으로.
  Breed.java: PlantPalette(
    bodyDark: Color(0xFF8E0000),
    body: Color(0xFFD32F2F),
    bodyLight: Color(0xFFEF9A9A),
    mouth: Color(0xFF283593),
    throat: Color(0xFF0B1240),
  ),
  // C, C++, C#: 강철 회색
  Breed.cFamily: PlantPalette(
    bodyDark: Color(0xFF37474F),
    body: Color(0xFF78909C),
    bodyLight: Color(0xFFCFD8DC),
  ),
  // PHP: 라벤더
  Breed.php: PlantPalette(
    bodyDark: Color(0xFF4F5B93),
    body: Color(0xFF8892BF),
    bodyLight: Color(0xFFC5CAE9),
  ),
};

PlantPalette paletteFor(Breed breed) => breedPalettes[breed]!;
