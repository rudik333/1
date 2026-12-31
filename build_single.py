# -*- coding: utf-8 -*-
"""Собирает весь сайт в один самодостаточный HTML-файл (index_single.html).
Удобно, чтобы залить на любой бесплатный хостинг (GitHub Pages, Netlify Drop и т.д.) одним файлом."""
import io
import os
import re

BASE = os.path.dirname(os.path.abspath(__file__))


def read(rel):
    with io.open(os.path.join(BASE, rel), "r", encoding="utf-8") as f:
        return f.read()


html = read("index.html")
css = read("style.css")

html = html.replace('<link rel="stylesheet" href="style.css">', "<style>\n" + css + "\n</style>")

scripts = [
    "vendor/schnorr.js",
    "vendor/qrcode.min.js",
    "vendor/trystero.min.js",
    "questions.js",
    "voice.js",
    "net.js",
    "views.js",
    "voice_panel.js",
    "app.js",
]

for s in scripts:
    code = read(s).replace("</script", "<\\/script")
    tag_re = re.compile(r'<script\s+src="' + re.escape(s) + r'"></script>')
    repl = "<script>\n" + code + "\n</script>"
    html, n = tag_re.subn(lambda m, r=repl: r, html)
    assert n == 1, "Script tag not found or multiple: " + s

out = os.path.join(BASE, "index_single.html")
with io.open(out, "w", encoding="utf-8") as f:
    f.write(html)

print("Built index_single.html:", os.path.getsize(out), "bytes")
