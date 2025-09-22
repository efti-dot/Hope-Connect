class ServerException implements Exception {
  final String message;
  const ServerException([this.message = "A server error occurred"]);

  @override
  String toString() => message;
}

class AuthException implements Exception {
  final String message;
  const AuthException([this.message = "Authentication failed"]);

  @override
  String toString() => message;
}

class BadRequestException implements Exception {
  final String message;
  const BadRequestException([this.message = "Bad Request"]);

  @override
  String toString() => message;
}

class NotFoundException implements Exception {
  final String message;
  const NotFoundException([this.message = "Not Found"]);

  @override
  String toString() => message;
}

class UnAuthorizedException implements Exception {
  final String message;
  const UnAuthorizedException([this.message = "Un Authorized"]);

  @override
  String toString() => message;
}

class FetchDataException implements Exception {
  final String message;
  const FetchDataException([this.message = "Fetch Data Exception"]);

  @override
  String toString() => message;
}

class ApiNotRespondingException implements Exception {
  final String message;
  const ApiNotRespondingException([this.message = "Api Not Responding"]);

  @override
  String toString() => message;
}