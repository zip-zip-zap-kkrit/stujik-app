# flutter_schedule

Клиент к серверу расписания колледжа. Стек: Flutter, Bloc/Cubit, Hive.

Сервер: FastAPI, API версии `2.4.0`, локально `http://127.0.0.1:8000`.
Документация сервера — `APP_DEVELOPMENT.md` в каталоге `hosting`.

## Возможности

- нижняя навигация: «Новости», «Расписание», «Профиль» (`go_router`,
  `StatefulShellRoute` — вкладки сохраняют состояние);
- выбор группы, преподавателя или кабинета;
- расписание на выбранный день; недельный datepicker закреплён внизу
  экрана как bottom sheet, список пар прокручивается из-под него;
- точки под датами показывают дни, за которые на сервере есть база;
- личные заметки к парам (хранятся в Hive);
- кэш расписания на 10 минут;
- корректная обработка `404`: «на эту дату расписания нет» с кнопкой
  перехода на последнюю доступную дату.

## Запуск

```bash
flutter pub get
flutter run
```

Сервер должен быть запущен отдельно:

```bash
cd /home/ninewer/Downloads/hosting
START_SCHEDULE_PARSER=0 .venv/bin/uvicorn server:app --reload
```

## Адрес сервера

Адрес хранится в `SharedPreferences` (`api_base_url`) и меняется через
`ApiConfig.setBaseUrl` или диалог «Адрес сервера» (иконка шестерёнки в
правом верхнем углу). Схема `http://` добавляется автоматически, если её
не указали.

Значения по умолчанию (`lib/settings/api_config.dart`):

| Платформа | Адрес |
| --- | --- |
| Android-эмулятор | `http://10.0.2.2:8000` |
| Linux / Windows / macOS / web | `http://127.0.0.1:8000` |

Для Android включён `usesCleartextTraffic`, для iOS — исключение ATS: сервер
работает по HTTP. Для публичного сервера лучше перейти на HTTPS и убрать
исключения. Для web-версии на сервере нужно задать `CORS_ORIGINS`.

## Используемые эндпоинты

| Что | Запрос |
| --- | --- |
| Даты | `GET /getDates` |
| Группы | `GET /getGroups` |
| Все преподаватели | `GET /getAllTeachers` |
| Все кабинеты | `GET /getAllRooms` |
| Расписание группы | `GET /getLessonByGroup/{group}?date=YYYY-MM-DD` |
| Расписание преподавателя | `GET /getLessonByTeacher/{teacher}?date=YYYY-MM-DD` |
| Расписание кабинета | `GET /getLessonByRoom/{room}?date=YYYY-MM-DD` |

Дата всегда передаётся в ISO-формате. Кириллица, пробелы и `/` в значениях
кодируются через `Uri.replace(pathSegments: ...)`.

## Поведение при отсутствии даты

- `latest_date` нигде не захардкожен: стартовая дата выбирается из
  `/getDates` (сегодня, если есть, иначе ближайшая доступная).
- `404` — нормальный ответ, а не сбой сервера.
- Из `detail` ответа `404` извлекается подсказка «Последняя доступная дата».
- Уже показанное расписание не очищается при ошибке обновления; сверху
  появляется баннер с действием.

## Архитектура

```text
lib/
├── core/database/        Hive
├── data/
│   ├── datasources/      ApiClient, remote/local источники
│   ├── exceptions/       типизированные ошибки API
│   ├── models/           Lesson, Filter, ScheduleResult
│   ├── repository/       LessonsRepo, FiltersRepository, NotesRepo
│   └── use_cases/        интерфейсы репозиториев
├── domain/               Cubit'ы и состояния
├── presentation/
│   ├── navigation/       router и нижняя навигация
│   ├── pages/            расписание, новости, профиль
│   └── util/             date picker, список, выбор фильтра
└── settings/             адрес сервера
```

Слой данных не знает о Flutter-виджетах. Ошибки сети и HTTP-статусы
преобразуются в `ApiException`-исключения, Cubit'ы — в состояние экрана.
Hive используется только как необязательный кэш: его сбой не ломает загрузку.

## Нижняя панель

Панель вынесена в `lib/presentation/navigation/app_bottom_bar.dart`:

- `AppBottomBar` — контейнер с фоном, `SafeArea` и `Row` из равных слотов;
- `AppBottomBarButton` — стандартная кнопка, визуально повторяющая
  `NavigationDestination` из Material 3.

Содержимое слотов задаётся в `AppShell.itemBuilder` (файл
`app_router.dart`). Вместо `AppBottomBarButton` можно вернуть любой виджет;
переданный `onTap` уже вызывает переход на нужную вкладку.

## Тесты

```bash
flutter analyze
flutter test
```

Покрыты разбор ответа сервера, кодирование path-параметров, извлечение
`latest_date` из `404`, выбор подсказанной даты, работа кэша и состояния
экрана (`404`, успешная загрузка, заметки).
