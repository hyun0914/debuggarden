/// GitHub API 호출 실패. UI는 하위 타입으로 문구를 고른다.
sealed class GithubApiException implements Exception {
  const GithubApiException();
}

/// 존재하지 않는 유저 (404).
class UserNotFoundException extends GithubApiException {
  const UserNotFoundException(this.username);
  final String username;

  @override
  String toString() => 'UserNotFoundException($username)';
}

/// 유저명 형식이 GitHub 규칙에 맞지 않음. 호출 전에 걸러낸다.
class InvalidUsernameException extends GithubApiException {
  const InvalidUsernameException(this.username);
  final String username;

  @override
  String toString() => 'InvalidUsernameException($username)';
}

/// 호출 제한 초과 (403/429). [resetAt]은 `x-ratelimit-reset` 헤더가 있을 때만.
class RateLimitException extends GithubApiException {
  const RateLimitException({this.resetAt});
  final DateTime? resetAt;

  @override
  String toString() => 'RateLimitException(resetAt: $resetAt)';
}

/// 그 밖의 HTTP 오류 응답.
class GithubHttpException extends GithubApiException {
  const GithubHttpException(this.statusCode);
  final int statusCode;

  @override
  String toString() => 'GithubHttpException($statusCode)';
}

/// 네트워크 오류나 응답 파싱 실패.
class GithubNetworkException extends GithubApiException {
  const GithubNetworkException(this.cause);
  final Object cause;

  @override
  String toString() => 'GithubNetworkException($cause)';
}
