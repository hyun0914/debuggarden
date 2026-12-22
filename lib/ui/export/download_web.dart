import 'dart:async';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';
import 'dart:typed_data';

import 'save_outcome.dart';

// 필요한 브라우저 API만 직접 선언한다 (추가 패키지 없이).

@JS('Blob')
extension type _Blob._(JSObject _) implements JSObject {
  external factory _Blob(JSArray<JSAny> parts, _BlobOptions options);
}

@JS('File')
extension type _File._(JSObject _) implements JSObject {
  external factory _File(
    JSArray<JSAny> parts,
    String name,
    _BlobOptions options,
  );
}

extension type _BlobOptions._(JSObject _) implements JSObject {
  external factory _BlobOptions({String type});
}

extension type _ShareData._(JSObject _) implements JSObject {
  external factory _ShareData({JSArray<_File> files, String title});
}

@JS('navigator')
external _Navigator get _navigator;

extension type _Navigator._(JSObject _) implements JSObject {
  external bool canShare(_ShareData data);
  external JSPromise<JSAny?> share(_ShareData data);
}

@JS('URL')
extension type _Url._(JSObject _) implements JSObject {
  external static String createObjectURL(JSObject blob);
  external static void revokeObjectURL(String url);
}

@JS('document')
external _Document get _document;

extension type _Document._(JSObject _) implements JSObject {
  external _Element createElement(String tag);
  external _Element get body;
}

extension type _Element._(JSObject _) implements JSObject {
  external set href(String value);
  external set download(String value);
  external void appendChild(_Element child);
  external void click();
  external void remove();
}

/// 파일을 저장한다.
///
/// [preferShare]이고 브라우저가 파일 공유를 지원하면 공유 시트를 띄운다
/// (모바일에서 "이미지 저장"으로 사진 앱에 넣을 수 있다). 공유가 막히면
/// `<a download>`로 내려받는다.
Future<SaveOutcome> downloadBytes(
  Uint8List bytes, {
  required String filename,
  required String mimeType,
  bool preferShare = false,
}) async {
  final parts = <JSAny>[bytes.toJS].toJS;
  final options = _BlobOptions(type: mimeType);

  if (preferShare && _navigator.has('canShare')) {
    final data = _ShareData(
      files: [_File(parts, filename, options)].toJS,
      title: filename,
    );
    if (_navigator.canShare(data)) {
      try {
        await _navigator.share(data).toDart;
        return SaveOutcome.shared;
      } catch (e) {
        // 사용자가 닫음 → 그대로 끝. 그 밖(권한·제스처 만료 등) → 다운로드로.
        if (_isAbort(e)) return SaveOutcome.cancelled;
      }
    }
  }

  final url = _Url.createObjectURL(_Blob(parts, options));
  final a = _document.createElement('a')
    ..href = url
    ..download = filename;
  _document.body.appendChild(a);
  a.click();
  a.remove();
  // 다운로드가 시작될 시간을 준 뒤 해제한다.
  Timer(const Duration(seconds: 30), () => _Url.revokeObjectURL(url));
  return SaveOutcome.downloaded;
}

/// 공유 취소(DOMException name == 'AbortError')인지.
bool _isAbort(Object e) => e.toString().contains('AbortError');
