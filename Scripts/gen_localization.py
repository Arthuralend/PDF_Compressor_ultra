#!/usr/bin/env python3
"""Builds Resources/Localization/<lang>.lproj/Localizable.strings.

Localization/keys.txt      — English source strings (the keys), one per line
Localization/<lang>.txt    — translations, one per line, same order as keys.txt

Checks: every L("…") used in Sources exists in keys.txt, every language has
exactly one line per key and the same format specifiers (%ld, %@, %%) as the key.
Run with --check to only validate (CI).
"""
import glob, os, re, sys
# Note: strings without arguments are not passed through String(format:), so a
# literal percent sign there is a single %; with arguments it must be %%.

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
LANGS = ["ru", "hy", "uk", "de", "fr", "es", "it", "pt-BR", "nl", "pl", "tr", "zh-Hans", "ja", "ko", "ar"]
SPEC = re.compile(r"%(?:ld|@|%)")

def read_lines(path):
    with open(path, encoding="utf-8") as f:
        return [l.rstrip("\n") for l in f if l.strip() != ""]

keys = read_lines(os.path.join(ROOT, "Localization/keys.txt"))
errors = []

used = set()
for f in glob.glob(os.path.join(ROOT, "Sources/**/*.swift"), recursive=True):
    for m in re.finditer(r'\bL\("((?:[^"\\]|\\.)*)"', open(f, encoding="utf-8").read()):
        used.add(m.group(1))
for k in sorted(used - set(keys)):
    errors.append(f"key used in code but missing in keys.txt: {k}")

def esc(s):
    return s.replace("\\", "\\\\").replace('"', '\\"')

tables = {"en": keys}
for lang in LANGS:
    path = os.path.join(ROOT, f"Localization/{lang}.txt")
    if not os.path.exists(path):
        errors.append(f"{lang}: file missing")
        continue
    tr = read_lines(path)
    if len(tr) != len(keys):
        errors.append(f"{lang}: {len(tr)} lines, expected {len(keys)}")
        continue
    for i, (k, t) in enumerate(zip(keys, tr), 1):
        if sorted(SPEC.findall(k)) != sorted(SPEC.findall(t)):
            errors.append(f"{lang} line {i}: format specifiers differ\n  key: {k}\n  tr:  {t}")
    tables[lang] = tr

if errors:
    print("\n".join(errors))
    sys.exit(1)
if "--check" in sys.argv:
    print(f"OK: {len(keys)} keys, {len(tables)} languages")
    sys.exit(0)

for lang, tr in tables.items():
    d = os.path.join(ROOT, f"Resources/Localization/{lang}.lproj")
    os.makedirs(d, exist_ok=True)
    with open(os.path.join(d, "Localizable.strings"), "w", encoding="utf-8") as f:
        for k, t in zip(keys, tr):
            f.write(f'"{esc(k)}" = "{esc(t)}";\n')
print(f"generated {len(tables)} languages × {len(keys)} strings")
