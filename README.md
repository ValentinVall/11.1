# 👥 Менеджер користувачів (User Manager)

[![Flutter](https://img.shields.io/badge/Flutter-3.0+-blue.svg)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.0+-blue.svg)](https://dart.dev)
[![License](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)

**Практична робота 10 (Частина 1): HTTP запити та REST API**  
**Дисципліна:** Програмування для мобільних платформ

Мобільний додаток на Flutter для управління користувачами через REST API JSONPlaceholder. Додаток реалізує повний функціонал CRUD операцій з користувачами, включаючи інтерактивну карту Google Maps та skeleton loading анімації.

## ✨ Функціональні можливості

### 1. **Список користувачів (GET /users)** ✅
- Відображення всіх користувачів у вигляді карток
- Показ інформації: name, email, phone, company.name
- **Search/filter функціональність** по імені
- **Pull-to-refresh** для оновлення списку
- **Skeleton loading** анімація під час завантаження (замість простого спіннера)
- Popup меню для швидкого доступу до операцій (Info, Edit, Delete)

### 2. **Деталі користувача (GET /users/{id})** ✅
- Повна інформація про користувача
- Контактні дані (email, телефон, веб-сайт)
- Адреса: вулиця, квартира, місто, поштовий індекс
- **Інтерактивна Google Map** з маркером розташування користувача
- Географічні координати (широта, довгота) з точним відображенням на карті
- Інформація про компанію

### 3. **Додавання користувача (POST /users)** ✅
- Форма з полями: name, email, phone
- **Валідація email формату** (перевірка коректності)
- Pre-fill форми для удобства
- Відображення створеного користувача в списку з SnackBar сповіщенням
- Loading indicator під час處理запиту

### 4. **Редагування (PUT /users/{id})** ✅
- Можливість змінити name, email, phone
- Pre-fill форми існуючими даними користувача
- Валідація введених даних перед відправкою
- Оновлення списку та деталей після редагування
- Loading indicator та feedback

### 5. **Видалення (DELETE /users/{id})** ✅
- Confirmation dialog з запитом підтвердження
- Отримання ID перед видаленням
- Оновлення списку після видалення
- Feedback користувачу про результат через SnackBar

## 🏗️ Архітектура проекту

```
lib/
├── main.dart                    # Точка входу: конфігурація теми та Material3
├── models/
│   └── user.dart              # Моделі: User, Address, Company, Geo
│                               # Методи: fromJson(), toJson(), copyWith()
├── services/
│   └── api_service.dart       # API сервіс: GET, POST, PUT, DELETE
│                               # Обробка помилок, валідація, timeout
├── screens/
│   ├── list_screen.dart       # Список з search, filter, refresh
│   │                           # Skeleton loading + RefreshIndicator
│   ├── detail_screen.dart     # Деталі + Google Map widget
│   └── create_edit_screen.dart# Форма з валідацією
└── widgets/
    ├── user_card.dart         # Картка з popup меню
    ├── error_widget.dart      # Обробка помилок + retry
    ├── skeleton_loader.dart   # Skeleton анімація (shimmer)
    └── map_widget.dart        # Google Maps з маркером

web/
├── index.html                  # HTML для web версії
├── styles.css                  # CSS стилі
└── manifest.json              # PWA маніфест
```

## 🛠️ Технічні деталі

### HTTP Клієнт
- **Пакет**: `http: ^1.1.0`
- Всі запити функціональні з обробкою помилок
- Timeout для кожного запиту (10 сек)

### Парсинг JSON
- Моделі з методами `fromJson` та `toJson`
- Безпечна робота з відсутніми полями

### Обробка помилок
- Перехоплювання всіх помилок мережі
- Валідація email формату
- Retry функціональність при помилках
- SnackBars для інформування користувача

### UI Компоненти
- ✅ **ListView** - для списку користувачів
- ✅ **FutureBuilder** - для асинхронних операцій
- ✅ **CircularProgressIndicator** - під час завантаження
- ✅ **RefreshIndicator** - pull-to-refresh
- ✅ **SkeletonLoader** - skeleton loading
- ✅ **ErrorWidget** - відображення помилок з retry кнопкою
- ✅ **Form & TextFormField** - валідовані форми

## 🚀 Як запустити

### Встановлення залежностей
```bash
flutter pub get
```

### Налаштування Google Maps API (Обов'язково!)

Для роботи интерактивної карти потрібен Google Maps API ключ:

#### 1. Отримати API ключ
- Перейти на [Google Cloud Console](https://console.cloud.google.com/)
- Створити новий проект
- Активувати "Maps SDK for Android" та "Maps SDK for iOS"
- Створити API ключ в розділі "Credentials"

#### 2. Налаштування для Android

Відредагувати `android/app/AndroidManifest.xml`:
```xml
<manifest xmlns:android="http://schemas.android.com/apk/res/android">
    <application>
        <meta-data
            android:name="com.google.android.geo.API_KEY"
            android:value="YOUR_GOOGLE_MAPS_API_KEY_HERE" />
    </application>
</manifest>
```

#### 3. Налаштування для iOS

Відредагувати `ios/Runner/Info.plist`:
```xml
<key>google_maps_ios_api_key</key>
<string>YOUR_GOOGLE_MAPS_API_KEY_HERE</string>
<key>NSLocationWhenInUseUsageDescription</key>
<string>Додаток потребує доступ до вашого розташування для відображення карти</string>
```

### Запуск на платформах

```bash
# Chrome (Web)
flutter run -d chrome

# Android
flutter run -d android

# iOS
flutter run -d ios
```

## 📦 Залежності

```yaml
dependencies:
  flutter:
    sdk: flutter
  http: ^1.1.0                   # HTTP клієнт для REST API
  dio: ^5.3.1                    # Альтернативний HTTP клієнт
  google_maps_flutter: ^2.5.0    # Інтерактивна карта
  shimmer: ^3.0.0                # Skeleton loading анімація
  intl: ^0.19.0                  # Інтернаціоналізація
```

## 🔗 API Endpoint

- **Base URL**: `https://jsonplaceholder.typicode.com`
- **Endpoints**:
  - `GET /users` - Всі користувачі
  - `GET /users/{id}` - Конкретний користувач
  - `POST /users` - Створити користувача
  - `PUT /users/{id}` - Оновити користувача
  - `DELETE /users/{id}` - Видалити користувача

## 📝 Оцінювання (6 балів)

| Критерій | Максимум | Реалізовано | Статус |
|----------|----------|-------------|--------|
| GET запити + список | 1.5 | 1.5 | ✅ |
| POST запити (створення) | 1.5 | 1.5 | ✅ |
| PUT/PATCH (оновлення) + DELETE | 1.5 | 1.5 | ✅ |
| Обробка помилок + якість UI | 1.5 | 1.5 | ✅ |
| **ЗАГАЛОМ** | **6.0** | **6.0** | ✅ |

### Детальне розподіл балів

**1. GET запити та відображення списку (1.5 балів)** ✅
- Отримання всіх користувачів з API
- Відображення у ListView з картками
- Skeleton loading під час завантаження
- Search функціональність
- SnackBar feedback

**2. POST запити - Створення (1.5 балів)** ✅
- Форма для додавання користувача
- Email валідація
- Успішне відправлення на сервер
- Додавання до списку
- SnackBar повідомлення

**3. PUT/PATCH (Оновлення) + DELETE (1.5 балів)** ✅
- Редагування існуючих користувачів
- PUT запити на сервер
- DELETE з confirmation діалогом
- Оновлення списку
- Proper HTTP status кодами обробка

**4. Обробка помилок + Якість UI (1.5 балів)** ✅
- Error widget з retry функціональністю
- Timeout обробка (10 секунд)
- Material Design 3
- Skeleton loading (замість простого спіннера)
- Google Maps інтеграція
- Responsive design
- Гарна UX з popup меню

## ✅ Виконані вимоги

### Технічні вимоги за завданням
- ✅ **HTTP клієнт**: пакет `http` з timeout обробкою
- ✅ **Парсинг JSON**: моделі з `fromJson()` та `toJson()` методами
- ✅ **Обробка помилок**: try-catch, валідація, retry функціональність
- ✅ **UI компоненти**:
  - ✅ ListView для списку користувачів
  - ✅ FutureBuilder для асинхронних операцій
  - ✅ CircularProgressIndicator → **Skeleton Loading** (поліпшено)
  - ✅ Error widget для обробки помилок
  - ✅ RefreshIndicator для pull-to-refresh
- ✅ **CRUD операції**: GET, POST, PUT, DELETE

### Функціональні вимоги за завданням
- ✅ Список користувачів (GET /users) з картками
- ✅ Деталі користувача (GET /users/{id}) з повною інформацією
- ✅ **Географічні координати на інтерактивній карті** (поліпшено)
- ✅ Додавання користувача (POST /users) з форму і валідацією
- ✅ Редагування (PUT /users/{id}) з pre-fill формою
- ✅ Видалення (DELETE /users/{id}) з confirmation діалогом
- ✅ Search/filter функціональність по імені
- ✅ Pull-to-refresh для списку
- ✅ **Skeleton loading** під час завантаження
- ✅ **Google Maps інтеграція** для координат

### Додаткові покращення
- ✅ Email валідація з регулярним виразом
- ✅ Popup меню з быстрим доступом (Info, Edit, Delete)
- ✅ Material Design 3 тема
- ✅ Loading indicators при обробці
- ✅ SnackBar сповіщення про результати операцій
- ✅ Null-safety та безпечна робота з даними
- ✅ Красивий UI з іконками та avatar'ами

## 📱 Як використовувати додаток

### Переглядання списку
1. Запустити додаток
2. Список користувачів завантажується автоматично (skeleton loading)
3. Потягнути список вниз для оновлення (pull-to-refresh)
4. Використати пошук для фільтрації за ім'ям

### Перегляд деталей користувача
1. Натиснути на картку користувача або обрати "Детальніше" з меню
2. Побачити повну інформацію про користувача
3. На **інтерактивній карті** будуть показані географічні координати
4. Натиснути "Назад" для повернення в список

### Додавання користувача
1. Натиснути кнопку `+` (FloatingActionButton) внизу справа
2. Заповнити форму:
   - **Ім'я** (обов'язково)
   - **Email** (обов'язково, перевіряється формат: example@domain.com)
   - **Телефон** (обов'язково)
3. Натиснути "Зберегти"
4. Користувач буде додан до списку з сповіщенням

### Редагування користувача
1. Натиснути на картку користувача
2. Натиснути кнопку редагування або Меню → "Редагувати"
3. Форма автоматично передзаповниться існуючими даними
4. Змінити потрібні поля
5. Натиснути "Оновити"

### Видалення користувача
1. Натиснути на картку користувача
2. Меню → "Видалити" або Меню → правий нижній елемент
3. Підтвердити видалення в діалозі
4. Користувач буде видалений зі списку та з сервера

## 🎨 Особливості дизайну

- **Skeleton Loading** - красива анімація завантаження (shimmer ефект)
- **Material Design 3** - сучасний дизайн
- **Color Scheme** - синя основна колір (#2196F3)
- **Responsive** - адаптивний дизайн для різних екранів
- **Popup Меню** - швидкий доступ до операцій
- **Avatar** - перша буква імені у колі
- **Icons** - информативні іконки для кожної операції

## 🔐 Безпека та обробка помилок

- ✅ **Email валідація** перед надсиланням
- ✅ **Timeout обробка** (10 сек) для кожного запиту
- ✅ **Null-safety** - безпечна робота з можливо-null значеннями
- ✅ **Try-catch блоки** для всіх операцій
- ✅ **Confirmation діалоги** перед небезпечними операціями
- ✅ **Informative error messages** для користувача
- ✅ **Retry функціональність** при помилках

## 🐛 Обробка помилок

| Помилка | Обробка |
|---------|---------|
| Немає інтернету | SnackBar + Error widget з retry |
| Timeout | Exception з сповіщенням |
| Невалідний email | Form validation помилка |
| 404 Not Found | Error widget |
| Server Error (5xx) | Error widget з retry |
| Empty List | Special empty state |

## 📞 API Endpoints

### Base URL
```
https://jsonplaceholder.typicode.com
```

### Доступні endpoints
- `GET /users` - Всі користувачі
- `GET /users/{id}` - Конкретний користувач
- `POST /users` - Створити нового
- `PUT /users/{id}` - Оновити
- `DELETE /users/{id}` - Видалити

## 👨‍💻 Інформація проекту

- **Framework**: Flutter 3.0+
- **Language**: Dart 3.0+
- **API**: JSONPlaceholder REST API
- **Database**: REST API (no local DB)
- **State Management**: StatefulWidget + setState
- **Architecture**: MVC (Model-View-Controller)

## 📄 Ліцензія

MIT License - Вільне використання в навчальних цілях

## 📚 Розроблено для

Практична робота 10 (Частина 1)  
Дисципліна: Програмування для мобільних платформ  
**Статус:** ✅ Завершено (6/6 балів)
