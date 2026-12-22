import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import 'save_outcome.dart';

/// PNG 저장 배율. 카드 360pt → 가로 약 800px.
const double cardExportPixelRatio = 2;

/// [key]가 붙은 `RepaintBoundary`를 PNG 바이트로 그린다.
Future<Uint8List> captureBoundaryPng(
  GlobalKey key, {
  double pixelRatio = cardExportPixelRatio,
}) async {
  final boundary = key.currentContext?.findRenderObject();
  if (boundary is! RenderRepaintBoundary) {
    throw StateError('저장할 카드가 화면에 없어요.');
  }
  final image = await boundary.toImage(pixelRatio: pixelRatio);
  try {
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    if (data == null) throw StateError('PNG 인코딩에 실패했어요.');
    return data.buffer.asUint8List();
  } finally {
    image.dispose();
  }
}

/// 저장 파일 이름. 유저명은 이미 형식 검사를 거쳤다.
String cardFilename(String username) => 'debuggarden-$username.png';

/// 바이트 저장 함수. 테스트에서 바꿔 끼운다.
typedef PngSaver = Future<SaveOutcome> Function(
  Uint8List bytes,
  String filename,
);
