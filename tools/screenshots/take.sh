#!/bin/bash
# Снимает скриншоты приложения (2560x1600) на всех языках App Store.
# Использование: tools/screenshots/take.sh "path/Fantastic Reader OCR.app" fastlane/screenshots
set -euo pipefail
APP="$(cd "$1" && pwd)"; mkdir -p "$2"; OUT="$(cd "$2" && pwd)"
HERE="$(cd "$(dirname "$0")" && pwd)"
SAMPLE="$HERE/sample-page.png"
pairs="${LOCALES:-en-US:en ru:ru de-DE:de es-ES:es fr-FR:fr it:it pt-BR:pt-BR nl-NL:nl pl:pl uk:uk tr:tr ar-SA:ar hi:hi ja:ja ko:ko zh-Hans:zh-Hans zh-Hant:zh-Hant id:id}"
fail=0
for pair in $pairs; do
  dir="${pair%%:*}"; lang="${pair##*:}"
  mkdir -p "$OUT/$dir"; rm -f "$OUT/$dir/1_main.png"
  open -n -W --stdout "$OUT/../log-$dir.txt" --stderr "$OUT/../log-$dir.txt" -a "$APP" --args -AppleLanguages "($lang)" -engine apple -autoRecognize YES \
    -screenshotPath "$OUT/$dir/1_main.png" -openFile "$SAMPLE" &
  waiter=$!
  for _ in $(seq 40); do [ -f "$OUT/$dir/1_main.png" ] && break; sleep 1; done
  sleep 2; kill $waiter 2>/dev/null || true
  if [ -f "$OUT/$dir/1_main.png" ]; then python3 "$HERE/compose.py" "$OUT/$dir/1_main.png"; echo "ok $dir $(sips -g pixelWidth -g pixelHeight "$OUT/$dir/1_main.png" | tail -2 | tr -s ' \n' ' ')"
  else echo "::warning::нет скриншота для $dir"; tail -20 "$OUT/../log-$dir.txt" 2>/dev/null || true; fail=1; fi
  pkill -f "$APP/Contents/MacOS" || true; sleep 1
done
exit $fail
