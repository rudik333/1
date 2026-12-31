# -*- coding: utf-8 -*-
"""
Генерация MP3-озвучки для Новогодней Викторины через ElevenLabs.

Варианты запуска (нужен только Python 3, дополнительные библиотеки НЕ нужны):
  1) Интерактивно (дважды кликни по файлу или запусти):
       python make_voice.py
     Спросит API-ключ и покажет список твоих голосов из ElevenLabs.

  2) Через переменные окружения:
       set ELEVENLABS_API_KEY=sk_...
       set ELEVENLABS_VOICE_ID=...
       python make_voice.py

Опции:
  --force          перезаписать уже существующие MP3
  --only-cues      озвучить только 8 реплик ведущего (быстро, ~700 символов)
  --write-list     только обновить elevenlabs_phrases.txt и выйти

Готовые файлы сохраняются в папку audio/ рядом со скриптом — её можно целиком
залить на GitHub Pages вместе с сайтом, и сайт сам будет их проигрывать!
"""
import json
import os
import re
import sys
import time
import urllib.request
import urllib.error

BASE_DIR = os.path.dirname(os.path.abspath(__file__))
AUDIO_DIR = os.path.join(BASE_DIR, "audio")


def load_dotenv():
    """Читает .env рядом со скриптом (KEY=VALUE). Реальные переменные окружения имеют приоритет."""
    path = os.path.join(BASE_DIR, ".env")
    if not os.path.isfile(path):
        return
    try:
        with open(path, "r", encoding="utf-8") as f:
            for line in f:
                line = line.strip()
                if not line or line.startswith("#") or "=" not in line:
                    continue
                k, v = line.split("=", 1)
                k, v = k.strip(), v.strip().strip('"').strip("'")
                if k and k not in os.environ:
                    os.environ[k] = v
    except Exception as e:
        print("Не удалось прочитать .env:", e)


load_dotenv()
MODEL_ID = os.environ.get("ELEVENLABS_MODEL", "eleven_multilingual_v2")

CUES = [
    ("welcome.mp3", "С Новым годом! Добро пожаловать на нашу новогоднюю викторину! Наведите камеру телефона на код и выбирайте имя!"),
    ("start.mp3", "Все на месте? Тогда начинаем! Будьте внимательны — кто первый нажмёт кнопку, тот и отвечает!"),
    ("go.mp3", "Внимание! Жми!"),
    ("correct.mp3", "Правильно! Засчитано!"),
    ("wrong.mp3", "Ошибка! Кто следующий?"),
    ("timeout.mp3", "Время вышло!"),
    ("streak.mp3", "Три верных подряд! Огонь!"),
    ("lastcall.mp3", "Внимание! Финальный раунд!"),
]


def load_questions():
    path = os.path.join(BASE_DIR, "questions.js")
    with open(path, "r", encoding="utf-8") as f:
        src = f.read()
    m = re.search(r"window\.QUIZ_RAW_ALL\s*=\s*(\[.*?\]);", src, re.S)
    if not m:
        raise RuntimeError("Не найден массив QUIZ_RAW_ALL в questions.js")
    # Убираем JS-комментарии (// ...) — json.loads их не понимает
    body = "\n".join(line for line in m.group(1).splitlines() if not line.strip().startswith("//"))
    raw = json.loads(body)
    return [{"id": r[0], "q": r[3], "options": r[4], "a": r[5] - 1} for r in raw]


def build_phrases(only_cues=False, with_options=False):
    phrases = list(CUES)
    if not only_cues:
        for q in load_questions():
            text = q["q"]
            if with_options:
                letters = ["А", "Б", "В", "Г"]
                text += " Варианты ответов: " + ". ".join(letters[i] + ". " + o for i, o in enumerate(q["options"])) + "."
            phrases.append(("q_%s.mp3" % q["id"], text))
    return phrases


def write_phrases_txt(phrases):
    out = os.path.join(BASE_DIR, "elevenlabs_phrases.txt")
    lines = [
        "# Список фраз для озвучки ElevenLabs (формат: ИМЯ_ФАЙЛА | ТЕКСТ).",
        "# Сохраняй MP3 ровно с этими именами в папку audio/ - сайт сам их подхватит.",
        "# Автоматическая генерация всех файлов: python make_voice.py",
        "",
    ]
    for fn, txt in phrases:
        lines.append("%s | %s" % (fn, txt))
    with open(out, "w", encoding="utf-8") as f:
        f.write("\n".join(lines) + "\n")
    return out


def api_request(url, api_key, payload=None, method=None):
    headers = {"xi-api-key": api_key}
    data = None
    if payload is not None:
        headers["Content-Type"] = "application/json"
        data = json.dumps(payload).encode("utf-8")
    req = urllib.request.Request(url, data=data, headers=headers, method=method or ("POST" if payload is not None else "GET"))
    for attempt in range(5):
        try:
            with urllib.request.urlopen(req, timeout=120) as resp:
                return resp.read()
        except urllib.error.HTTPError as e:
            body = e.read().decode("utf-8", "replace")
            if e.code == 429 and attempt < 4:
                wait = 8 * (attempt + 1)
                print("  Лимит запросов (429), ждём %d сек..." % wait)
                time.sleep(wait)
                continue
            raise RuntimeError("ElevenLabs HTTP %d: %s" % (e.code, body[:400]))
        except Exception as e:
            if attempt < 4:
                time.sleep(4)
                continue
            raise


def pick_voice(api_key):
    env_voice = os.environ.get("ELEVENLABS_VOICE_ID", "").strip()
    if env_voice:
        return env_voice
    print("Загружаю список голосов из твоего аккаунта ElevenLabs...")
    raw = api_request("https://api.elevenlabs.io/v1/voices", api_key)
    voices = json.loads(raw.decode("utf-8")).get("voices", [])
    if not voices:
        raise RuntimeError("Список голосов пуст")
    print("\nДоступные голоса (для русского языка подойдут любые с моделью eleven_multilingual_v2):")
    for i, v in enumerate(voices):
        labels = v.get("labels") or {}
        accent = labels.get("accent", "")
        desc = labels.get("description", "")
        extra = (" — " + ", ".join(x for x in (accent, desc) if x)) if (accent or desc) else ""
        print("  %2d. %s (%s)%s" % (i + 1, v.get("name"), v.get("category", ""), extra))
    while True:
        s = input("\nВведи номер голоса [по умолчанию 1]: ").strip()
        if not s:
            idx = 0
            break
        if s.isdigit() and 1 <= int(s) <= len(voices):
            idx = int(s) - 1
            break
        print("Пожалуйста, введи число от 1 до", len(voices))
    v = voices[idx]
    print("Выбран голос: %s (%s)" % (v.get("name"), v["voice_id"]))
    return v["voice_id"]


def main():
    args = set(sys.argv[1:])
    only_cues = "--only-cues" in args
    with_options = "--with-options" in args
    force = "--force" in args

    phrases = build_phrases(only_cues=only_cues, with_options=with_options)
    txt_path = write_phrases_txt(build_phrases(only_cues=False, with_options=with_options))
    total_chars = sum(len(t) for _, t in phrases)
    print("Фраз к озвучке: %d (примерно %d символов)" % (len(phrases), total_chars))
    print("Список фраз сохранён:", txt_path)
    if "--write-list" in args:
        return

    if not os.path.isdir(AUDIO_DIR):
        os.makedirs(AUDIO_DIR)

    api_key = os.environ.get("ELEVENLABS_API_KEY", "").strip()
    if api_key:
        print("API-ключ взят из .env / переменных окружения.")
    else:
        api_key = input("Вставь API-ключ ElevenLabs (sk_...): ").strip()
    if not api_key:
        print("Без API-ключа генерация невозможна.")
        return

    voice_id = pick_voice(api_key)
    print("\nНачинаем генерацию в папку:", AUDIO_DIR)
    ok, skipped, failed = 0, 0, 0
    for i, (fn, text) in enumerate(phrases, 1):
        out_path = os.path.join(AUDIO_DIR, fn)
        if not force and os.path.isfile(out_path) and os.path.getsize(out_path) > 1000:
            skipped += 1
            print("[%d/%d] %s — уже есть, пропускаем" % (i, len(phrases), fn))
            continue
        try:
            data = api_request(
                "https://api.elevenlabs.io/v1/text-to-speech/%s?output_format=mp3_44100_128" % voice_id,
                api_key,
                payload={
                    "text": text,
                    "model_id": MODEL_ID,
                    "voice_settings": {
                        "stability": 0.5,
                        "similarity_boost": 0.78,
                        "style": 0.25,
                        "use_speaker_boost": True,
                        "speed": 1.05,
                    },
                },
            )
            with open(out_path, "wb") as f:
                f.write(data)
            ok += 1
            print("[%d/%d] %s — готово (%d КБ)" % (i, len(phrases), fn, len(data) // 1024))
            time.sleep(0.4)
        except Exception as e:
            failed += 1
            print("[%d/%d] %s — ОШИБКА: %s" % (i, len(phrases), fn, e))
            if "401" in str(e) or "invalid_api_key" in str(e):
                print("Ключ неверный — останавливаюсь.")
                break

    print("\nИтого: создано %d, уже было %d, ошибок %d." % (ok, skipped, failed))
    print("Теперь залей папку audio/ вместе с сайтом на GitHub Pages — озвучка заработает у всех!")
    if sys.stdin.isatty():
        input("Нажми Enter, чтобы закрыть...")


if __name__ == "__main__":
    main()
