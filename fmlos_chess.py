#!/usr/bin/env python3
"""FmlOS Шахматы — окно приложения на GTK 4 + WebKitGTK 6.0."""

import subprocess
import sys
from pathlib import Path

APP_ID = "org.fmlos.Chess"
APP_TITLE = "FmlOS Шахматы"
HTML_PATH = Path(__file__).resolve().parent / "index.html"
APP_URI = HTML_PATH.as_uri() + "?app=1"


def open_in_browser() -> int:
    try:
        import gi

        from gi.repository import Gio

        Gio.AppInfo.launch_default_for_uri(APP_URI, None)
        return 0
    except Exception:
        pass

    try:
        subprocess.Popen(["xdg-open", APP_URI])
        return 0
    except Exception as error:
        print(f"Не удалось открыть FmlOS Шахматы: {error}", file=sys.stderr)
        return 1


def main() -> int:
    try:
        import gi

        gi.require_version("Gtk", "4.0")
        gi.require_version("Adw", "1")
        gi.require_version("WebKit", "6.0")
        from gi.repository import Adw, WebKit
    except Exception:
        return open_in_browser()

    class ChessApplication(Adw.Application):
        def __init__(self) -> None:
            super().__init__(application_id=APP_ID)
            self._window = None

        def do_activate(self) -> None:
            if self._window is None:
                self._window = Adw.ApplicationWindow(application=self)
                self._window.set_title(APP_TITLE)
                self._window.set_default_size(1200, 820)
                self._window.set_size_request(900, 600)

                webview = WebKit.WebView()
                webview.set_hexpand(True)
                webview.set_vexpand(True)
                webview.load_uri(APP_URI)

                toolbar = Adw.ToolbarView()
                toolbar.add_top_bar(Adw.HeaderBar())
                toolbar.set_content(webview)
                self._window.set_content(toolbar)

            self._window.present()

    return ChessApplication().run(sys.argv)


if __name__ == "__main__":
    raise SystemExit(main())
