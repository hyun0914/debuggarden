import 'dart:typed_data';

import 'save_outcome.dart';

/// 웹이 아닌 환경용 스텁.
Future<SaveOutcome> downloadBytes(
  Uint8List bytes, {
  required String filename,
  required String mimeType,
  bool preferShare = false,
}) async {
  throw UnsupportedError('파일 다운로드는 웹에서만 지원해요.');
}
