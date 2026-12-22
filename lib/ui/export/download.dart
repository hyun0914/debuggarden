// 바이트를 파일로 내려받는다. 웹에서만 동작하고, 그 밖(테스트 VM)은 스텁.
export 'download_stub.dart' if (dart.library.js_interop) 'download_web.dart';
export 'save_outcome.dart';
