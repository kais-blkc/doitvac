[English](README.md) | **Русский**

# DoItVac

Минималистичный трекер прогресса целей для Android на Flutter. Добавляешь цель, записываешь, сколько сделал сегодня, смотришь, как оно складывается.

Без аккаунтов, бэкенда и рекламы. Все данные остаются на телефоне.

<p align="center">
  <img src="docs/screenshots/home.png" width="200" alt="Список целей">
  <img src="docs/screenshots/goal.png" width="200" alt="Прогресс цели и история по дням">
  <img src="docs/screenshots/edit.png" width="200" alt="Настройка цели">
  <img src="docs/screenshots/light.png" width="200" alt="Светлая тема">
</p>

## Возможности

- Цели в страницах, км, часах или своих единицах, с финишем или без
- Прогресс за сегодня, за 7 дней и среднее в день
- Прогноз даты финиша и сколько нужно делать в день, чтобы успеть к сроку
- Начальное значение для целей, начатых до установки приложения
- История по дням клетками; тап по дню, чтобы поправить или записать задним числом
- Ежедневное напоминание в выбранное время
- Свой цвет у каждой цели: готовый или любой
- Тема тёмная, светлая, системная или своя

## Стек

| | |
|---|---|
| UI | Flutter |
| Состояние | Riverpod |
| База | drift (SQLite) |
| Напоминания | flutter_local_notifications |
| Настройки | shared_preferences |

## Запуск

Нужны Flutter 3.50+ и Android SDK.

```bash
git clone https://github.com/kais-blkc/doitvac.git
cd doitvac
flutter pub get
flutter run
```

Release-сборка:

```bash
# универсальный APK, ~62 МБ
flutter build apk --release

# только arm64 (большинство современных телефонов), ~22 МБ
flutter build apk --release --target-platform android-arm64
```

APK появится в `build/app/outputs/flutter-apk/app-release.apk`. Release сейчас подписывается debug-ключом; перед публикацией нужно настроить свою подпись.

## Структура проекта

```
lib/
├── main.dart          точка входа
├── theme.dart         палитры и текстовые стили
├── data/              таблицы и запросы drift
├── logic/             подсчёты, единицы, провайдеры, настройки
├── services/          напоминания
└── screens/           экраны и виджеты
```

## Разработка

```bash
flutter test                  # тесты
dart run build_runner build   # перегенерировать код после изменения схемы БД
```
