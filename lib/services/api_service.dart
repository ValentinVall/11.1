import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:user_manager/models/user.dart';
import 'package:user_manager/services/exceptions.dart';

class ApiService {
  static const String baseUrl = 'https://jsonplaceholder.typicode.com';

  static final Map<String, String> _headers = {
    'Content-Type': 'application/json',
    if (kIsWeb) 'Access-Control-Allow-Origin': '*',
  };

  // GET - Отримати всіх користувачів
  Future<List<User>> getUsers() async {
    try {
      debugPrint('🔵 Fetching users from: $baseUrl/users');
      final response = await http.get(
        Uri.parse('$baseUrl/users'),
        headers: _headers,
      ).timeout(
        const Duration(seconds: 10),
        onTimeout: () => throw Exception('Timeout при завантаженні користувачів'),
      );

      debugPrint('📊 Response status: ${response.statusCode}');
      
      if (response.statusCode == 200) {
        try {
          final List<dynamic> jsonList = jsonDecode(response.body);
          debugPrint('✅ Users loaded: ${jsonList.length}');
          return jsonList.map((json) => User.fromJson(json)).toList();
        } catch (e) {
          throw NetworkException(
            message: 'Помилка парсингу JSON відповіді',
            statusCode: response.statusCode,
            originalError: e.toString(),
          );
        }
      } else if (response.statusCode == 404) {
        throw NetworkException(
          message: 'Користувачі не знайдені на сервері',
          statusCode: 404,
        );
      } else if (response.statusCode >= 500) {
        throw NetworkException(
          message: 'Помилка серверу при завантаженні користувачів',
          statusCode: response.statusCode,
        );
      } else {
        throw NetworkException(
          message: 'Помилка при завантаженні користувачів',
          statusCode: response.statusCode,
        );
      }
    } on SocketException catch (e) {
      debugPrint('❌ Network error: $e');
      throw NetworkException(
        message: 'Помилка мережі: перевірте інтернет з\'єднання',
        originalError: e.toString(),
      );
    } on NetworkException {
      rethrow;
    } catch (e) {
      debugPrint('❌ Error: $e');      if (e.toString().contains('Timeout')) {
        throw NetworkException(
          message: 'Час очікування вийшов при завантаженні користувачів',
          originalError: e.toString(),
        );
      }      throw NetworkException(
        message: 'Невідома помилка при завантаженні користувачів: $e',
        originalError: e.toString(),
      );
    }
  }

  // GET - Отримати конкретного користувача за ID
  Future<User> getUserById(int id) async {
    try {
      debugPrint('🔵 Fetching user with ID: $id');
      final response = await http.get(
        Uri.parse('$baseUrl/users/$id'),
        headers: _headers,
      ).timeout(
        const Duration(seconds: 10),
        onTimeout: () => throw Exception('Timeout при завантаженні користувача'),
      );

      debugPrint('📊 Response status: ${response.statusCode}');
      
      if (response.statusCode == 200) {
        try {
          return User.fromJson(jsonDecode(response.body));
        } catch (e) {
          throw NetworkException(
            message: 'Помилка парсингу даних користувача',
            statusCode: response.statusCode,
            originalError: e.toString(),
          );
        }
      } else if (response.statusCode == 404) {
        throw NetworkException(
          message: 'Користувач з ID $id не знайдений',
          statusCode: 404,
        );
      } else if (response.statusCode >= 500) {
        throw NetworkException(
          message: 'Помилка серверу при завантаженні користувача',
          statusCode: response.statusCode,
        );
      } else {
        throw NetworkException(
          message: 'Помилка при завантаженні користувача',
          statusCode: response.statusCode,
        );
      }
    } on SocketException catch (e) {
      debugPrint('❌ Network error: $e');
      throw NetworkException(
        message: 'Помилка мережи: перевірте інтернет з\'єднання',
        originalError: e.toString(),
      );
    } on NetworkException {
      rethrow;
    } catch (e) {
      debugPrint('❌ Error: $e');
      throw NetworkException(
        message: 'Невідома помилка при завантаженні користувача',
        originalError: e.toString(),
      );
    }
  }

  // POST - Створити нового користувача
  Future<User> createUser({
    required String name,
    required String email,
    required String phone,
  }) async {
    try {
      // Валідація email
      if (!_isValidEmail(email)) {
        throw ValidationException('Email має неправильний формат. Приклад: user@example.com');
      }

      // Валідація імені
      if (name.trim().isEmpty) {
        throw ValidationException('Ім\'я не може бути порожнім');
      }

      // Валідація телефону
      if (phone.trim().isEmpty) {
        throw ValidationException('Телефон не може бути порожнім');
      }

      debugPrint('🔵 Creating new user: $name');
      
      final response = await http.post(
        Uri.parse('$baseUrl/users'),
        headers: _headers,
        body: jsonEncode({
          'name': name,
          'email': email,
          'phone': phone,
          'username': name.toLowerCase().replaceAll(' ', ''),
          'address': {
            'street': '',
            'suite': '',
            'city': '',
            'zipcode': '',
            'geo': {'lat': '0', 'lng': '0'},
          },
          'company': {
            'name': '',
            'catchPhrase': '',
            'bs': '',
          },
        }),
      ).timeout(
        const Duration(seconds: 10),
        onTimeout: () => throw Exception('Timeout при створенні користувача'),
      );

      debugPrint('📊 Response status: ${response.statusCode}');

      if (response.statusCode == 201 || response.statusCode == 200) {
        try {
          debugPrint('✅ User created successfully');
          return User.fromJson(jsonDecode(response.body));
        } catch (e) {
          throw NetworkException(
            message: 'Помилка парсингу відповіді при створенні користувача',
            statusCode: response.statusCode,
            originalError: e.toString(),
          );
        }
      } else if (response.statusCode == 400) {
        throw NetworkException(
          message: 'Невалідні дані користувача',
          statusCode: 400,
        );
      } else if (response.statusCode >= 500) {
        throw NetworkException(
          message: 'Помилка серверу при створенні користувача',
          statusCode: response.statusCode,
        );
      } else {
        throw NetworkException(
          message: 'Помилка при створенні користувача',
          statusCode: response.statusCode,
        );
      }
    } on SocketException catch (e) {
      debugPrint('❌ Network error: $e');
      throw NetworkException(
        message: 'Помилка мережи: перевірте інтернет з\'єднання',
        originalError: e.toString(),
      );
    } on NetworkException {
      rethrow;
    } catch (e) {
      debugPrint('❌ Error: $e');
      throw NetworkException(
        message: 'Невідома помилка при створенні користувача',
        originalError: e.toString(),
      );
    }
  }

  // PUT - Оновити користувача
  Future<User> updateUser({
    required int id,
    required String name,
    required String email,
    required String phone,
  }) async {
    try {
      // Валідація email
      if (!_isValidEmail(email)) {
        throw ValidationException('Email має неправильний формат. Приклад: user@example.com');
      }

      // Валідація імені
      if (name.trim().isEmpty) {
        throw ValidationException('Ім\'я не може бути порожнім');
      }

      // Валідація телефону
      if (phone.trim().isEmpty) {
        throw ValidationException('Телефон не може бути порожнім');
      }

      debugPrint('🔵 Updating user with ID: $id');
      
      final user = await getUserById(id);
      
      final response = await http.put(
        Uri.parse('$baseUrl/users/$id'),
        headers: _headers,
        body: jsonEncode({
          'id': id,
          'name': name,
          'email': email,
          'phone': phone,
          'username': user.username,
          'website': user.website,
          'address': user.address.toJson(),
          'company': user.company.toJson(),
        }),
      ).timeout(
        const Duration(seconds: 10),
        onTimeout: () => throw Exception('Timeout при оновленні користувача'),
      );

      debugPrint('📊 Response status: ${response.statusCode}');

      if (response.statusCode == 200) {
        try {
          debugPrint('✅ User updated successfully');
          return User.fromJson(jsonDecode(response.body));
        } catch (e) {
          throw NetworkException(
            message: 'Помилка парсингу відповіді при оновленні користувача',
            statusCode: response.statusCode,
            originalError: e.toString(),
          );
        }
      } else if (response.statusCode == 404) {
        throw NetworkException(
          message: 'Користувач з ID $id не знайдений для оновлення',
          statusCode: 404,
        );
      } else if (response.statusCode == 400) {
        throw NetworkException(
          message: 'Невалідні дані для оновлення',
          statusCode: 400,
        );
      } else if (response.statusCode >= 500) {
        throw NetworkException(
          message: 'Помилка серверу при оновленні користувача',
          statusCode: response.statusCode,
        );
      } else {
        throw NetworkException(
          message: 'Помилка при оновленні користувача',
          statusCode: response.statusCode,
        );
      }
    } on SocketException catch (e) {
      debugPrint('❌ Network error: $e');
      throw NetworkException(
        message: 'Помилка мережи: перевірте інтернет з\'єднання',
        originalError: e.toString(),
      );
    } on ValidationException {
      rethrow;
    } on NetworkException {
      rethrow;
    } catch (e) {
      debugPrint('❌ Error: $e');
      throw NetworkException(
        message: 'Невідома помилка при оновленні користувача',
        originalError: e.toString(),
      );
    }
  }

  // DELETE - Видалити користувача
  Future<void> deleteUser(int id) async {
    try {
      debugPrint('🔵 Deleting user with ID: $id');
      
      final response = await http.delete(
        Uri.parse('$baseUrl/users/$id'),
        headers: _headers,
      ).timeout(
        const Duration(seconds: 10),
        onTimeout: () => throw Exception('Timeout при видаленні користувача'),
      );

      debugPrint('📊 Response status: ${response.statusCode}');

      if (response.statusCode == 200 || response.statusCode == 204) {
        debugPrint('✅ User deleted successfully');
      } else if (response.statusCode == 404) {
        throw NetworkException(
          message: 'Користувач з ID $id не знайдений для видалення',
          statusCode: 404,
        );
      } else if (response.statusCode >= 500) {
        throw NetworkException(
          message: 'Помилка серверу при видаленні користувача',
          statusCode: response.statusCode,
        );
      } else {
        throw NetworkException(
          message: 'Помилка при видаленні користувача',
          statusCode: response.statusCode,
        );
      }
    } on SocketException catch (e) {
      debugPrint('❌ Network error: $e');
      throw NetworkException(
        message: 'Помилка мережи: перевірте інтернет з\'єднання',
        originalError: e.toString(),
      );
    } on NetworkException {
      rethrow;
    } catch (e) {
      debugPrint('❌ Error: $e');
      throw NetworkException(
        message: 'Невідома помилка при видаленні користувача',
        originalError: e.toString(),
      );
    }
  }

  // Валідація email формату
  static bool _isValidEmail(String email) {
    final emailRegex = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    );
    return emailRegex.hasMatch(email);
  }

  // Фільтрування користувачів за ім'ям
  static List<User> filterUsers(List<User> users, String query) {
    if (query.isEmpty) {
      return users;
    }
    return users
        .where((user) => user.name.toLowerCase().contains(query.toLowerCase()))
        .toList();
  }
}
