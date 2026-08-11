sealed class AppException implements Exception {
  const AppException();
}

final class NetworkException extends AppException {
  const NetworkException();
}

final class ServerException extends AppException {
  const ServerException();
}
