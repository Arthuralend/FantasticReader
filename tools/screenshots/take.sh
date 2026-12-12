#!/bin/bash
# Снимает скриншоты приложения на всех языках App Store.
# Использование: tools/screenshots/take.sh "path/Fantastic Reader OCR.app" fastlane/screenshots
set -euo pipefail
APP="$1"; OUT="$2"
HERE="$(cd "$(dirname "$0")" && pwd)"
BIN="$APP/Contents/MacOS/$(defaults read "$(cd "$APP" && pwd)/Contents/Info" CFBundleExecutable)"
NAME="$(defaults read "$(cd "$APP" && pwd)/Contents/Info" CFBundleName)"
SAMPLE="$HERE/sample-page.png"
WID="${RUNNER_TEMP:-/tmp}/windowid"
swiftc -O "$HERE/windowid.swift" -o "$WID"
pairs="${LOCALES:-en-US:en ru:ru de-DE:de es-ES:es fr-FR:fr it:it pt-BR:pt-BR nl-NL:nl pl:pl uk:uk tr:tr ar-SA:ar hi:hi ja:ja ko:ko zh-Hans:zh-Hans zh-Hant:zh-Hant id:id}"
for pair in $pairs; do
  dir="${pair%%:*}"; lang="${pair##*:}"
  mkdir -p "$OUT/$dir"
  open -n -F -a "$APP" --args -AppleLanguages "($lang)" -engine apple -autoRecognize YES "$SAMPLE"
  sleep 15
  pid="$(pgrep -nf "$BIN" || echo 0)"
  id="$("$WID" "$NAME" || true)"
  if [ -z "$id" ]; then
    echo "::warning::окно не найдено для $dir (процесс жив: $(kill -0 $pid 2>/dev/null && echo да || echo нет))"
    screencapture -x "${RUNNER_TEMP:-/tmp}/debug-$dir.png" || true
    kill $pid || true; continue
  fi
  raw="${RUNNER_TEMP:-/tmp}/raw-$dir.png"
  screencapture -x -o -l "$id" "$raw"
  python3 "$HERE/compose.py" "$raw" "$OUT/$dir/1_main.png"
  kill $pid || true; sleep 2
  echo "ok $dir"
done
