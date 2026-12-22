// `?user=` 쿼리 기반 라우트 이름. 경로는 항상 `/`라 정적 호스팅에서 그대로 동작한다.

/// 홈(입력) 화면.
const String homeRoute = '/';

/// 유저 결과 화면의 라우트 이름. 브라우저 주소창에 그대로 보인다.
String userRoute(String username) =>
    Uri(path: '/', queryParameters: {'user': username}).toString();

/// 라우트 이름에서 결과 화면 유저명을 꺼낸다. 없으면 null.
String? userFromRoute(String? routeName) {
  final uri = Uri.tryParse(routeName ?? homeRoute);
  final user = uri?.queryParameters['user']?.trim();
  return (user == null || user.isEmpty) ? null : user;
}

/// 디버그 갤러리를 여는 라우트인지 (`?gallery`).
bool isGalleryRoute(String? routeName) =>
    Uri.tryParse(routeName ?? homeRoute)?.queryParameters
        .containsKey('gallery') ??
    false;

/// 사용자가 붙여 넣은 값에서 유저명만 남긴다.
///
/// `@octocat`, `github.com/octocat`, `https://github.com/octocat/` 를 모두
/// `octocat`으로 바꾼다. 형식 검사는 하지 않는다.
String normalizeUsernameInput(String input) {
  var s = input.trim();
  final url = RegExp(
    r'^(?:https?://)?(?:www\.)?github\.com/([^/?#\s]+)',
    caseSensitive: false,
  ).firstMatch(s);
  if (url != null) s = url.group(1)!;
  if (s.startsWith('@')) s = s.substring(1);
  return s.trim();
}
