import 'package:flutter/material.dart';
import 'package:user_manager/services/exceptions.dart';

class AppErrorWidget extends StatelessWidget {
  final Object? errorObject;
  final String? message;
  final VoidCallback onRetry;

  const AppErrorWidget({
    Key? key,
    this.errorObject,
    this.message,
    required this.onRetry,
  }) : super(key: key);

  String _getErrorMessage() {
    // If a custom message is provided, use it
    if (message != null && message!.isNotEmpty) {
      return message!;
    }

    // Handle custom exceptions
    if (errorObject is NetworkException) {
      final networkError = errorObject as NetworkException;
      return networkError.getDisplayMessage();
    }

    if (errorObject is ValidationException) {
      final validationError = errorObject as ValidationException;
      return validationError.message;
    }

    // Fallback to generic message
    return errorObject?.toString() ?? 'Сталася невідома помилка';
  }

  IconData _getErrorIcon() {
    if (errorObject is ValidationException) {
      return Icons.warning_outlined;
    }
    return Icons.error_outline;
  }

  Color _getErrorColor() {
    if (errorObject is ValidationException) {
      return Colors.orange;
    }
    return Colors.red;
  }

  @override
  Widget build(BuildContext context) {
    final errorMessage = _getErrorMessage();
    final errorIcon = _getErrorIcon();
    final errorColor = _getErrorColor();

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              errorIcon,
              color: errorColor,
              size: 64,
            ),
            const SizedBox(height: 16),
            Text(
              'Помилка',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: errorColor,
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              errorMessage,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    height: 1.5,
                  ),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Спробувати знову'),
            ),
          ],
        ),
      ),
    );
  }
}

class SkeletonLoader extends StatelessWidget {
  final int itemCount;

  const SkeletonLoader({
    Key? key,
    this.itemCount = 5,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: itemCount,
      itemBuilder: (context, index) {
        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: ListTile(
            leading: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                shape: BoxShape.circle,
              ),
            ),
            title: Container(
              height: 16,
              color: Colors.grey[300],
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 8),
                Container(
                  height: 12,
                  color: Colors.grey[300],
                ),
                const SizedBox(height: 8),
                Container(
                  height: 12,
                  width: 200,
                  color: Colors.grey[300],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
