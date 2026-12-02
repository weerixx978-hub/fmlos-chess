#!/usr/bin/env bash
# Установка FmlOS Шахматы в систему и меню приложений.
set -euo pipefail

PREFIX="${PREFIX:-/usr/local}"
APP_DIR="${APP_DIR:-$PREFIX/lib/fmlos-chess}"
BIN_DIR="${BIN_DIR:-$PREFIX/bin}"
SHARE_DIR="${SHARE_DIR:-$PREFIX/share}"
APP_ID="org.fmlos.Chess"

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"

if [ "$(id -u)" -ne 0 ]; then
    echo "Запустите установку с правами root: sudo ./install.sh" >&2
    exit 1
fi

echo "Установка FmlOS Шахматы в $PREFIX ..."

install -d "$APP_DIR" "$BIN_DIR" "$SHARE_DIR/applications" \
    "$SHARE_DIR/icons/hicolor/scalable/apps"

install -m 644 "$SCRIPT_DIR/index.html" "$APP_DIR/index.html"
install -m 755 "$SCRIPT_DIR/fmlos_chess.py" "$APP_DIR/fmlos_chess.py"

cat > "$BIN_DIR/fmlos-chess" <<EOF
#!/bin/sh
exec python3 "$APP_DIR/fmlos_chess.py" "\$@"
EOF
chmod 755 "$BIN_DIR/fmlos-chess"

install -m 644 "$SCRIPT_DIR/data/icons/$APP_ID.svg" \
    "$SHARE_DIR/icons/hicolor/scalable/apps/$APP_ID.svg"
install -m 644 "$SCRIPT_DIR/data/$APP_ID.desktop" \
    "$SHARE_DIR/applications/$APP_ID.desktop"

if ! python3 - <<'PY'
try:
    import gi

    gi.require_version("Gtk", "4.0")
    gi.require_version("Adw", "1")
    gi.require_version("WebKit", "6.0")
    from gi.repository import Adw, WebKit  # noqa: F401
except Exception:
    raise SystemExit(1)
PY
then
    echo "Внимание: GTK 4 / libadwaita / WebKitGTK 6.0 не найдены." >&2
    echo "Игра установлена и откроется в браузере по умолчанию." >&2
    echo "Для отдельного окна установите python3-gi, gir1.2-gtk-4.0," >&2
    echo "gir1.2-adw-1 и gir1.2-webkit-6.0 (или аналоги для вашего дистрибутива)." >&2
fi

if command -v update-desktop-database >/dev/null 2>&1; then
    update-desktop-database "$SHARE_DIR/applications" >/dev/null 2>&1 || true
fi
if command -v gtk4-update-icon-cache >/dev/null 2>&1; then
    gtk4-update-icon-cache -q -t -f "$SHARE_DIR/icons/hicolor" >/dev/null 2>&1 || true
elif command -v gtk-update-icon-cache >/dev/null 2>&1; then
    gtk-update-icon-cache -q -t -f "$SHARE_DIR/icons/hicolor" >/dev/null 2>&1 || true
fi

echo "Готово. Запуск: fmlos-chess"
