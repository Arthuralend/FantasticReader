#!/bin/bash
# Собирает «Fantastic Reader OCR.app» (версия для сайта/GitHub, с Tesseract).
# Нужны Xcode и XcodeGen: brew install xcodegen
set -e
cd "$(dirname "$0")"
command -v xcodegen >/dev/null || { echo "Установите XcodeGen: brew install xcodegen"; exit 1; }
xcodegen generate --quiet
xcodebuild -project FantasticReaderOCR.xcodeproj -scheme FantasticReaderOCR -configuration Release \
  -derivedDataPath build CODE_SIGN_IDENTITY=- CODE_SIGN_STYLE=Manual DEVELOPMENT_TEAM= \
  -quiet build
APP="Fantastic Reader OCR.app"
rm -rf "$APP"
cp -R "build/Build/Products/Release/$APP" .
echo "Готово: $(pwd)/$APP"
echo "Установить: cp -R \"$APP\" /Applications/"
