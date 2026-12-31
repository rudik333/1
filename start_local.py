# -*- coding: utf-8 -*-
"""Локальный сервер для игры по домашнему Wi-Fi без GitHub.
Запускает раздачу сайта и открывает экран телевизора по домашнему LAN-IP,
чтобы QR-код сразу вёл телефоны (в той же Wi-Fi сети) на нужный адрес."""
import functools
import http.server
import os
import socket
import subprocess
import sys
import threading
import webbrowser

BASE = os.path.dirname(os.path.abspath(__file__))


def get_lan_ip():
    """Выбираем домашний IP (192.168.x.x / 10.x.x.x), избегая VPN-адаптеров вроде Radmin (26.x.x.x)."""
    candidates = []
    try:
        # UDP connect к публичному адресу показывает адрес основного интерфейса
        s = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
        s.settimeout(1)
        try:
            s.connect(("192.168.1.1", 80))
            candidates.append(s.getsockname()[0])
        except Exception:
            pass
        try:
            s.connect(("8.8.8.8", 80))
            candidates.append(s.getsockname()[0])
        except Exception:
            pass
        s.close()
    except Exception:
        pass
    try:
        for info in socket.getaddrinfo(socket.gethostname(), None, socket.AF_INET):
            ip = info[4][0]
            if ip and not ip.startswith("127."):
                candidates.append(ip)
    except Exception:
        pass

    uniq = list(dict.fromkeys(candidates))
    # Приоритет: 192.168.* -> 10.* -> 172.16-31.* -> всё остальное кроме 26.* (Radmin)
    for pref in ("192.168.", "10.", "172."):
        for ip in uniq:
            if ip.startswith(pref):
                if pref == "172.":
                    try:
                        second = int(ip.split(".")[1])
                        if not (16 <= second <= 31):
                            continue
                    except Exception:
                        continue
                return ip
    for ip in uniq:
        if not ip.startswith("26."):
            return ip
    return uniq[0] if uniq else "127.0.0.1"


def ensure_firewall_rule():
    """Открываем TCP порты 8080-8082 для python.exe (если запущено с правами администратора)."""
    if sys.platform != "win32":
        return
    py_exe = sys.executable
    for port in (8080, 8081, 8082):
        rule_name = "NYQuiz TCP %d" % port
        try:
            # Удалим старое правило с тем же именем (на случай переноса пути) и добавим заново
            subprocess.run(["netsh", "advfirewall", "firewall", "delete", "rule", "name=" + rule_name],
                           capture_output=True, timeout=10)
            subprocess.run([
                "netsh", "advfirewall", "firewall", "add", "rule",
                "name=" + rule_name, "dir=in", "action=allow",
                "protocol=TCP", "localport=%d" % port, "profile=any", "enable=yes"
            ], capture_output=True, timeout=10)
        except Exception:
            pass


class Handler(http.server.SimpleHTTPRequestHandler):
    extensions_map = dict(http.server.SimpleHTTPRequestHandler.extensions_map, **{
        ".js": "application/javascript; charset=utf-8",
        ".mjs": "application/javascript; charset=utf-8",
        ".css": "text/css; charset=utf-8",
        ".html": "text/html; charset=utf-8",
        ".json": "application/json; charset=utf-8",
        ".mp3": "audio/mpeg",
    })

    def end_headers(self):
        self.send_header("Cache-Control", "no-store")
        super().end_headers()

    def log_message(self, fmt, *args):
        pass


def env_key_set():
    """Проверяет, вписан ли API-ключ ElevenLabs в .env рядом со скриптом."""
    path = os.path.join(BASE, ".env")
    if not os.path.isfile(path):
        return False
    try:
        with open(path, "r", encoding="utf-8") as f:
            for line in f:
                line = line.strip()
                if line.startswith("ELEVENLABS_API_KEY="):
                    return len(line.split("=", 1)[1].strip().strip('"').strip("'")) >= 10
    except Exception:
        pass
    return False


def main():
    ip = get_lan_ip()
    ensure_firewall_rule()
    handler = functools.partial(Handler, directory=BASE)
    httpd = None
    port_used = None
    for port in (8080, 8081, 8082, 8765):
        try:
            httpd = http.server.ThreadingHTTPServer(("0.0.0.0", port), handler)
            port_used = port
            break
        except OSError:
            continue
    if httpd is None:
        print("Не удалось занять порт 8080. Закрой старые окна сервера и попробуй снова.")
        input("Enter...")
        return

    url = "http://%s:%d/?host=1" % (ip, port_used)
    print("=" * 64)
    print("  НОВОГОДНЯЯ ВИКТОРИНА — локальный сервер запущен!")
    print("  Экран телевизора откроется автоматически:")
    print("   ", url)
    print("  Если телек с собственным браузером — введи в нём этот же адрес.")
    print("  Телефоны должны быть подключены к ТОМУ ЖЕ Wi-Fi!")
    print("  Очень важно: не закрывай это окно, пока играете.")
    print("  Для остановки просто закрой это окно.")
    if env_key_set():
        print("  [Голос] Ключ ElevenLabs найден в .env — телек будет озвучивать")
        print("          вопросы и объявлять, кто ответил правильно, голосом!")
    else:
        print("  [Голос] Озвучка голосом: впиши ключ в файл .env (ELEVENLABS_API_KEY=...)")
        print("          и обнови страницу на телеке — либо играй со встроенными звуками.")
    print("=" * 64)

    if "--no-browser" not in sys.argv:
        threading.Timer(1.2, lambda: webbrowser.open(url)).start()
    try:
        httpd.serve_forever()
    except KeyboardInterrupt:
        pass


if __name__ == "__main__":
    main()
