#!/usr/bin/env python3
"""Embed biosphere.wasm into one HTML file.

usage: embed.py biosphere.wasm web/template.html index.html version.txt
The stamp is the one already written to version.txt.
"""
import base64
import subprocess
import sys
from pathlib import Path

wasm_path, template_path, html_path, version_path = sys.argv[1:5]
root = Path(__file__).resolve().parents[2]
stamp = Path(version_path).read_text(encoding="utf-8").strip()
parts = stamp.split(" ")
version = parts[0][1:] if parts[0].startswith("v") else parts[0]
sha = parts[-1]
commit = subprocess.check_output(["git", "rev-parse", "HEAD"], cwd=root, text=True).strip()
html = Path(template_path).read_text(encoding="utf-8")
wasm = Path(wasm_path).read_bytes()
html = html.replace("__WASM_BASE64__", base64.b64encode(wasm).decode("ascii"))
html = html.replace("__STAMP__", stamp)
html = html.replace("__VERSION__", version)
html = html.replace("__SHA__", sha)
html = html.replace("__COMMIT__", commit)
if "__" in html and any(token in html for token in ("__WASM_BASE64__", "__STAMP__", "__VERSION__", "__SHA__", "__COMMIT__")):
    raise SystemExit("template placeholders left unreplaced")
Path(html_path).write_text(html, encoding="utf-8")
print(f"Built {html_path} ({len(wasm)} bytes of WebAssembly), {stamp}")
