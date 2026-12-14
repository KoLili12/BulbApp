# Balb для iOS

## Что понадобится

- Mac с Xcode 26 или новее.
- Симулятор iPhone с iOS 26.0 или новее.
- Интернет для доступа к `https://api.balb.app/api/v1`. На симуляторе и iPhone локальный сервер не требуется.

## Запуск в симуляторе

1. Откройте `BulbApp.xcodeproj` в Xcode. Из корня репозитория это можно сделать командой `open BulbApp.xcodeproj`.
2. В верхней панели Xcode выберите схему **BulbApp** и симулятор iPhone, например **iPhone 17 Pro**.
3. Нажмите **⌘R**. Xcode соберёт и запустит приложение. На домашнем экране оно называется **Balb**.
4. Войдите в аккаунт на удалённом сервере или зарегистрируйтесь. Локальная сессия хранится отдельно.

## Подключение к API

Проверьте [каталог тестов](https://api.balb.app/api/v1/tests) в Safari на устройстве. Сервер должен вернуть JSON, даже если список тестов пуст.

Для локальной разработки в симуляторе откройте **Product → Scheme → Edit Scheme → Run → Arguments → Environment Variables** и добавьте `BALB_USE_LOCAL_API` со значением `1`. Перезапустите приложение в Debug. Оно подключится к `http://api.localhost/api/v1`. Если локальный сервер использует Mailpit, код регистрации можно найти в [почте разработчика](http://mail.localhost).

Чтобы вернуться на удалённый сервер, снимите галочку у переменной и перезапустите приложение. Сборка Release всегда использует удалённый API.

## Структура iOS-проекта

Приложение написано на SwiftUI. Точка входа — [BulbAppApp.swift](BulbApp/BulbAppApp.swift). При запуске приложение проверяет состояние сессии в `SessionStore` и открывает `LoginView` или `MainView`. Сервисы передаются экранам через [AppEnvironment](BulbApp/Services/AppEnvironment.swift).

```text
BulbApp.xcodeproj/             Проект Xcode и схема BulbApp
BulbApp-Info.plist            Имя приложения и сетевые настройки iOS
BulbApp/
├── BulbAppApp.swift          Точка входа и выбор стартового экрана
├── Assets.xcassets/          Иконка приложения, изображения и цвета
├── Helpers/                  Темы, расширения и модификаторы SwiftUI
├── Models/                   Модели данных и игровой движок CodeNames
├── Services/                 Запросы к API, сессия и работа с Keychain
├── ViewModels/               Состояние экранов и обработка действий пользователя
└── Views/
    ├── Login/                Стартовый экран входа
    ├── Auth/                 Вход, регистрация и восстановление пароля
    ├── MainView/             Главное меню и переходы между разделами
    ├── StartGame/            Настройка игры перед запуском
    ├── Games/                Игровые экраны и общие компоненты
    │   ├── CodeNames/        Кодовые имена
    │   ├── FingrersGame/     Игра с касаниями
    │   ├── SpinGame/         Бутылочка
    │   └── TestGame/         Каталог, прохождение тестов и результаты
    ├── MyCards/              Создание и управление своими карточками
    ├── Profile/              Настройки аккаунта и психологический профиль
    └── Errors/               Экраны ошибок
Tests/                        Проверки игровой логики, тестов и профиля
```

### Как найти код нужного экрана

Например, для изменения экрана результатов теста начните с [TestResultView.swift](BulbApp/Views/Games/TestGame/TestResultView.swift). За отправку ответов и запуск AI-разбора отвечает [TestGameViewModel.swift](BulbApp/ViewModels/TestGameViewModel.swift). Форматы данных и запросы к API описаны в [TestsService.swift](BulbApp/Services/TestsService.swift).
