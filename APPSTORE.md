# Публикация Fantastic Reader OCR в Mac App Store

Всё, что можно подготовить в коде, уже готово:
- **Проект Xcode** (`project.yml` → `xcodegen generate`) с конфигурацией **AppStore**: песочница
  (`Resources/AppStore.entitlements`), без Tesseract, `ITSAppUsesNonExemptEncryption = NO`.
- **Интерфейс на 18 языках**: английский (основной), русский, немецкий, испанский, французский,
  итальянский, португальский (Бразилия), нидерландский, польский, украинский, турецкий, арабский,
  хинди, японский, корейский, китайский упрощённый и традиционный, индонезийский.
  Язык выбирается автоматически по системе. Переводы правятся в `tools/translations.py`.
- **Тексты страницы App Store** на тех же 18 языках: `fastlane/metadata/<язык>/`.
  Это название, подзаголовок, описание, ключевые слова и промо-текст. Правятся в `tools/appstore_metadata.py`.
- **Политика конфиденциальности**: `PRIVACY.md`.
- **Заметки для проверяющих Apple**: `fastlane/metadata/review_information/notes.txt`.
- **Сборка и загрузка через GitHub Actions**: `.github/workflows/appstore.yml`.

## Почему в версии App Store нет Tesseract
Приложения из App Store работают в песочнице и не могут запускать внешние программы,
например `tesseract` из Homebrew. Кроме того, Apple не пропускает приложения, которые требуют
установить что-то ещё. В App Store-версии остаются **Apple Vision** и **Google Cloud Vision**.
Tesseract остаётся в версии с сайта (DMG).

## Что нужно сделать вам

1. **Apple Developer Program** ($99 в год): https://developer.apple.com/programs/
2. **Bundle ID.** developer.apple.com → Certificates, Identifiers & Profiles → Identifiers → «+» → App IDs.
   В проекте указан `com.arthuralend.fantasticreaderocr`. Если выберете другой, замените его в `project.yml`.
3. **Карточка приложения.** App Store Connect → Apps → «+» → New App:
   платформа **macOS**, название **Fantastic Reader OCR**, основной язык **English (U.S.)**,
   ваш Bundle ID, SKU — любой, например `fantasticreaderocr`.
   Если название занято, придумайте другое, и я поменяю его в проекте.
4. **Ключ App Store Connect API.** Users and Access → Integrations → App Store Connect API →
   «+», роль **Admin**. Скачайте `AuthKey_XXXX.p8` (скачать можно только один раз) и запишите **Key ID** и **Issuer ID**.
5. **Секреты GitHub.** Репозиторий → Settings → Secrets and variables → Actions → New repository secret:
   | Секрет | Значение |
   |---|---|
   | `APPLE_TEAM_ID` | Team ID (developer.apple.com → Membership details) |
   | `ASC_KEY_ID` | Key ID |
   | `ASC_ISSUER_ID` | Issuer ID |
   | `ASC_KEY_P8` | всё содержимое файла `.p8` |
6. **Загрузка сборки.** GitHub → Actions → **App Store** → Run workflow.
   Через 15–30 минут сборка появится в App Store Connect на вкладке TestFlight.
   Xcode сам создаст сертификат и профиль по ключу API.
7. **Страница в App Store.** Для каждого языка добавьте его в App Store Connect и вставьте тексты из
   `fastlane/metadata/<язык>/`. Или загрузите всё сразу через fastlane: `fastlane deliver --skip_binary_upload`.
   **Скриншоты** нужны хотя бы для основного языка: 2880×1800, 2560×1600, 1440×900 или 1280×800.
8. **App Privacy.** Разработчик ничего не собирает, поэтому, скорее всего, ответ «Data Not Collected».
   Изображения уходят в Google только по ключу самого пользователя.
   Это ваше решение как издателя, при сомнениях сверьтесь с правилами Apple.
   Privacy Policy URL: `https://github.com/Arthuralend/FantasticReader/blob/main/PRIVACY.md`
9. **Цена и страны, возрастной рейтинг** (анкета → 4+), категория **Productivity**.
10. **Отправка на проверку.** Выберите сборку, вставьте заметки из `review_information/notes.txt` → Submit for Review.

Новая версия: поменяйте `MARKETING_VERSION` в `project.yml` и снова запустите workflow **App Store**.
Номер сборки увеличивается автоматически.
