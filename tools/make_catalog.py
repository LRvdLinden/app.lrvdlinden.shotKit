"""Builds Localizable.xcstrings and InfoPlist.xcstrings; fails if a used key has no translation."""
import json, subprocess, sys
sys.path.insert(0, 'tools')
from translations import T, LANGS

keys = subprocess.run([sys.executable, 'tools/extract_strings.py', 'ShotKit'], capture_output=True, text=True).stdout.splitlines()
missing = [k for k in keys if k not in T]
unused = [k for k in T if k not in keys]
bad = [k for k, v in T.items() if len(v) != len(LANGS)]
if missing or bad:
    print('MISSING:', missing); print('BAD LENGTH:', bad); sys.exit(1)
if unused: print('note, unused keys:', unused)

def unit(v): return {"stringUnit": {"state": "translated", "value": v}}
strings = {}
for k in sorted(T):
    locs = {"en": unit(k)}
    for lang, v in zip(LANGS, T[k]):
        locs[lang] = unit(v)
    strings[k] = {"localizations": locs}
json.dump({"sourceLanguage": "en", "strings": strings, "version": "1.0"},
          open('ShotKit/Resources/Localizable.xcstrings', 'w'), ensure_ascii=False, indent=2)

info = {}
for key, val in [("CFBundleDisplayName", "ShotKit"), ("CFBundleName", "ShotKit")]:
    info[key] = {"localizations": {l: unit(val) for l in ["en"] + LANGS}, "shouldTranslate": False}
json.dump({"sourceLanguage": "en", "strings": info, "version": "1.0"},
          open('ShotKit/Resources/InfoPlist.xcstrings', 'w'), ensure_ascii=False, indent=2)
print('ok', len(strings), 'strings x', len(LANGS) + 1, 'languages')
