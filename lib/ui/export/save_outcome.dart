/// 저장 버튼을 누른 결과.
enum SaveOutcome {
  /// 파일로 내려받았다.
  downloaded,

  /// 공유 시트로 넘겼다 (모바일).
  shared,

  /// 사용자가 공유 시트를 닫았다.
  cancelled,
}
