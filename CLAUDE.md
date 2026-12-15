# doitvac («Цели»)

> Обновлено: 2026-12-15

## Проект

Личное минималистичное Android-приложение для отслеживания прогресса целей (страницы, км, часы, своя единица). Локальное: без бэкенда и аккаунтов.

- Flutter 3.50.1 (brew cask), Dart 3.14, drift (SQLite), Riverpod 3, flutter_local_notifications 23, shared_preferences. Шрифт Onest лежит в `assets/fonts/`.
- `applicationId`: `com.doitvac.doitvac`, версия в `pubspec.yaml` (сейчас `1.1.1+3`).
- Дизайн: https://claude.ai/artifact/8WrVHU6Abo2GezPupAH3aN, артборд «B + C. Итог» (`project/BC.dc.html`).
- Репозиторий: https://github.com/kais-blkc/doitvac, ветка `main`. README в двух версиях: `README.md` (en) и `README.ru.md`, править синхронно.

## Запуск и проверка

```bash
flutter test                                              # 22 теста
dart analyze                                              # остаются info deprecated_member_use про material.dart
dart run build_runner build                               # после правок lib/data/database.dart
flutter build apk --release                               # универсальный APK, ~62 МБ
flutter build apk --release --target-platform android-arm64   # для телефона, ~22 МБ
adb install -r build/app/outputs/flutter-apk/app-release.apk  # поверх, данные сохраняются
```

- Обе release-команды пишут в один файл `app-release.apk`. Сейчас там универсальный 1.1.1, лёгкий скопирован в `app-arm64.apk` рядом.
- На машине нет AVD; Xcode не установлен; у Android SDK нет `cmdline-tools` (сборке APK это не мешает). UI проверялся временными widget-тестами со скриншотами через `matchesGoldenFile`.
- В widget-тестах с drift запросы к базе нельзя ждать через `tester.runAsync` (дедлок с fake-async): ждать, прокачивая `tester.pump`.

## Конвенции

- С пользователем общаться по-русски, просто и без канцелярита. UI-тексты на русском, на «ты».
- Дизайн: минимализм, без градиентов, теней карточек, мотивационных фраз и дефолтного Material-вида.
- Цвета только через палитру `context.p` (`lib/theme.dart`), не хардкодить. Цвет цели — через `context.p.accent(goal.color)` (подгоняет контраст под фон), текст на заливке — `onColor(fill)`.
- Текстовые стили — через `ts(size, w: ...)`: Onest вариативный, вес нужно задавать и осью `wght`.
- Splash выключен; новые кликабельные элементы оборачивать в `Pressable`.
- `LayoutBuilder` не класть внутрь `AlertDialog` (падает на intrinsic-размерах) — `color_picker.dart` поэтому на `Dialog`.
- Новая колонка в базе = поднять `schemaVersion` + шаг в `onUpgrade`: у пользователя могут быть данные, терять нельзя.
- `compileSdk = 37` задан явно (требуют зависимости), включён desugaring (нужен уведомлениям), иконка уведомления защищена от shrink в `android/app/src/main/res/raw/keep.xml`.

## Архитектура

Поток: `screens` → `logic/providers` → `data/database` → SQLite.

- `lib/main.dart` — точка входа, выбор темы, русская локаль.
- `lib/theme.dart` — `Palette` (dark / light / из цвета фона), контраст, `goalColors`, `ts()`.
- `lib/data/database.dart` — таблицы `Goals`, `Entries`; схема v2. Одна запись `Entries` = итог за день по цели. Дни хранятся как номер дня от 1970-01-01 (`dayOf` / `dateOf`).
- `lib/logic/stats.dart` — все подсчёты. Среднее — по всем дням включая пустые, без `initial`. Неделя — последние 7 дней. Норма к сроку считается от остатка на начало дня.
- `lib/logic/units.dart` — единицы, склонения, формат и парсинг чисел.
- `lib/logic/providers.dart` — Riverpod-провайдеры, «сегодня» обновляется на resume.
- `lib/logic/settings.dart` — выбор темы в shared_preferences.
- `lib/services/reminders.dart` — ежедневное уведомление (inexact), id уведомления = id цели.
- `lib/screens/` — `home_screen`, `goal_screen`, `goal_form_screen` (создание и настройка цели), `settings_screen` (тема).
- `lib/screens/widgets/` — `day_grid` (клетки, 2 недели на страницу), `entry_sheet` (прибавить / задать итог дня), `goal_menu` (долгий тап и `⋮`), `color_picker`, `pressable`.

## Текущая работа

Версия 1.1.1 собрана. Готово: цели с финишем и без, начальное значение, срок и норма в день, история по дням с правкой задним числом, напоминание с выбором времени, свой цвет цели, темы, контекстное меню цели, эффекты нажатия.

## Открыто / TODO

- На реальном телефоне со стороны Claude не проверялось, в частности доставка напоминаний (в тестах `Reminders` был заглушкой).
- RAM не измеряли (`adb shell dumpsys meminfo com.doitvac.doitvac`).
- Release подписан debug-ключом; для Google Play нужен свой ключ.
