#!/usr/bin/env python3
"""Генерирует fastlane/metadata/<locale>/*.txt — тексты для страницы в App Store на 18 языках.
Лимиты Apple: name ≤30, subtitle ≤30, keywords ≤100, promotional_text ≤170, description ≤4000."""
import os

REPO = "https://github.com/Arthuralend/FantasticReader"
PRIVACY = REPO + "/blob/main/PRIVACY.md"
SUPPORT = REPO + "/issues"

M = {}  # locale: (subtitle, keywords, promo, description)

M["en-US"] = ("Photos & PDFs to Editable Text",
"ocr,scan,text recognition,pdf,docx,scanner,document,image to text,extract text,searchable",
"Turn scans and photos into clean, editable text. Recognize on your Mac or with Google Cloud Vision, fix areas like in pro OCR suites, export to DOCX or searchable PDF.",
"""Fantastic Reader OCR turns photos and scanned PDFs into clean, editable text. It works the way professional desktop OCR suites do and is built natively for macOS.

• Two recognition engines: text recognition built into macOS (private, works offline) and Google Cloud Vision for a wide range of languages and scripts (uses your own API key).
• Multi-page PDFs: each page is shown separately and can be recognized on its own or all at once.
• Editable recognition areas: recognized text blocks are outlined in green. Shrink, move or delete frames to remove noise, or draw new ones and recognize just that part of the page.
• Clean text: line breaks and hyphenation are removed; paragraphs, headings and verses are restored.
• Export to DOCX (formatted text, no images) or PDF: image only, image with an invisible searchable text layer, or clean text in the font of your choice.
• Interface in 18 languages.

Privacy: with on-device recognition your documents never leave your Mac. With Google Cloud Vision, images are sent directly from your Mac to Google with your own API key. The developer collects no data.""")

M["ru"] = ("Фото и PDF в текст для правки",
"ocr,распознавание текста,сканер,pdf,docx,документ,фото в текст,скан,извлечь текст,word",
"Превращайте сканы и фото в чистый редактируемый текст. Распознавание на Mac или через Google Cloud Vision, правка областей как в профи-OCR, экспорт в DOCX и PDF.",
"""Fantastic Reader OCR превращает фотографии и отсканированные PDF в чистый редактируемый текст. Программа работает как профессиональные OCR-пакеты и создана специально для macOS.

• Два способа распознавания: встроенное распознавание macOS (приватно, без интернета) и Google Cloud Vision для множества языков и алфавитов (с вашим собственным ключом API).
• Многостраничные PDF: каждая страница видна отдельно, распознавать можно по одной или все сразу.
• Редактируемые области: распознанные блоки обведены зелёными рамками. Уменьшайте, двигайте и удаляйте рамки, чтобы убрать мусор, или рисуйте новые и распознавайте только нужный фрагмент.
• Чистый текст: переносы и разрывы строк убираются, абзацы, заголовки и стихи восстанавливаются.
• Экспорт в DOCX (оформленный текст без картинок) или PDF: только изображение, изображение с невидимым текстовым слоем для поиска или чистый текст выбранным шрифтом.
• Интерфейс на 18 языках.

Конфиденциальность: при распознавании на устройстве документы не покидают ваш Mac. С Google Cloud Vision изображения отправляются напрямую с вашего Mac в Google по вашему ключу. Разработчик не собирает никаких данных.""")

M["de-DE"] = ("Fotos & PDFs zu Text",
"ocr,texterkennung,scanner,pdf,docx,dokument,bild zu text,scan,text extrahieren,durchsuchbar",
"Aus Scans und Fotos wird sauberer, bearbeitbarer Text. Erkennung auf dem Mac oder mit Google Cloud Vision, Bereiche bearbeiten, Export als DOCX oder durchsuchbares PDF.",
"""Fantastic Reader OCR verwandelt Fotos und gescannte PDFs in sauberen, bearbeitbaren Text – nach dem Vorbild professioneller OCR-Programme, nativ für macOS entwickelt.

• Zwei Erkennungs-Engines: die in macOS integrierte Texterkennung (privat, offline) und Google Cloud Vision für viele Sprachen und Schriften (mit Ihrem eigenen API-Schlüssel).
• Mehrseitige PDFs: Jede Seite wird einzeln angezeigt und kann einzeln oder alle zusammen erkannt werden.
• Bearbeitbare Erkennungsbereiche: Erkannte Textblöcke sind grün umrandet. Verkleinern, verschieben oder löschen Sie Rahmen, um Störungen zu entfernen, oder zeichnen Sie neue und erkennen Sie nur diesen Teil der Seite.
• Sauberer Text: Zeilenumbrüche und Silbentrennung werden entfernt, Absätze, Überschriften und Verse wiederhergestellt.
• Export als DOCX (formatierter Text ohne Bilder) oder PDF: nur Bild, Bild mit unsichtbarer, durchsuchbarer Textebene oder reiner Text in einer Schrift Ihrer Wahl.
• Oberfläche in 18 Sprachen.

Datenschutz: Bei der Erkennung auf dem Gerät verlassen Ihre Dokumente den Mac nicht. Mit Google Cloud Vision werden Bilder direkt von Ihrem Mac mit Ihrem eigenen Schlüssel an Google gesendet. Der Entwickler erhebt keine Daten.""")

M["es-ES"] = ("Fotos y PDF a texto editable",
"ocr,reconocimiento de texto,escáner,pdf,docx,documento,imagen a texto,escanear,extraer texto",
"Convierte escaneos y fotos en texto limpio y editable. Reconocimiento en tu Mac o con Google Cloud Vision, edición de áreas y exportación a DOCX o PDF con búsqueda.",
"""Fantastic Reader OCR convierte fotos y PDF escaneados en texto limpio y editable. Funciona como las suites profesionales de OCR y está hecho de forma nativa para macOS.

• Dos motores de reconocimiento: el reconocimiento de texto integrado en macOS (privado, sin conexión) y Google Cloud Vision para muchos idiomas y alfabetos (con tu propia clave de API).
• PDF de varias páginas: cada página se muestra por separado y puede reconocerse sola o todas a la vez.
• Áreas de reconocimiento editables: los bloques de texto reconocidos aparecen en marcos verdes. Reduce, mueve o elimina marcos para quitar el ruido, o dibuja otros nuevos y reconoce solo esa parte de la página.
• Texto limpio: se eliminan los saltos de línea y los guiones; se recuperan párrafos, títulos y versos.
• Exporta a DOCX (texto con formato, sin imágenes) o PDF: solo imagen, imagen con capa de texto invisible para búsquedas o texto limpio con la fuente que elijas.
• Interfaz en 18 idiomas.

Privacidad: con el reconocimiento en el dispositivo, tus documentos nunca salen de tu Mac. Con Google Cloud Vision, las imágenes se envían directamente desde tu Mac a Google con tu propia clave. El desarrollador no recopila datos.""")

M["fr-FR"] = ("Photos et PDF en texte",
"ocr,reconnaissance de texte,scanner,pdf,docx,document,image en texte,numériser,extraire",
"Transformez scans et photos en texte propre et modifiable. Reconnaissance sur votre Mac ou avec Google Cloud Vision, zones modifiables, export DOCX ou PDF interrogeable.",
"""Fantastic Reader OCR transforme les photos et les PDF numérisés en texte propre et modifiable. Il fonctionne comme les suites OCR professionnelles et a été conçu nativement pour macOS.

• Deux moteurs de reconnaissance : la reconnaissance de texte intégrée à macOS (privée, hors ligne) et Google Cloud Vision pour de très nombreuses langues et écritures (avec votre propre clé d’API).
• PDF de plusieurs pages : chaque page s’affiche séparément et peut être reconnue seule ou toutes ensemble.
• Zones de reconnaissance modifiables : les blocs de texte reconnus sont encadrés en vert. Réduisez, déplacez ou supprimez les cadres pour éliminer les parasites, ou tracez-en de nouveaux pour ne reconnaître que cette partie de la page.
• Texte propre : retours à la ligne et césures sont supprimés ; paragraphes, titres et vers sont restitués.
• Export en DOCX (texte mis en forme, sans images) ou en PDF : image seule, image avec couche de texte invisible et interrogeable, ou texte seul dans la police de votre choix.
• Interface en 18 langues.

Confidentialité : avec la reconnaissance sur l’appareil, vos documents ne quittent jamais votre Mac. Avec Google Cloud Vision, les images sont envoyées directement de votre Mac à Google avec votre propre clé. Le développeur ne collecte aucune donnée.""")

M["it"] = ("Da foto e PDF a testo",
"ocr,riconoscimento testo,scanner,pdf,docx,documento,immagine in testo,scansione,estrai testo",
"Trasforma scansioni e foto in testo pulito e modificabile. Riconoscimento sul Mac o con Google Cloud Vision, aree modificabili, esportazione in DOCX o PDF ricercabile.",
"""Fantastic Reader OCR trasforma foto e PDF scansionati in testo pulito e modificabile. Funziona come le suite OCR professionali ed è sviluppato in modo nativo per macOS.

• Due motori di riconoscimento: il riconoscimento del testo integrato in macOS (privato, offline) e Google Cloud Vision per moltissime lingue e alfabeti (con la tua chiave API).
• PDF di più pagine: ogni pagina è mostrata separatamente e può essere riconosciuta da sola o tutte insieme.
• Aree di riconoscimento modificabili: i blocchi di testo riconosciuti sono evidenziati da cornici verdi. Riduci, sposta o elimina le cornici per togliere il rumore, oppure disegnane di nuove e riconosci solo quella parte della pagina.
• Testo pulito: vengono rimossi a capo e sillabazioni; paragrafi, titoli e versi vengono ricostruiti.
• Esporta in DOCX (testo formattato, senza immagini) o PDF: solo immagine, immagine con livello di testo invisibile e ricercabile, oppure solo testo con il font che preferisci.
• Interfaccia in 18 lingue.

Privacy: con il riconoscimento sul dispositivo i tuoi documenti non lasciano mai il Mac. Con Google Cloud Vision le immagini vengono inviate direttamente dal tuo Mac a Google con la tua chiave. Lo sviluppatore non raccoglie alcun dato.""")

M["pt-BR"] = ("Fotos e PDFs em texto editável",
"ocr,reconhecimento de texto,scanner,pdf,docx,documento,imagem para texto,digitalizar,extrair",
"Transforme digitalizações e fotos em texto limpo e editável. Reconhecimento no Mac ou com o Google Cloud Vision, áreas editáveis, exportação para DOCX ou PDF pesquisável.",
"""O Fantastic Reader OCR transforma fotos e PDFs digitalizados em texto limpo e editável. Ele funciona como as suítes profissionais de OCR e foi criado nativamente para o macOS.

• Dois mecanismos de reconhecimento: o reconhecimento de texto integrado ao macOS (privado, offline) e o Google Cloud Vision para muitos idiomas e alfabetos (com a sua própria chave de API).
• PDFs com várias páginas: cada página é exibida separadamente e pode ser reconhecida sozinha ou todas de uma vez.
• Áreas de reconhecimento editáveis: os blocos de texto reconhecidos ficam em quadros verdes. Reduza, mova ou apague quadros para remover ruídos, ou desenhe novos e reconheça apenas aquela parte da página.
• Texto limpo: quebras de linha e hifenização são removidas; parágrafos, títulos e versos são restaurados.
• Exporte para DOCX (texto formatado, sem imagens) ou PDF: somente imagem, imagem com camada de texto invisível e pesquisável, ou somente texto na fonte que você escolher.
• Interface em 18 idiomas.

Privacidade: com o reconhecimento no dispositivo, seus documentos nunca saem do Mac. Com o Google Cloud Vision, as imagens são enviadas diretamente do seu Mac ao Google com a sua própria chave. O desenvolvedor não coleta nenhum dado.""")

M["nl-NL"] = ("Foto’s en pdf’s naar tekst",
"ocr,tekstherkenning,scanner,pdf,docx,document,afbeelding naar tekst,scannen,tekst ophalen",
"Maak van scans en foto’s schone, bewerkbare tekst. Herkenning op je Mac of met Google Cloud Vision, bewerkbare gebieden, export naar DOCX of doorzoekbare pdf.",
"""Fantastic Reader OCR maakt van foto’s en gescande pdf’s schone, bewerkbare tekst. De app werkt zoals professionele OCR-pakketten en is native gebouwd voor macOS.

• Twee herkenningsengines: de tekstherkenning die in macOS is ingebouwd (privé, offline) en Google Cloud Vision voor veel talen en schriften (met je eigen API-sleutel).
• Pdf’s met meerdere pagina’s: elke pagina wordt apart getoond en kan los of allemaal tegelijk worden herkend.
• Bewerkbare herkenningsgebieden: herkende tekstblokken krijgen een groen kader. Verklein, verplaats of verwijder kaders om ruis weg te halen, of teken nieuwe en herken alleen dat deel van de pagina.
• Schone tekst: regeleinden en woordafbrekingen worden verwijderd; alinea’s, koppen en versregels worden hersteld.
• Exporteer naar DOCX (opgemaakte tekst, zonder afbeeldingen) of pdf: alleen afbeelding, afbeelding met onzichtbare doorzoekbare tekstlaag of alleen tekst in een lettertype naar keuze.
• Interface in 18 talen.

Privacy: bij herkenning op het apparaat verlaten je documenten je Mac nooit. Met Google Cloud Vision worden afbeeldingen rechtstreeks vanaf je Mac met je eigen sleutel naar Google gestuurd. De ontwikkelaar verzamelt geen gegevens.""")

M["pl"] = ("Zdjęcia i PDF na tekst",
"ocr,rozpoznawanie tekstu,skaner,pdf,docx,dokument,obraz na tekst,skanowanie,wyodrębnij tekst",
"Zamieniaj skany i zdjęcia w czysty, edytowalny tekst. Rozpoznawanie na Macu lub w Google Cloud Vision, edycja obszarów, eksport do DOCX lub przeszukiwalnego PDF.",
"""Fantastic Reader OCR zamienia zdjęcia i zeskanowane pliki PDF w czysty, edytowalny tekst. Działa jak profesjonalne pakiety OCR i został stworzony natywnie dla macOS.

• Dwa silniki rozpoznawania: wbudowane w macOS rozpoznawanie tekstu (prywatne, offline) oraz Google Cloud Vision dla wielu języków i alfabetów (z Twoim własnym kluczem API).
• Wielostronicowe pliki PDF: każda strona jest wyświetlana osobno i można ją rozpoznać pojedynczo lub wszystkie naraz.
• Edytowalne obszary rozpoznawania: rozpoznane bloki tekstu są obramowane na zielono. Zmniejszaj, przesuwaj lub usuwaj ramki, aby pozbyć się zakłóceń, albo rysuj nowe i rozpoznawaj tylko ten fragment strony.
• Czysty tekst: łamania wierszy i dzielenie wyrazów są usuwane, a akapity, nagłówki i wiersze odtwarzane.
• Eksport do DOCX (sformatowany tekst bez obrazów) lub PDF: tylko obraz, obraz z niewidoczną, przeszukiwalną warstwą tekstu albo sam tekst wybraną czcionką.
• Interfejs w 18 językach.

Prywatność: przy rozpoznawaniu na urządzeniu dokumenty nigdy nie opuszczają Twojego Maca. W Google Cloud Vision obrazy są wysyłane bezpośrednio z Twojego Maca do Google z Twoim własnym kluczem. Twórca nie zbiera żadnych danych.""")

M["uk"] = ("Фото і PDF у редагований текст",
"ocr,розпізнавання тексту,сканер,pdf,docx,документ,фото в текст,скан,витягти текст,word",
"Перетворюйте скани й фото на чистий редагований текст. Розпізнавання на Mac або через Google Cloud Vision, редагування областей, експорт у DOCX або PDF із пошуком.",
"""Fantastic Reader OCR перетворює фотографії та відскановані PDF на чистий редагований текст. Програма працює як професійні OCR-пакети й створена спеціально для macOS.

• Два способи розпізнавання: вбудоване розпізнавання тексту macOS (приватно, без інтернету) і Google Cloud Vision для багатьох мов і абеток (з вашим власним ключем API).
• Багатосторінкові PDF: кожну сторінку видно окремо, розпізнавати можна по одній або всі одразу.
• Редаговані області: розпізнані блоки тексту обведено зеленими рамками. Зменшуйте, пересувайте й видаляйте рамки, щоб прибрати зайве, або малюйте нові й розпізнавайте лише потрібну частину сторінки.
• Чистий текст: розриви рядків і перенесення прибираються, абзаци, заголовки й вірші відновлюються.
• Експорт у DOCX (оформлений текст без зображень) або PDF: лише зображення, зображення з невидимим текстовим шаром для пошуку або чистий текст вибраним шрифтом.
• Інтерфейс 18 мовами.

Конфіденційність: під час розпізнавання на пристрої документи не залишають ваш Mac. З Google Cloud Vision зображення надсилаються безпосередньо з вашого Mac до Google за вашим ключем. Розробник не збирає жодних даних.""")

M["tr"] = ("Fotoğraf ve PDF’den metne",
"ocr,metin tanıma,tarayıcı,pdf,docx,belge,görüntüden metne,tarama,metin çıkar,aranabilir",
"Taramaları ve fotoğrafları temiz, düzenlenebilir metne dönüştürün. Mac’te ya da Google Cloud Vision ile tanıma, alan düzenleme, DOCX veya aranabilir PDF çıktısı.",
"""Fantastic Reader OCR, fotoğrafları ve taranmış PDF’leri temiz, düzenlenebilir metne dönüştürür. Profesyonel OCR paketleri gibi çalışır ve macOS için yerel olarak geliştirilmiştir.

• İki tanıma motoru: macOS’e yerleşik metin tanıma (gizli, çevrimdışı) ve çok sayıda dil ile yazı sistemi için Google Cloud Vision (kendi API anahtarınızla).
• Çok sayfalı PDF’ler: her sayfa ayrı gösterilir; tek tek ya da hepsi birden tanınabilir.
• Düzenlenebilir tanıma alanları: tanınan metin blokları yeşil çerçeveyle gösterilir. Gürültüyü temizlemek için çerçeveleri küçültün, taşıyın veya silin; ya da yenilerini çizip sayfanın yalnızca o bölümünü tanıyın.
• Temiz metin: satır sonları ve heceleme kaldırılır; paragraflar, başlıklar ve dizeler yeniden oluşturulur.
• DOCX (biçimli metin, görselsiz) veya PDF olarak dışa aktarın: yalnızca görüntü, görünmez aranabilir metin katmanlı görüntü ya da seçtiğiniz yazı tipinde yalnızca metin.
• 18 dilde arayüz.

Gizlilik: aygıtta tanımada belgeleriniz Mac’inizden hiç çıkmaz. Google Cloud Vision kullanıldığında görüntüler kendi anahtarınızla doğrudan Mac’inizden Google’a gönderilir. Geliştirici hiçbir veri toplamaz.""")

M["ar-SA"] = ("الصور وPDF إلى نص قابل للتعديل",
"ocr,التعرف على النص,ماسح ضوئي,pdf,docx,مستند,صورة إلى نص,مسح,استخراج النص",
"حوّل المستندات الممسوحة والصور إلى نص نظيف قابل للتحرير. تعرّف على النص على جهاز Mac أو عبر Google Cloud Vision، وعدّل المناطق، وصدّر إلى DOCX أو PDF قابل للبحث.",
"""يحوّل Fantastic Reader OCR الصور وملفات PDF الممسوحة ضوئيًا إلى نص نظيف قابل للتحرير. يعمل مثل حزم التعرف الضوئي الاحترافية، وقد صُمم خصيصًا لنظام macOS.

• محركان للتعرف: التعرف على النص المدمج في macOS (خاص ويعمل دون اتصال) وGoogle Cloud Vision لعدد كبير من اللغات والأبجديات (باستخدام مفتاح API الخاص بك).
• ملفات PDF متعددة الصفحات: تُعرض كل صفحة على حدة ويمكن التعرف عليها منفردة أو جميعها دفعة واحدة.
• مناطق تعرف قابلة للتعديل: تظهر كتل النص المتعرَّف عليها داخل إطارات خضراء. صغّر الإطارات أو انقلها أو احذفها لإزالة التشويش، أو ارسم إطارات جديدة وتعرّف على ذلك الجزء من الصفحة فقط.
• نص نظيف: تُزال فواصل الأسطر وتقسيم الكلمات، وتُستعاد الفقرات والعناوين والأبيات.
• التصدير إلى DOCX (نص منسق دون صور) أو PDF: صورة فقط، أو صورة مع طبقة نص غير مرئية قابلة للبحث، أو نص فقط بالخط الذي تختاره.
• واجهة بثماني عشرة لغة.

الخصوصية: عند التعرف على الجهاز لا تغادر مستنداتك جهاز Mac أبدًا. ومع Google Cloud Vision تُرسل الصور مباشرة من جهاز Mac إلى Google باستخدام مفتاحك الخاص. لا يجمع المطوّر أي بيانات.""")

M["hi"] = ("फ़ोटो और PDF से टेक्स्ट",
"ocr,टेक्स्ट पहचान,स्कैनर,pdf,docx,दस्तावेज़,इमेज से टेक्स्ट,स्कैन,टेक्स्ट निकालें",
"स्कैन और फ़ोटो को साफ़, संपादन योग्य टेक्स्ट में बदलें। Mac पर या Google Cloud Vision से पहचान, क्षेत्र संपादन, और DOCX या खोजने योग्य PDF में एक्सपोर्ट।",
"""Fantastic Reader OCR फ़ोटो और स्कैन किए गए PDF को साफ़, संपादन योग्य टेक्स्ट में बदलता है। यह पेशेवर OCR सुइट्स की तरह काम करता है और macOS के लिए नेटिव रूप से बनाया गया है।

• दो पहचान इंजन: macOS में बना टेक्स्ट पहचान (निजी, ऑफ़लाइन) और कई भाषाओं व लिपियों के लिए Google Cloud Vision (आपकी अपनी API कुंजी के साथ)।
• कई पेज वाले PDF: हर पेज अलग दिखाया जाता है और उसे अकेले या सभी को एक साथ पहचाना जा सकता है।
• संपादन योग्य पहचान क्षेत्र: पहचाने गए टेक्स्ट ब्लॉक हरे फ़्रेम में दिखते हैं। अनचाहे हिस्से हटाने के लिए फ़्रेम छोटे करें, खिसकाएँ या हटाएँ, या नए फ़्रेम बनाकर पेज का सिर्फ़ वही हिस्सा पहचानें।
• साफ़ टेक्स्ट: लाइन ब्रेक और हाइफ़नेशन हटाए जाते हैं; अनुच्छेद, शीर्षक और पद्य फिर से बनाए जाते हैं।
• DOCX (फ़ॉर्मेट किया गया टेक्स्ट, बिना इमेज) या PDF में एक्सपोर्ट करें: केवल इमेज, अदृश्य खोजने योग्य टेक्स्ट लेयर वाली इमेज, या आपके चुने फ़ॉन्ट में केवल टेक्स्ट।
• 18 भाषाओं में इंटरफ़ेस।

गोपनीयता: डिवाइस पर पहचान के दौरान आपके दस्तावेज़ कभी आपके Mac से बाहर नहीं जाते। Google Cloud Vision के साथ इमेज आपकी अपनी कुंजी से सीधे आपके Mac से Google को भेजी जाती हैं। डेवलपर कोई डेटा एकत्र नहीं करता।""")

M["ja"] = ("写真とPDFを編集できるテキストに",
"ocr,文字認識,スキャナ,pdf,docx,書類,画像からテキスト,スキャン,テキスト抽出,検索可能",
"スキャンや写真をきれいな編集可能テキストに。Mac上またはGoogle Cloud Visionで認識し、領域を編集して、DOCXや検索可能なPDFに書き出せます。",
"""Fantastic Reader OCRは、写真やスキャンしたPDFをきれいな編集可能テキストに変換します。プロ向けOCRソフトのように使え、macOS向けにネイティブで開発されています。

• 2つの認識エンジン:macOS内蔵の文字認識(プライベート、オフライン対応)と、多数の言語・文字に対応するGoogle Cloud Vision(ご自身のAPIキーを使用)。
• 複数ページのPDF:各ページを個別に表示し、1ページずつでもまとめてでも認識できます。
• 編集できる認識領域:認識したテキストブロックは緑の枠で表示されます。枠を縮小・移動・削除して不要な部分を取り除いたり、新しい枠を描いてその部分だけを認識したりできます。
• きれいなテキスト:改行やハイフネーションを取り除き、段落・見出し・詩の行を復元します。
• DOCX(書式付きテキスト、画像なし)またはPDFに書き出し:画像のみ、検索可能な透明テキストレイヤー付き画像、または選んだフォントでのテキストのみ。
• 18言語のインターフェイス。

プライバシー:デバイス上での認識では、書類がMacの外に出ることはありません。Google Cloud Visionでは、ご自身のキーを使ってMacから直接Googleに画像が送信されます。開発者がデータを収集することはありません。""")

M["ko"] = ("사진과 PDF를 편집 가능한 텍스트로",
"ocr,문자 인식,스캐너,pdf,docx,문서,이미지 텍스트 변환,스캔,텍스트 추출,검색 가능",
"스캔본과 사진을 깔끔하고 편집 가능한 텍스트로 바꾸십시오. Mac에서 또는 Google Cloud Vision으로 인식하고, 영역을 편집하고, DOCX나 검색 가능한 PDF로 내보내십시오.",
"""Fantastic Reader OCR은 사진과 스캔한 PDF를 깔끔하고 편집 가능한 텍스트로 변환합니다. 전문 OCR 소프트웨어처럼 작동하며 macOS용으로 네이티브하게 개발되었습니다.

• 두 가지 인식 엔진: macOS에 내장된 문자 인식(개인정보 보호, 오프라인 사용 가능)과 다양한 언어 및 문자를 지원하는 Google Cloud Vision(본인의 API 키 사용).
• 여러 페이지 PDF: 각 페이지를 따로 표시하며, 한 페이지씩 또는 모두 한 번에 인식할 수 있습니다.
• 편집 가능한 인식 영역: 인식된 텍스트 블록은 초록색 테두리로 표시됩니다. 테두리를 줄이거나 옮기거나 삭제해 불필요한 부분을 없애거나, 새 테두리를 그려 페이지의 해당 부분만 인식할 수 있습니다.
• 깔끔한 텍스트: 줄바꿈과 하이픈 연결을 제거하고 문단, 제목, 시구를 복원합니다.
• DOCX(서식 있는 텍스트, 이미지 제외) 또는 PDF로 내보내기: 이미지만, 검색 가능한 투명 텍스트 레이어가 있는 이미지, 또는 선택한 서체의 텍스트만.
• 18개 언어로 된 인터페이스.

개인정보 보호: 기기에서 인식할 때 문서는 Mac 밖으로 나가지 않습니다. Google Cloud Vision을 사용하면 이미지가 본인의 키로 Mac에서 Google로 직접 전송됩니다. 개발자는 어떠한 데이터도 수집하지 않습니다.""")

M["zh-Hans"] = ("照片和 PDF 转可编辑文本",
"ocr,文字识别,扫描仪,pdf,docx,文档,图片转文字,扫描,提取文字,可搜索",
"将扫描件和照片转换为干净、可编辑的文本。在 Mac 上或通过 Google Cloud Vision 识别,编辑识别区域,导出为 DOCX 或可搜索的 PDF。",
"""Fantastic Reader OCR 可将照片和扫描的 PDF 转换为干净、可编辑的文本。它的使用方式与专业 OCR 软件相同,并专为 macOS 原生打造。

• 两种识别引擎:macOS 内置的文字识别(注重隐私,可离线使用),以及支持多种语言和文字的 Google Cloud Vision(使用你自己的 API 密钥)。
• 多页 PDF:每一页单独显示,可逐页识别,也可一次全部识别。
• 可编辑的识别区域:识别出的文本块以绿色边框标出。缩小、移动或删除边框即可去除杂讯,也可以绘制新边框,只识别页面的这一部分。
• 干净的文本:去除换行和连字符断词,恢复段落、标题和诗行。
• 导出为 DOCX(带格式的文本,不含图像)或 PDF:仅图像、带隐形可搜索文本层的图像,或使用所选字体的纯文本。
• 界面支持 18 种语言。

隐私:使用设备端识别时,你的文档永远不会离开 Mac。使用 Google Cloud Vision 时,图像会通过你自己的密钥直接从你的 Mac 发送到 Google。开发者不收集任何数据。""")

M["zh-Hant"] = ("照片和 PDF 轉可編輯文字",
"ocr,文字辨識,掃描器,pdf,docx,文件,圖片轉文字,掃描,擷取文字,可搜尋",
"將掃描檔和照片轉換為乾淨、可編輯的文字。在 Mac 上或透過 Google Cloud Vision 辨識,編輯辨識區域,輸出為 DOCX 或可搜尋的 PDF。",
"""Fantastic Reader OCR 可將照片和掃描的 PDF 轉換為乾淨、可編輯的文字。它的使用方式與專業 OCR 軟體相同,並專為 macOS 原生打造。

• 兩種辨識引擎:macOS 內建的文字辨識(注重隱私,可離線使用),以及支援多種語言和文字的 Google Cloud Vision(使用你自己的 API 密鑰)。
• 多頁 PDF:每一頁分別顯示,可逐頁辨識,也可一次全部辨識。
• 可編輯的辨識區域:辨識出的文字區塊會以綠色邊框標示。縮小、移動或刪除邊框即可去除雜訊,也可以繪製新邊框,只辨識頁面的該部分。
• 乾淨的文字:移除換行和連字號斷字,並還原段落、標題和詩行。
• 輸出為 DOCX(含格式的文字,不含影像)或 PDF:僅影像、含隱形可搜尋文字層的影像,或使用所選字體的純文字。
• 介面支援 18 種語言。

隱私權:使用裝置端辨識時,你的文件絕不會離開 Mac。使用 Google Cloud Vision 時,影像會透過你自己的密鑰直接從你的 Mac 傳送到 Google。開發者不會收集任何資料。""")

M["id"] = ("Foto & PDF jadi teks",
"ocr,pengenalan teks,pemindai,pdf,docx,dokumen,gambar ke teks,pindai,ekstrak teks,dapat dicari",
"Ubah hasil pindai dan foto menjadi teks yang bersih dan dapat diedit. Kenali di Mac atau dengan Google Cloud Vision, edit area, ekspor ke DOCX atau PDF yang dapat dicari.",
"""Fantastic Reader OCR mengubah foto dan PDF hasil pindai menjadi teks yang bersih dan dapat diedit. Aplikasi ini bekerja seperti paket OCR profesional dan dibuat secara native untuk macOS.

• Dua mesin pengenalan: pengenalan teks bawaan macOS (privat, bekerja offline) dan Google Cloud Vision untuk banyak bahasa dan aksara (dengan kunci API Anda sendiri).
• PDF multihalaman: setiap halaman ditampilkan terpisah dan dapat dikenali satu per satu atau sekaligus.
• Area pengenalan yang dapat diedit: blok teks yang dikenali diberi bingkai hijau. Perkecil, pindahkan, atau hapus bingkai untuk membuang gangguan, atau gambar bingkai baru dan kenali hanya bagian halaman itu.
• Teks bersih: jeda baris dan pemenggalan kata dihapus; paragraf, judul, dan bait dipulihkan.
• Ekspor ke DOCX (teks berformat, tanpa gambar) atau PDF: hanya gambar, gambar dengan lapisan teks tak terlihat yang dapat dicari, atau hanya teks dengan font pilihan Anda.
• Antarmuka dalam 18 bahasa.

Privasi: dengan pengenalan di perangkat, dokumen Anda tidak pernah meninggalkan Mac. Dengan Google Cloud Vision, gambar dikirim langsung dari Mac Anda ke Google menggunakan kunci Anda sendiri. Pengembang tidak mengumpulkan data apa pun.""")

REVIEW_NOTES = """Thank you for reviewing Fantastic Reader OCR.

How to test without any account or key:
1. Launch the app. In the toolbar, set "OCR Engine" to "Apple Vision" (on-device recognition, no network, no key).
2. Click "Open" (or drag in) any photo of printed text or a scanned PDF.
3. Click "Recognize". Recognized text blocks are outlined in green; the text appears on the right.
4. Optional: select a green frame and drag its corners to shrink it, or click "Delete" — the text updates. "New Area" lets you draw a region; orange regions are recognized with "Recognize Areas".
5. Export with "To DOCX" or "To PDF".

Google Cloud Vision is an optional second engine. It requires the user's own Google Cloud API key, entered in Settings and stored in the Keychain. Images are sent directly from the Mac to Google only when the user chooses this engine. The app has no backend, no accounts and no analytics; the developer collects no data.
"""

LIMITS = {"name": 30, "subtitle": 30, "keywords": 100, "promotional_text": 170, "description": 4000}

def main():
    root = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "fastlane", "metadata")
    for loc, (sub, kw, promo, desc) in M.items():
        d = os.path.join(root, loc); os.makedirs(d, exist_ok=True)
        files = {"name": "Fantastic Reader OCR", "subtitle": sub, "keywords": kw,
                 "promotional_text": promo, "description": desc,
                 "privacy_url": PRIVACY, "support_url": SUPPORT}
        for k, v in files.items():
            if k in LIMITS:
                assert len(v) <= LIMITS[k], f"{loc}/{k}: {len(v)} > {LIMITS[k]}: {v[:60]}"
            open(os.path.join(d, k + ".txt"), "w", encoding="utf-8").write(v.strip() + "\n")
    ri = os.path.join(root, "review_information"); os.makedirs(ri, exist_ok=True)
    open(os.path.join(ri, "notes.txt"), "w").write(REVIEW_NOTES)
    open(os.path.join(root, "copyright.txt"), "w").write("2026 Fantastic Reader OCR\n")
    open(os.path.join(root, "primary_category.txt"), "w").write("PRODUCTIVITY\n")
    open(os.path.join(root, "secondary_category.txt"), "w").write("UTILITIES\n")
    print(f"{len(M)} locales → {root}")

if __name__ == "__main__":
    main()
