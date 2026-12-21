# stujik

Stujik (Стужик) — клиент к серверу расписания колледжа. Стек: Flutter, Bloc/Cubit, Hive.

Сервер: FastAPI, API версии `2.4.0`, локально `http://127.0.0.1:8000`.
Документация сервера — `APP_DEVELOPMENT.md` в каталоге `hosting`.

## Возможности

- нижняя навигация: «Новости», «Расписание», «Профиль» (`go_router`,
  `StatefulShellRoute` — вкладки сохраняют состояние);
- выбор группы, преподавателя или кабинета;
- расписание на выбранный день; недельный datepicker закреплён внизу
  экрана как bottom sheet, список пар прокручивается из-под него;
- нижнюю панель можно потянуть вверх: открываются избранные фильтры и
  вкладки групп, преподавателей и кабинетов;
- избранные группы, преподаватели и кабинеты хранятся в Hive;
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

### Flutter Web и FastAPI

Production-сборка Web собирается скриптом:

```bash
./build_web.sh
```

Скрипт выполняет `flutter pub get`, `flutter build web --release` и копирует
результат в `frontend/` backend-проекта. Backend можно указать аргументом
(`./build_web.sh /opt/stujik-server`) или переменной `BACKEND_DIR`; по
умолчанию ищутся `/opt/stujik-server` и `~/Downloads/hosting`.

Запуск backend (из каталога backend-проекта):

```bash
START_SCHEDULE_PARSER=0 .venv/bin/uvicorn server:app --host 0.0.0.0 --port 8000
```

Адреса при размещении Web и API на одном домене:

| Путь | Что отдаёт |
| --- | --- |
| `/` | Flutter Web |
| `/api/*` | REST API (относительный `/api` в Web-клиенте) |
| `/docs` | Swagger UI |
| `/openapi.json` | OpenAPI Schema |

SPA-маршруты (`/schedule`, `/profile`, `/news`) возвращают `index.html`.
Старые API-маршруты в корне (`/getGroups`, `/health`, ...) сохранены для
мобильных клиентов. Если frontend ещё не собран, backend продолжает
работать, а `/` возвращает страницу-заглушку с кодом `503`.

Обновление frontend после изменений: пересоберите `./build_web.sh` и
перезапустите backend. Production-развёртывание выполняется через Uvicorn
без `--reload` (systemd `stujik-server.service`, порт `127.0.0.1:8001`) и
Nginx с HTTPS reverse proxy на этот порт; отдельные правила для SPA не
нужны, их обслуживает FastAPI.

## Адрес сервера

Адрес хранится в `SharedPreferences` (`api_base_url`) и меняется через
`ApiConfig.setBaseUrl` или диалог «Адрес сервера» (иконка шестерёнки в
правом верхнем углу). Схема `http://` добавляется автоматически, если её
не указали. Для Web можно указать относительный путь, например `/api`.

Значения по умолчанию (`lib/settings/api_config.dart`):

| Платформа | Адрес |
| --- | --- |
| Web (тот же домен, что backend) | `/api` |
| Android-эмулятор | `http://10.0.2.2:8000` |
| Linux / Windows / macOS / iOS | `http://127.0.0.1:8000` |

Для Android включён `usesCleartextTraffic`, для iOS — исключение ATS: сервер
работает по HTTP. Для публичного сервера лучше перейти на HTTPS и убрать
исключения. Web-версия на том же домене использует относительный `/api` и
не требует CORS; `CORS_ORIGINS` нужен только для отдельного web-домена или
локального запуска `flutter run -d chrome` с абсолютным адресом backend.

## Используемые эндпоинты

Мобильные и desktop-клиенты обращаются к корневым путям, Web — к тем же
путям с префиксом `/api` (например, `/api/getGroups`).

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

### Панель даты и избранного

`lib/presentation/util/date/schedule_bottom_sheet.dart`:

- в свёрнутом виде — только недельный datepicker;
- свайп вверх или тап по ручке раскрывает избранные фильтры;
- во вкладках можно переключаться между группами, преподавателями и
  кабинетами;
- избранное и фильтры выбираются сразу, панель после выбора сворачивается;
- фактическая высота панели передаётся на экран, поэтому список пар
  всегда можно доскроллить из-под неё.

## Публикация APK и QR-коды

Production-сборка Android:

```bash
flutter build apk --release
```

Готовый файл: `build/app/outputs/flutter-apk/app-release.apk` (не хранится в
Git). Для публикации он заменяет файл `apks/stujik.apk` на backend и сразу
доступен по постоянной ссылке:

```text
https://stujik.ninewer.online/download/stujik.apk
```

Заменить опубликованный APK при следующем релизе:

```bash
flutter build apk --release
rsync -a build/app/outputs/flutter-apk/app-release.apk \
  root@2.26.0.230:/opt/stujik-server/apks/stujik.apk
```

Перезапуск backend не требуется: ссылка не меняется, а ответ отдаётся с
`Content-Type: application/vnd.android.package-archive` и
`Content-Disposition: attachment`.

QR-коды для печати (PNG, высокий уровень коррекции `H`, 40 px на модуль):

- `dist/qr/android.png` — `https://stujik.ninewer.online/download/stujik.apk`;
- `dist/qr/web.png` — `https://stujik.ninewer.online/`.

Пересоздать QR-коды:

```bash
mkdir -p dist/qr
qrencode -t PNG -l H -s 40 -m 4 \
  -o dist/qr/android.png "https://stujik.ninewer.online/download/stujik.apk"
qrencode -t PNG -l H -s 40 -m 4 \
  -o dist/qr/web.png "https://stujik.ninewer.online/"
```

Проверка содержимого: `zbarimg --quiet --raw dist/qr/android.png` и
`zbarimg --quiet --raw dist/qr/web.png`. Страница загрузки приложения не
создаётся: публикуются только APK по постоянному URL и два QR-кода.

## Тесты

```bash
flutter analyze
flutter test
```

Покрыты разбор ответа сервера, кодирование path-параметров, извлечение
`latest_date` из `404`, выбор подсказанной даты, работа кэша и состояния
экрана (`404`, успешная загрузка, заметки).
