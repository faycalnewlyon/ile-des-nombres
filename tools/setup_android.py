"""Réglages Android à appliquer une fois, après `flutter create`.

- nom de l'app affiché sous l'icône ;
- autorisation de trouver le moteur de synthèse vocale (obligatoire depuis Android 11).

Usage : python3 tools/setup_android.py
"""
import re
from pathlib import Path

manifest = Path("android/app/src/main/AndroidManifest.xml")
text = manifest.read_text(encoding="utf-8")

text = re.sub(r'android:label="[^"]*"', 'android:label="Île des Nombres"', text, count=1)

if "TTS_SERVICE" not in text:
    queries = (
        "<queries>\n"
        "        <intent>\n"
        '            <action android:name="android.intent.action.TTS_SERVICE" />\n'
        "        </intent>\n"
        "    </queries>\n    "
    )
    text = text.replace("<application", queries + "<application", 1)

manifest.write_text(text, encoding="utf-8")
print("AndroidManifest.xml mis à jour.")
