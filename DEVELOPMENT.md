# Разработка клиента «Стужик»

> Памятка для новой сессии. Актуально на **21.12.2026**.
> Перед началом сверься с `git status`, `git diff` и `README.md`: пользователь
> часто сам правит UI и держит незакоммиченные изменения.

## 0. Быстрый старт для новой сессии

Скопируй в чат:

```text
Разрабатываем Flutter-клиент «Стужик» в /home/ninewer/StudioProjects/flutter_schedule.
Сначала прочитай DEVELOPMENT.md в корне проекта.
Сервер расписания: /home/ninewer/Downloads/hosting (FastAPI, API 2.4.0),
документация сервера — APP_DEVELOPMENT.md и server.py.
Стек: Flutter 3.44 / Dart 3.12, bloc/flutter_bloc, Hive, go_router, http,
flutter_solar_icons, screen_size_adapter.
Пользователь часто сам меняет UI — сохраняй его правки, не переформатируй
чужие файлы и не меняй код, если просят только документацию.
Задача: <что нужно сделать>.
```

Минимум, что нужно знать сразу:

- основной экран — расписание (`/schedule`), стартовая вкладка;
- `latest_date` и группа нигде не захардкожены — даты берутся из `/getDates`,
  подсказка из `detail` ответа `404`;
- сервер отдаёт JSON-объекты; дата — ISO `YYYY-MM-DD`; кириллица и `/` в
  path-параметрах кодируются;
- Web-клиент работает с относительным `/api` на том же домене, мобильный —
  с абсолютным адресом;
- в нижней навигации нет `InkWell` — используется `AnimatedTapIcon`;
- новые иконки по возможности берутся из `flutter_solar_icons`.

## 1. Что это за проект и что поменялось недавно

«Стужик» — клиент к серверу расписания колледжа. Умеет:

- показывать расписание группы, преподавателя или кабинета на выбранный день;
- недельный datepicker в нижнем bottom sheet (сейчас Пн–Сб, 6 дней);
- раскрывать bottom sheet вверх: избранные фильтры + вкладки «Группы»,
  «Преподаватели», «Кабинеты»;
- хранить избранные фильтры, выбранный фильтр и заметки к парам в Hive;
- кэшировать расписание на 10 минут;
- обрабатывать `404` как нормальный ответ: «на эту дату расписания нет» +
  переход на последнюю доступную дату;
- иметь три вкладки: «Новости» (заглушка), «Расписание», «Профиль» (заглушка);
- работать в светлой/тёмной теме (`ThemeMode.system`).

Крупные изменения последнего времени (декабрь 2026):

- **Web + FastAPI на одном домене.** Web по умолчанию использует базовый путь
  `/api`; backend (`server.py`) отдаёт Flutter Web из `frontend/`, API под
  `/api/*`, SPA-fallback для `/schedule`, `/profile`, `/news`. Сборка и
  копирование — скриптом `./build_web.sh` (см. `README.md`).
- **Продакшн-адреса.** Android по умолчанию — `https://stujik.ninewer.online`
  (не `10.0.2.2`!), Web — `/api`, desktop/iOS — `http://127.0.0.1:8000`.
  API умеет нормализовать относительный путь `/api` и сохраняет ведущий `/`.
- **Ребрендинг.** Название приложения «Стужик», иконки через
  `flutter_launcher_icons` (`assets/icons/app_icon*.png`), обновлены
  Android/iOS/desktop-иконки и подписи.
- **Масштабирование UI.** `ScreenSizeAdapter` с `designSize: Size(412, 917)`
  оборачивает `MaterialApp.router`.
- **Иконки.** Активно используется `flutter_solar_icons` (генератор виджетов
  по одному файлу на иконку).
- **Нижняя панель.** Свой `AppBottomBar`; `InkWell` убран, кнопки используют
  `AnimatedTapIcon`; кнопки фиксированного размера 96×64.
- **Расписание.** Нижний bottom sheet с datepicker, избранным и вкладками
  фильтров; панель сообщает свою высоту, список пар получает нижний отступ.
  Карточка пары теперь раскрывается по тапу (заметка и карандаш внутри).
- **Деплой APK и QR.** См. раздел README «Публикация APK и QR-коды»;
  APK кладётся в `/opt/stujik-server/apks/stujik.apk`, ссылка постоянная.

## 2. Запуск и окружение

Окружение на машине разработчика:

- Flutter 3.44.6 stable, Dart 3.12.2;
- Windows/Linux/macOS/iOS/Web цели в проекте;
- локальный backend: `/home/ninewer/Downloads/hosting`;
- продовый домен: `https://stujik.ninewer.online` (systemd
  `stujik-server.service`, Uvicorn на `127.0.0.1:8001`, Nginx reverse proxy);
- фронт для продакшна лежит в `/opt/stujik-server/frontend` (копируется
  `build_web.sh`).

Локальный сервер:

```bash
cd /home/ninewer/Downloads/hosting
START_SCHEDULE_PARSER=0 .venv/bin/uvicorn server:app --reload
# http://127.0.0.1:8000/health, /docs
```

Клиент:

```bash
cd /home/ninewer/StudioProjects/flutter_schedule
flutter pub get
flutter run -d linux
# или flutter run -d chrome / Android/iOS
```

Проверки (перед завершением задачи):

```bash
flutter analyze
flutter test
flutter build linux --debug
```

Web-сборка и выкладка:

```bash
./build_web.sh              # ищет /opt/stujik-server, ~/Downloads/hosting, ../stujik-server
./build_web.sh /opt/stujik-server
# или BACKEND_DIR=/opt/stujik-server ./build_web.sh
```

`build_web.sh` делает `flutter pub get`, `flutter build web --release` и
копирует `build/web/.` в `$BACKEND_DIR/frontend/`. После копирования backend
нужно перезапустить. Старые корневые API-маршруты (`/getGroups`, `/health`)
оставлены для мобильных клиентов; Web ходит на `/api/...`.

Android release:

```bash
flutter build apk --release
# build/app/outputs/flutter-apk/app-release.apk
rsync -a build/app/outputs/flutter-apk/app-release.apk \
  root@2.26.0.230:/opt/stujik-server/apks/stujik.apk
```

Секреты `android/key.properties` и `android/*.jks`/`upload-keystore.jks`
лежат локально и в `.gitignore` — **не коммитить и не выводить в чат**.

## 3. Архитектура и карта файлов

```text
lib/
├── main.dart                    DI, MultiBlocProvider, ScreenSizeAdapter, MaterialApp.router
├── core/
│   ├── database/hive_init.dart  регистрация адаптеров Hive (без deleteFromDisk)
│   └── theme/
│       ├── app_color_scheme.dart
│       ├── app_theme.dart       light/dark темы
│       └── app_typography.dart  Bruk/Nunito, маппинг в TextTheme
├── data/
│   ├── datasources/
│   │   ├── api_client.dart      HTTP, UTF-8, typed errors, 404 latest_date
│   │   ├── lessons_remote_source.dart
│   │   └── lessons_local_source.dart  Hive-кэш расписания
│   ├── exceptions/exceptions.dart
│   ├── models/
│   │   ├── lesson_model.dart (+ .g.dart)
│   │   ├── filter_model.dart (+ .g.dart)
│   │   ├── schedule_result.dart
│   │   └── bell_model.dart      (сейчас не используется)
│   ├── repository/
│   │   ├── lessons_repo.dart
│   │   ├── filters_repo.dart
│   │   └── notes_repo.dart
│   └── use_cases/               интерфейсы репозиториев
├── domain/
│   ├── lessons_cubit.dart / lessons_state.dart
│   ├── filters_cubit.dart / filters_state.dart
│   └── notes_cubit.dart
├── presentation/
│   ├── navigation/
│   │   ├── app_router.dart      GoRouter, AppRoutes, AppShell
│   │   └── app_bottom_bar.dart  AppBottomBar, AppBottomBarButton
│   ├── pages/
│   │   ├── schedule_page.dart
│   │   ├── news_page.dart
│   │   └── profile_page.dart
│   └── util/
│       ├── date/date_picker.dart, date_picker_card.dart,
│       │        schedule_bottom_sheet.dart
│       ├── filters/filter_picker.dart  (полный modal-пикер, сейчас не привязан к UI)
│       ├── schedule/schedule_list.dart, schedule_list_item.dart
│       ├── settings/server_settings_dialog.dart
│       └── useful/animated_tap_icon.dart, overflow_marquee.dart,
│                section_placeholder.dart
└── settings/api_config.dart      адрес сервера, SharedPreferences

assets/
├── fonts/                        Nunito-Regular/Medium/Bold, BRUK-Regular
└── icons/                        app_icon.png, app_icon_foreground/background.png

test/
├── data_layer_test.dart          ApiClient/RemoteSource/ApiConfig/LessonsState
├── lessons_local_source_test.dart
├── schedule_page_test.dart
├── app_navigation_test.dart
└── support/fakes.dart            FakeLessonsRepo/FakeFiltersRepo/FakeNotesRepo
```

Поток данных:

```text
main()
  apiConfig.load()  -> SharedPreferences
  initHive()        -> LessonAdapter(0), FilterAdapter(1)
  ApiClient
  LessonsRepo / FiltersRepository / NotesRepo
  MultiBlocProvider(LessonsCubit, FiltersCubit, NotesCubit)
  ScreenSizeAdapter(designSize: 412x917)
  MaterialApp.router(createAppRouter())
    AppShell -> StatefulShellRoute.indexedStack
      /news -> NewsPage
      /schedule -> SchedulePage
      /profile -> ProfilePage
```

Слой данных не импортирует Flutter-виджеты. Исключения сети/HTTP —
`ApiException`-наследники (`NetworkException`, `ServerException`,
`ScheduleNotFoundException`, `BadRequestException`, `UnauthorizedException`,
`RateLimitException`, `ApiFormatException`). Cubit'ы превращают их в состояние.
Hive — необязательный слой: ошибки кэша/заметок/избранного не должны ломать
экран (исключения ловятся в repos/cubit).

## 4. Навигация и нижняя панель

`lib/presentation/navigation/app_router.dart`:

- `AppRoutes`: `/news`, `/schedule`, `/profile`.
- `createAppRouter({initialLocation = '/schedule'})` — фабрика (не глобальный
  синглтон, чтобы тесты могли создать независимый роутер).
- `/` редиректится на `/schedule`.
- `StatefulShellRoute.indexedStack` с ветками в порядке: news, schedule, profile.
  Индекс ветки = `navigationShell.currentIndex`.
- `AppShell` — `Scaffold` с `body: navigationShell` и своим
  `bottomNavigationBar: AppBottomBar`.
- `errorBuilder` — простой экран «Страница не найдена».

`AppShell._tabs` использует Solar-иконки: `FeedLinear/Bold`,
`CalendarLinear/Bold`, `UserLinear/Bold`. `itemBuilder` возвращает
`AppBottomBarButton`.

`lib/presentation/navigation/app_bottom_bar.dart`:

- `AppBottomBar` — `Material` (`surfaceContainer`, elevation 0) + `SafeArea` +
  `SizedBox(height: 80)` + `Row(mainAxisAlignment: center)`. **Слотовые
  `Expanded` убраны пользователем**: кнопки фиксированные, 96×64, идут по
  центру. `itemCount` и `itemBuilder(context, index, selected, onTap)`.
- `AppBottomBarButton` — `Semantics(button, selected, label)` →
  `MouseRegion(cursor: click)` → `AnimatedTapIcon` → карточка 96×64
  (`margin` по горизонтали 6, radius 12, фон `secondaryContainer` у
  выбранной / `surfaceContainerHighest` у остальных) → `AnimatedSwitcher`
  линейной/жирной Solar-иконки + подпись.
- **В навигации намеренно нет `InkWell`/`InkResponse`** — не возвращай их без
  просьбы. Нажатие обрабатывает `AnimatedTapIcon`
  (`lib/presentation/util/useful/animated_tap_icon.dart`): масштаб 1 → `pressedScale`,
  `onTap` на `onTapUp`, сброс через `Future.delayed(100ms)`, кривая `easeOut`,
  500 мс. Пользователь сам настраивал эти анимации.
- Чтобы добавить вкладку: добавить `StatefulShellBranch`/`GoRoute` в
  `app_router.dart`, затем `_TabInfo` с Solar-иконками и подписью. Индексы
  веток и `_tabs` должны совпадать.

## 5. Экран расписания

`lib/presentation/pages/schedule_page.dart` — `StatefulWidget`:

- `_selectedDate` (LocalDate), `_filter` (Filter?), `_bootstrapping`,
  `_sheetExpanded`, `_sheetFilterType`, `_sheetHeight`.
- `initState` → post-frame `_bootstrap()`:
  1. `FiltersCubit.initialize()` — восстанавливает последний выбранный фильтр,
     иначе грузит группы и берёт первую;
  2. `LessonsCubit.resolveInitialDate()` — берёт `/getDates` и выбирает
     сегодня, если оно есть, иначе ближайшую прошедшую, иначе первую
     доступную; если дат нет — сегодня;
  3. выставляет `_filter`, `_selectedDate`, `_sheetFilterType =
     filter?.type ?? group`, `_sheetExpanded = false`;
  4. `_load(date, filter)`.
- `_load` вызывает `LessonsCubit.loadSchedule/refreshSchedule`, затем
  `NotesCubit.loadNotes(date, groups)` для всех групп из полученных пар.
- `_onDateSelected` меняет дату, сворачивает панель и грузит расписание.
- `_applyFilter(filter)`: если фильтр тот же — просто сворачивает панель;
  иначе сворачивает, `FiltersCubit.select`, ставит `_filter` и
  `_sheetFilterType = filter.type`, грузит расписание.
- `_setSheetExpanded(expanded)` + `_ensureSheetData()`: при раскрытии грузит
  избранное (`loadSavedFilters`) и активную вкладку (`load(_sheetFilterType)`),
  если в cubit'е ещё не тот тип/пусто.
- `_setSheetFilterType(type)` — переключает вкладку и грузит соответствующий
  справочник; `_reloadSheetFilters()` — force-refresh активной вкладки.
- `_toggleCurrentFavorite` / `_removeFavorite` — избранное.
- `bottomSheet` — `ScheduleBottomSheet` с коллбэками; `onHeightChanged`
  обновляет `_sheetHeight`. Список пар получает `bottomPadding:
  _sheetHeight + 16`, а `_messageView` центрирует сообщение в
  `maxHeight - _sheetHeight`. Так список можно доскроллить из-под панели.
- Ошибки/404: при наличии старых пар рисуется баннер сверху (не очищает
  список), иначе — `_messageView` с кнопкой «Повторить»/«Открыть дд.мм».
- **AppBar сейчас без действий**: блок `actions` закомментирован в `build()`
  (около строк 262–275). Импорт `settings.dart` удалён; `_openFilterPicker`
  и `_openServerSettings` оставлены с `// ignore: unused_element` и не
  используются. Поэтому сейчас недоступны: полный modal-пикер фильтров
  (`filter_picker.dart`) и диалог адреса сервера (`server_settings_dialog.dart`).
  Не удаляй эти файлы/методы без уточнения — пользователь может вернуть
  кнопки.
- `_buildBanner` использует `LessonsState.suggestedDate` (из `detail` 404 или
  из `/getDates`). `latest_date` не хардкодится.

### Нижний bottom sheet и datepicker

`lib/presentation/util/date/schedule_bottom_sheet.dart`:

- `ScheduleBottomSheet` принимает дату, `availableDates`, выбранный фильтр,
  `FiltersState`, активную вкладку (`filterType`), `expanded`,
  коллбэки выбора/избранного/обновления и `onHeightChanged`.
- Высота: `collapsedHeight` измеряется по шапке (`_headerKey`, handle +
  `DatePicker`) после кадра; `expandedHeight = max(collapsed, maxHeight * 0.80)`.
  `AnimatedContainer` (сейчас 500 мс, `Curves.easeInOut`), `Clip.hardEdge`,
  верхний радиус 24, фон `surfaceContainer`.
- Свёрнуто: только ручка + `DatePicker`. Раскрыто: `Expanded` с избранным и
  вкладками фильтров.
- **Ручка:** `SizedBox(height: 30)`, `AnimatedRotation` (1000 мс,
  `Curves.elasticOut`) с `AltArrowDownLinearIcon` (поворот 0 / 0.5). В коде
  рядом закомментирован старый вариант с полоской. Пользователь уже несколько
  раз менял ручку (просил убрать стрелку, потом вернул) — смотри текущий файл,
  не опирайся на старые сообщения. Импорт `alt_arrow_up.dart` сейчас
  не используется (analyzer warning). Тап по ручке и вертикальный drag шапки
  (±24 px) переключают `expanded`.
- **Важно про анимацию:** контент рисуется при `expanded == true` сразу, а
  `AnimatedContainer` растягивается 500 мс. В тестовом окне 800×600 это даёт
  `RenderFlex overflowed by 192 pixels` в колонке раскрытого контента
  (см. раздел «Известные проблемы»). Если чинить — сохранить фиксированные
  вкладки или сделать раскрытый контент overflow-безопасным.
- Раскрытый контент:
  - «Избранное»: `StarLinearIcon` / `StarBoldIcon` (добавить/убрать текущий
    фильтр); горизонтальный `ListView` `InputChip` (высота 32, выбранный —
    `primaryContainer`, крестик удаляет, тап выбирает);
  - заголовок «Фильтры» + `RefreshLinearIcon`;
  - `_FilterTypeTabs` — три вкладки (`Группы`, `Преподаватели`, `Кабинеты`),
    иконки `UsersGroupRoundedLinearIcon`, `UserLinearIcon`,
    `Buildings2LinearIcon`; активная — `primaryContainer`;
  - список чипов (`ChoiceChip`) активной вкладки — `ListView` с `Wrap`,
    скроллится отдельно, вкладки остаются на месте. При загрузке — спиннер,
    ошибке — текст + «Повторить», пусто — «Список пуст».
- `DatePicker` (`date_picker.dart`):
  - неделя начинается с понедельника, показывается **6 дней (Пн–Сб)** —
    `List.generate(6, ...)`; `_dayNames` содержит 7;
  - `Container` с верхними радиусами 24, фон `surfaceContainer`, padding
    `fromLTRB(8, 8, 8, 0)`, `Column(mainAxisSize: min)` — это важно для
    измерения высоты в bottom sheet;
  - стрелки недели — Solar `AltArrowLeft/RightLinearIcon`;
  - `DatePickerCard`: выбранный — `onSurfaceVariant`, обычный —
    `surfaceContainerHigh`, radius 16, точка наличия расписания.
  - `didUpdateWidget` синхронизирует отображаемую неделю с выбранной датой.
- `ScheduleBottomSheet._afterFrame` измеряет шапку и сообщает `_targetHeight`
  родителю через `onHeightChanged`; родитель обновляет `_sheetHeight` и
  перестраивает отступы.

### Список пар и заметки

- `schedule_list.dart` — `ListView.builder` с `AlwaysScrollableScrollPhysics`,
  `bottomPadding`, `flutter_animate` (задержка `index * 50`, fadeIn, scaleY).
- `schedule_list_item.dart` — `StatefulWidget`:
  - тап по карточке раскрывает/сворачивает её (`_isExpanded`);
  - долгое нажатие и карандаш в раскрытой части открывают диалог заметки;
  - `AnimatedSize` 1000 мс `elasticOut`;
  - `AnimatedSwitcher` 1000 мс / reverse 200 мс, `elasticOut`/`ease`,
    `FadeTransition` + `SizeTransition` (`axisAlignment: -1` — устаревший
    параметр, analyzer info);
  - номер пары — квадрат 45×45 `onSurfaceVariant`, кабинет — 80 px, стиль
    берётся из `AppTypography` (`headlineLarge` — Bruk);
  - заметка в `NotesCubit` хранится по ключу `group|lessonNumber`; в Hive —
    `notesBox`, ключ `${date}_$group`, значение `Map<int,String>`;
  - старый метод `_clearNote` сейчас не используется (analyzer warning).
- `notes_repo.dart` — Hive-ошибки проглатываются, пустая заметка удаляет
  запись; `NotesCubit.loadNotes` собирает заметки по нескольким группам
  (для преподавателя/кабинета).

## 6. API, модели и данные

### Эндпоинты

| Что | Метод |
| --- | --- |
| Даты | `GET /getDates` |
| Группы | `GET /getGroups` (последняя дата) |
| Все преподаватели | `GET /getAllTeachers` |
| Все кабинеты | `GET /getAllRooms` |
| Расписание группы | `GET /getLessonByGroup/{group}?date=YYYY-MM-DD` |
| Расписание преподавателя | `GET /getLessonByTeacher/{teacher}?date=YYYY-MM-DD` |
| Расписание кабинета | `GET /getLessonByRoom/{room}?date=YYYY-MM-DD` |

Web использует те же пути с префиксом `/api`. Сервер также поддерживает
`/health` (`latest_date`, `version`), `/docs`, legacy-маршруты. Источник
истины — `APP_DEVELOPMENT.md` и `server.py` в `hosting`; сервер без
необходимости не менять.

Правила:

- даты только `YYYY-MM-DD`;
- path-сегменты кодируются через `Uri.replace(pathSegments: ...)` — кириллица,
  пробелы, `/` внутри кабинета (`318/418` → `318%2F418`);
- `404` — нормальный ответ; из `detail` извлекается «Последняя доступная
  дата» (регулярка в `ApiClient`), но только если есть фраза-маркер;
- `400`, `401/403`, `413`, `429`, `5xx` → typed exceptions;
- UTF-8 декодируется из `bodyBytes` (не `response.body`).

### Модели

- `Lesson`: `id`, `date`, `group`, `lessonNumber` (int, может быть 0),
  `number` (string-дубль для старых клиентов), `subject`, `teacher` (может
  быть пустым/несколько ФИО), `room` (может быть пустым, `318/418`),
  `isDistance` (из `DO: 0/1`). Hive typeId 0, поля 0..8. `Lesson.fromJson`
  безопасно парсит отсутствующие поля.
- `Filter`: `type` (`FilterTypes.group/teacher/room`) + `value`; Hive typeId 1;
  есть `==`/`hashCode`, `toJson/fromJson`, `FilterTypes.label` (ед. ч.) и
  `pluralLabel` (для вкладок/заголовков).
- `ScheduleResult`: `date` (реальная дата ответа), `lessons`, `availableDates`,
  `fromCache`.

### Адрес сервера

`lib/settings/api_config.dart`, глобальный `apiConfig` (ChangeNotifier):

- `SharedPreferences` ключ `api_base_url`;
- дефолты: Web → `/api`; Android → `https://stujik.ninewer.online`;
  остальные (Linux/Windows/macOS/iOS) → `http://127.0.0.1:8000`;
- `_normalize`: пустой адрес — ошибка; относительный `/api` (но не `//host`)
  разрешён; адрес без схемы получает `http://`; хвостовой `/` убирается;
- `endpoint(pathSegments, query)` сохраняет ведущий `/` у относительного
  адреса (иначе `Uri.replace` съедает его);
- `setBaseUrl` бросает `FormatException`; диалог
  `showServerSettingsDialog` живёт в `presentation/util/settings/`.
  Сейчас кнопки настроек в AppBar закомментированы, в профиле плитка сервера
  тоже закомментирована. В `README.md` таблица дефолтов может отставать —
  сверяйся с `api_config.dart`.

### Репозитории, кэш и Hive

- `ApiClient` — единый `http.Client`, таймаут 15 с, `buildUri`, `getJson`.
- `LessonsRemoteSource` — `getLessonByGroup/Teacher/Room`, парсит `schedule`,
  сортирует по `lessonNumber`.
- `LessonsLocalSource` — Hive box `scheduleCacheBox` (dynamic): ключ
  `type|value|date.data` (List<Lesson>) и `.savedAt` (millis). Ошибки Hive
  возвращают `null`/игнорируются.
- `LessonsRepo` — TTL 10 минут. Свежий кэш отдаётся без сети; при
  `NetworkException`/`ServerException`/`RateLimitException` — fallback на
  старый кэш; при `404`/`400` kэш не подсовывается; `refreshLessons` всегда
  идёт в сеть и обновляет кэш. `getAvailableDates` читает `/getDates`,
  валидирует ISO и сортирует.
- `FiltersRepository` — in-memory кэш 10 минут на тип; группы из
  `/getGroups`, преподаватели из `/getAllTeachers`, кабинеты из
  `/getAllRooms`. Избранное — Hive box `filtersBox` (`Filter`, ключ
  `type:value`). Выбранный фильтр — Hive box `settingsBox` (String JSON,
  ключ `selectedFilter`). Все Hive-операции необязательны: ошибки возвращают
  пустой список/null.
- `NotesRepo` — box `notesBox` (`Map`), ключ `${date}_$group`.
- `hive_init.dart` — `Hive.initFlutter()` + регистрация `LessonAdapter` (0) и
  `FilterAdapter` (1); **`Hive.deleteFromDisk()` убран**, данные переживают
  перезапуск. После изменения Hive-моделей: `dart run build_runner build
  --delete-conflicting-outputs` (или `flutter pub run build_runner build`).
- `FiltersCubit`: `initialize`, `load(type, forceRefresh)`, `select`,
  `loadSavedFilters`, `toggleSavedFilter`, `removeSavedFilter`.
- `FiltersState`: `status`, `type`, `items`, `selected`, `savedFilters`,
  `errorMessage`, `isSaved(filter)`.

## 7. Темы, шрифты и иконки

- `AppTheme.light` / `AppTheme.dark` (`lib/core/theme/app_theme.dart`) используют
  `AppColorScheme` и `AppTypography.textTheme`; `MaterialApp.router` —
  `themeMode: ThemeMode.system`. Не меняй цвета/шрифты без просьбы — это
  авторский стиль пользователя.
- `AppTypography`:
  - `Bruk`: `displayLarge` (hero, 36), используется для заголовка «Расписание»
    и крупных текстов;
  - `Nunito`: `headlineLarge` (32), `headlineMedium` (26), `bodyLarge` (20),
    `bodyMedium` (16), `bodySmall` (14);
  - остальные `label*`/`titleMedium` берутся из Material-дефолтов.
- Шрифты лежат в `assets/fonts/`: `Nunito-Regular.ttf`,
  `Nunito-Medium.ttf`, `Nunito-Bold.ttf`, `BRUK-Regular.ttf` и прописаны в
  `pubspec.yaml`. Если сборка пишет «unable to locate asset entry» — проверь
  наличие файлов и `pubspec.yaml`.
- **Solar icons**: пакет `flutter_solar_icons` подключает каждый стиль/иконку
  отдельным файлом:
  ```dart
  import 'package:flutter_solar_icons/linear/refresh.dart';
  RefreshLinearIcon(size: 20.0); // цвет наследуется из IconTheme, если color == null
  ```
  Класс называется `<PascalName><Style>Icon`: `linear/star.dart` →
  `StarLinearIcon`, `bold/star.dart` → `StarBoldIcon`,
  `linear/users_group_rounded.dart` → `UsersGroupRoundedLinearIcon`.
  Уже используются: feed, calendar, user (linear+bold), star (linear+bold),
  refresh, alt_arrow_left/right, alt_arrow_down, buildings_2, user,
  users_group_rounded, filter, pen_new_square, tuning, settings.
  Для новых иконок по возможности выбирай Solar, а не Material `Icons.*`.
- Иконки приложения: `flutter_launcher_icons` в `dev_dependencies`,
  конфиг в `pubspec.yaml` (`assets/icons/app_icon.png`,
  `app_icon_foreground.png`, фон `#847CB8`). После смены иконок:
  `dart run flutter_launcher_icons`.

## 8. Тесты: как устроены и текущее состояние

Запуск:

```bash
flutter analyze
flutter test
```

Файлы:

- `test/support/fakes.dart` — `FakeLessonsRepo` (`success(lessons)` /
  `notFound(latestDate)`; даты 2000-01-01/02, чтобы не зависеть от сегодня),
  `FakeFiltersRepo` (выбранная группа `9ПР-2.25`, группы `9ПР-2.25` и
  `9АБД-1.25П`, избранное в памяти), `FakeNotesRepo`,
  `buildSchedulePageTestApp(...)`, `buildRoutedTestApp(...)`,
  `sampleLesson()`, `sampleLessons(count)`.
- `test/data_layer_test.dart` — `Lesson`, `LessonsRemoteSource` (пути,
  кодирование, 404/latest_date), `ApiConfig` (`/api`, абсолютный адрес),
  `LessonsState.suggestedDate`.
- `test/lessons_local_source_test.dart` — Hive-кэш (изоляция по фильтру/дате,
  DO).
- `test/schedule_page_test.dart` — экран расписания, 404, скролл над sheet,
  раскрытие sheet, избранное, вкладки.
- `test/app_navigation_test.dart` — нижняя навигация и сохранение состояния.

Нюансы тестов:

- стандартная тестовая поверхность 800×600 (меньше реального телефона),
  поэтому раскрытый bottom sheet в тестах может быть тесным;
- `flutter_animate` в списке использует задержки `index * 50` мс: после
  прокрутки большого списка нужно `await tester.pump(const Duration(seconds: 3))`
  + `pumpAndSettle`, иначе тест падает на «Timer is still pending»;
- `pumpAndSettle()` не всегда дожидается таймеров задержанных анимаций;
- при изменении UI обновляй ожидания тестов, а не подгоняй UI под старые тесты.

### Текущее состояние на 21.12.2026 (после свежих правок пользователя)

`flutter analyze` — **4 замечания** (не исправлены, чтобы не трогать код без
просьбы):

1. `schedule_bottom_sheet.dart:15` — unused import `alt_arrow_up.dart`;
2. `schedule_bottom_sheet.dart:172` — unused local `colors` в `_buildHandle`;
3. `schedule_list_item.dart:158` — `axisAlignment` deprecated → `alignment`;
4. `schedule_list_item.dart:235` — unused `_clearNote`.

`flutter test` — **6 падений**, в основном устаревшие ожидания после
изменений UI:

- `app_navigation_test`: ждёт текст «Сервер» в профиле, но плитка сервера
  закомментирована;
- `schedule_page_test` «shows schedule with note»: заметка теперь внутри
  раскрытой карточки (нужен тап по паре);
- `schedule_page_test` «schedule scrolls above the date picker sheet»:
  pending timer от отложенных анимаций списка (нужен дополнительный pump);
- `drag up opens favorites and filter tabs`, «adds favorite and selects another
  group», «switches filter type tabs»: `RenderFlex overflowed by 192 pixels`
  в раскрытом bottom sheet во время/после анимации высоты (см. раздел про
  `ScheduleBottomSheet`).

Это не повод откатывать правки пользователя — тесты и overflow стоит
починить отдельной задачей с сохранением текущего внешнего вида.

## 9. Известные особенности и незавершённое

- AppBar расписания: `actions` закомментированы, импорт `settings.dart`
  удалён; `_openFilterPicker` и `_openServerSettings` используются только в
  закомментированном коде и помечены `// ignore: unused_element`. Полный
  `filter_picker.dart` и `server_settings_dialog.dart` сейчас не доступны
  из UI.
- `profile_page.dart`: плитка «Сервер» закомментирована вместе с импортом
  `api_config.dart`; «Профиль» — заглушка, «Текущий фильтр» показывает
  выбранный фильтр. Иконки профиля пока Material.
- `news_page.dart` — заглушка `SectionPlaceholder`.
- `bell_model.dart` не используется.
- Ручка bottom sheet: текущая реализация — Solar-стрелка `AltArrowDownLinearIcon`
  с поворотом; в коде остались закомментированные полоска и импорт
  `alt_arrow_up.dart`.
- `android/app/build.gradle.kts`: добавлен блок release-подписи из
  `key.properties`, но ниже остался **второй** `buildTypes { release {
  signingConfig = debug } }` из шаблона — в Kotlin DSL он переопределяет
  release-подпись на debug. Также `proguardFiles` ссылается на
  `android/app/proguard-rules.pro`, а файла сейчас нет. Проверь перед
  релизной сборкой; `key.properties` и `*.jks` не коммитить.
- `android/key.properties` и `android/upload-keystore.jks` есть локально,
  игнорируются git.
- В рабочем дереве есть неотслеживаемые файлы: `build_web.sh`, `dist/qr/*`
  (QR-коды, описаны в README), `android/build/` (сборочный мусор) и
  `root@2.26.0.230` — 54 МБ APK, похоже, случайно сохранённый файл с именем
  хоста; в проекте не используется.
- `README.md` — пользовательская/деплой-документация (Web, APK, QR, адреса),
  местами может отставать от кода (например, Android-дефолт в README указан
  как `10.0.2.2`, а в коде — `https://stujik.ninewer.online`). Сверяйся с
  `api_config.dart`.
- Прод: `https://stujik.ninewer.online`, `/api`, systemd
  `stujik-server.service` (127.0.0.1:8001) + Nginx HTTPS; frontend копируется
  `build_web.sh` в `/opt/stujik-server/frontend`.

## 10. Правила работы в этом проекте

1. **Сначала `git status` / `git diff`.** В рабочем дереве часто есть
   незакоммиченные правки пользователя. Не откатывай и не перезаписывай их.
2. **Не запускай `dart format` по всему `lib`/`test` без спроса** — он
   переформатирует чужие незакоммиченные файлы. Форматируй только свои
   изменения (или конкретный файл) и предупреждай о diff.
3. **Не меняй код, если просят только документацию/инструкцию.** Сначала
   выясни, что именно нужно.
4. **Сохраняй визуальный стиль пользователя:** цвета `AppColorScheme`, шрифты
   Bruk/Nunito, скругления, анимации (500/1000 мс, elasticOut и т.п.), форму
   карточек и bottom sheet. Не «улучшай» UI без просьбы.
5. **Solar icons** — предпочтительный источник иконок. Импорт по одному файлу,
   цвет по возможности не задавай вручную (наследуется из `IconTheme`).
6. **Нижняя навигация:** без `InkWell`/`InkResponse`; тап через
   `AnimatedTapIcon`; кнопки 96×64, центрированный `Row`.
7. **API:** сервер не менять без необходимости; читать
   `hosting/APP_DEVELOPMENT.md` и `server.py`. Даты ISO, path кодировать,
   `404` обрабатывать, `latest_date`/группу не хардкодить, `ADMIN_API_KEY` в
   клиент не тащить.
8. **Hive:** ошибки кэша/заметок/избранного не должны ронять экран; не
   возвращать `deleteFromDisk`; при изменении моделей обновлять `.g.dart`.
9. **Проверки после изменений:** `flutter analyze`, `flutter test`; для
   платформенных изменений — `flutter build linux --debug` (или нужную цель).
   Если тесты падают из-за намеренного изменения UI, обновляй тесты, а не
   ломай UI.
10. **Секреты и артефакты:** не коммитить `android/key.properties`,
    `*.jks`, локальные APK/`root@...`, `android/build/`; `dist/qr` и
    `build_web.sh` — полезные артефакты, но их судьбу решает пользователь.

## 11. Быстрые рецепты

- **Добавить вкладку/раздел:** `GoRoute` в новую `StatefulShellBranch` в
  `createAppRouter`, затем `_TabInfo` в `AppShell._tabs` (Solar-иконки),
  при необходимости `AppBottomBar` сам разложит кнопки.
- **Вернуть настройки сервера/полный пикер:** в `SchedulePage` раскомментировать
  `actions` (нужны импорты `TuningLinearIcon`/`SettingsLinearIcon`), либо
  добавить `ListTile` в `ProfilePage`, который вызывает
  `showServerSettingsDialog(context)` и затем `_bootstrap()`/`apiConfig`.
- **Изменить высоту/анимацию bottom sheet:** константы
  `_fallbackCollapsedHeight` / `_expandedFraction` и `AnimatedContainer` в
  `ScheduleBottomSheet`; высота шапки измеряется автоматически, не хардкодить
  её в `SchedulePage`.
- **Добавить тип фильтра:** расширить `FilterTypes` (group/teacher/room),
  маппинг в `FiltersRepository.getFilters` (эндпоинт/поле/ключ), вкладки
  `_FilterTypeTabs`, иконку `_iconForType` и бэкенд-эндпоинт при
  необходимости.
- **Заменить иконку:** найти файл в
  `~/.pub-cache/hosted/pub.dev/flutter_solar_icons-2.4.0/lib/linear/` (или
  `bold/`), импортировать и использовать `<Name>LinearIcon`/`<Name>BoldIcon`.
- **Пересобрать Web:** `./build_web.sh [BACKEND_DIR]`, затем перезапустить
  backend.
- **Пересобрать иконки приложения:** `dart run flutter_launcher_icons`.
- **Перегенерировать Hive-адаптеры:**
  `dart run build_runner build --delete-conflicting-outputs`.
- **Проверить сервер:** `curl http://127.0.0.1:8000/health`,
  `curl http://127.0.0.1:8000/getDates`,
  `curl "http://127.0.0.1:8000/getLessonByGroup/<encoded>?date=YYYY-MM-DD"`.

## 12. Полезные ссылки

- `README.md` — запуск, Web/FastAPI, адреса, APK, QR, деплой.
- `/home/ninewer/Downloads/hosting/APP_DEVELOPMENT.md` — контракт серверного
  API и правила клиента.
- `/home/ninewer/Downloads/hosting/server.py` — актуальные маршруты, формат
  ошибок, `/api`-router, SPA-раздача.
- `lib/presentation/util/date/schedule_bottom_sheet.dart` — самый часто
  меняемый пользователем файл UI.
