#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

if [[ $# -gt 1 ]]; then
  echo "Использование: $0 [BACKEND_DIR]" >&2
  exit 2
fi

BACKEND_DIR="${1:-${BACKEND_DIR:-}}"
if [[ -z "$BACKEND_DIR" ]]; then
  if [[ -d "/opt/stujik-server" ]]; then
    BACKEND_DIR="/opt/stujik-server"
  elif [[ -d "$HOME/Downloads/hosting" ]]; then
    BACKEND_DIR="$HOME/Downloads/hosting"
  elif [[ -d "$SCRIPT_DIR/../stujik-server" ]]; then
    BACKEND_DIR="$SCRIPT_DIR/../stujik-server"
  else
    echo "Не найден каталог backend. Укажите его аргументом или через BACKEND_DIR=..." >&2
    exit 1
  fi
fi

FRONTEND_DIR="${FRONTEND_DIR:-$BACKEND_DIR/frontend}"
BUILD_DIR="$SCRIPT_DIR/build/web"

echo "==> Flutter-проект: $SCRIPT_DIR"
echo "==> Каталог frontend backend: $FRONTEND_DIR"

echo "==> flutter pub get"
flutter pub get

echo "==> flutter build web --release"
flutter build web --release

if [[ ! -f "$BUILD_DIR/index.html" ]]; then
  echo "Ошибка: сборка не создала $BUILD_DIR/index.html" >&2
  exit 1
fi

mkdir -p "$FRONTEND_DIR"

# Копируем только результат сборки, не удаляя исходники Flutter и
# пользовательские файлы в каталоге backend.
cp -a "$BUILD_DIR/." "$FRONTEND_DIR/"

if [[ ! -f "$FRONTEND_DIR/index.html" ]]; then
  echo "Ошибка: $FRONTEND_DIR/index.html отсутствует после копирования" >&2
  exit 1
fi

echo "==> Готово: Flutter Web скопирован в $FRONTEND_DIR"
