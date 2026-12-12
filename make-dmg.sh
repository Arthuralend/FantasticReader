#!/bin/bash
# Собирает FantasticReaderOCR.dmg (запускать на Mac)
set -e
cd "$(dirname "$0")"
./build-app.sh
APP="Fantastic Reader OCR.app"
rm -rf dmg-root FantasticReaderOCR.dmg
mkdir dmg-root
cp -R "$APP" dmg-root/
ln -s /Applications dmg-root/Applications
hdiutil create -volname "Fantastic Reader OCR" -srcfolder dmg-root -ov -format UDZO FantasticReaderOCR.dmg
rm -rf dmg-root
echo "Готово: $(pwd)/FantasticReaderOCR.dmg"
