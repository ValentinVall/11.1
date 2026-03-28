class NetworkException implements Exception {
  final String message;
  final int? statusCode;
  final String? originalError;

  NetworkException({
    required this.message,
    this.statusCode,
    this.originalError,
  });

  @override
  String toString() {
    if (statusCode != null) {
      return 'NetworkException: [$statusCode] $message';
    }
    return 'NetworkException: $message';
  }

  String getDisplayMessage() {
    switch (statusCode) {
      case 400:
        return 'Невалідні дані. Проверьте введенную інформацію.';
      case 401:
        return 'Доступ заборонений. Перевірте облікові дані.';
      case 403:
        return 'У вас немає прав доступу до цього ресурсу.';
      case 404:
        return 'Ресурс не знайдений.';
      case 500:
        return 'Помилка серверу. Спробуйте пізніше.';
      case 503:
        return 'Сервіс тимчасово недоступний. Спробуйте пізніше.';
      case null:
        if (message.contains('Timeout')) {
          return 'Час очікування вийшов. Перевірте вашу інтернет з\'єднання.';
        }
        if (message.contains('Connection') || message.contains('mismatch')) {
          return 'Помилка з\'єднання. Перевірте інтернет.';
        }
        return message;
      default:
        return message;
    }
  }
}

class ValidationException implements Exception {
  final String message;

  ValidationException(this.message);

  @override
  String toString() => 'ValidationException: $message';
}
