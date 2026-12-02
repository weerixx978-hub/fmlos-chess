#!/usr/bin/env bash
# Удаление FmlOS Шахматы из системы и меню приложений.
set -euo pipefail

PREFIX="${PREFIX:-/usr/local}"
APP_DIR="${APP_DIR:-$PREFIX/lib/fmlos-chess}"
BIN_DIR="${BIN_DIR:-$PREFIX/bin}"
SHARE_DIR="${SHARE_DIR:-$PREFIX/share}"
APP_ID="org.fmlos.Chess"

if [ "$(id -u)" -ne 0 ]; then
    echo "Запустите удаление с правами root: sudo ./uninstall.sh" >&2
    exit 1
fi

rm -rf "$APP_DIR"
rm -f "$BIN_DIR/fmlos-chess"
rm -f "$SHARE_DIR/applications/$APP_ID.desktop"
rm -f "$SHARE_DIR/icons/hicolor/scalable/apps/$APP_ID.svg"

if command -v update-desktop-database >/dev/null 2>&1; then
    update-desktop-database "$SHARE_DIR/applications" >/dev/null 2>&1 || true
fi
if command -v gtk4-update-icon-cache >/dev/null 2>&1; then
    gtk4-update-icon-cache -q -t -f "$SHARE_DIR/icons/hicolor" >/dev/null 2>&1 || true
elif command -v gtk-update-icon-cache >/dev/null 2>&1; then
    gtk-update-icon-cache -q -t -f "$SHARE_DIR/icons/hicolor" >/dev/null 2>&1 || true
fi

echo "FmlOS Шахматы удалены."
