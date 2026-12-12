#!/usr/bin/env python3
"""Writes App Store Connect metadata (fastlane 'deliver' layout) into
AppStore/metadata/<locale>/ and checks Apple's length limits."""
import os, sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
NAME = "Fantastic PDF compressor 2027"
PRIVACY = "https://github.com/Arthuralend/PDF_Compressor_ultra/blob/claude/ecstatic-thompson-dllrpc/AppStore/PRIVACY.md"
SUPPORT = "https://github.com/Arthuralend/PDF_Compressor_ultra/issues"

M = {}
M["en-US"] = dict(
subtitle="Shrink PDFs, keep text sharp",
promo="Make PDFs much smaller: photos are re-encoded with JPEGli, while text and vectors stay sharp and searchable. 1-bit JBIG2 mode for scans. Works offline.",
keywords="pdf,compress,compressor,reduce,shrink,size,jpeg,jbig2,scan,optimize,document,smaller,dpi",
desc="""Fantastic PDF compressor makes PDF files smaller without turning pages into pictures. Text stays text: you can still select, copy and search it, and fonts and vector graphics keep their full quality.

• Photos and scans are downsampled to the resolution you choose, based on their real size on the page, and re-encoded with JPEGli — 25–35% smaller than regular JPEG at the same quality.
• Text, fonts and vector graphics are compressed losslessly; duplicates are merged and unused data is removed.
• 5 presets from 72 to 300 dpi plus manual resolution and quality.
• Grayscale mode and 1-bit black & white mode with lossless JBIG2 and CCITT G4 — scanned documents become 5–20× smaller.
• Master mode: keep chosen pages or images untouched and set the color mode for each page.
• Batch processing with sorting by name or size, a detailed report for every image, password-protected and damaged PDFs.
• Everything runs offline on your Mac. Your files never leave your computer.
• Interface in 16 languages.""")
M["ru"] = dict(
subtitle="Сжатие PDF без потери текста",
promo="Уменьшайте PDF в разы: фото пережимаются кодеком JPEGli, а текст и векторы остаются чёткими и доступными для поиска. Ч/б режим JBIG2 для сканов. Без интернета.",
keywords="pdf,сжать,сжатие,уменьшить,размер,компрессор,jpeg,jbig2,скан,документ,оптимизация,dpi",
desc="""Fantastic PDF compressor уменьшает PDF-файлы, не превращая страницы в картинки. Текст остаётся текстом: его можно выделять, копировать и искать, а шрифты и векторная графика сохраняют полное качество.

• Фото и сканы уменьшаются до выбранного разрешения с учётом их реального размера на странице и перекодируются JPEGli — на 25–35% меньше обычного JPEG при том же качестве.
• Текст, шрифты и векторы сжимаются без потерь, дубликаты объединяются, лишние данные удаляются.
• 5 уровней сжатия от 72 до 300 dpi и ручной выбор разрешения и качества.
• Режим оттенков серого и чёрно-белый режим 1 бит с JBIG2 без потерь и CCITT G4 — сканы документов становятся в 5–20 раз меньше.
• Мастер-режим: оставьте выбранные страницы или изображения без изменений и задайте цвет для каждой страницы.
• Пакетная обработка с сортировкой по имени и размеру, подробный отчёт по каждому изображению, защищённые паролем и повреждённые PDF.
• Всё работает на вашем Mac без интернета. Файлы никуда не отправляются.
• Интерфейс на 16 языках.""")
M["uk"] = dict(
subtitle="Стиснення PDF, текст чіткий",
promo="Зменшуйте PDF у рази: фото перестискаються кодеком JPEGli, а текст і вектори залишаються чіткими й доступними для пошуку. Ч/б режим JBIG2 для сканів. Без інтернету.",
keywords="pdf,стиснути,стиснення,зменшити,розмір,компресор,jpeg,jbig2,скан,документ,оптимізація,dpi",
desc="""Fantastic PDF compressor зменшує PDF-файли, не перетворюючи сторінки на картинки. Текст залишається текстом: його можна виділяти, копіювати й шукати, а шрифти та векторна графіка зберігають повну якість.

• Фото й скани зменшуються до вибраної роздільності з урахуванням їхнього реального розміру на сторінці й перекодовуються JPEGli — на 25–35% менше за звичайний JPEG за тієї ж якості.
• Текст, шрифти й вектори стискаються без втрат, дублікати об’єднуються, зайві дані видаляються.
• 5 рівнів стиснення від 72 до 300 dpi та ручний вибір роздільності й якості.
• Режим відтінків сірого та чорно-білий режим 1 біт з JBIG2 без втрат і CCITT G4 — скани документів стають у 5–20 разів меншими.
• Майстер-режим: залиште вибрані сторінки чи зображення без змін і задайте колір для кожної сторінки.
• Пакетна обробка із сортуванням за назвою й розміром, докладний звіт про кожне зображення, захищені паролем і пошкоджені PDF.
• Усе працює на вашому Mac без інтернету. Файли нікуди не надсилаються.
• Інтерфейс 16 мовами.""")
M["de-DE"] = dict(
subtitle="PDFs verkleinern, Text bleibt",
promo="Machen Sie PDFs viel kleiner: Fotos werden mit JPEGli neu kodiert, Text und Vektoren bleiben scharf und durchsuchbar. 1-Bit-JBIG2-Modus für Scans. Ganz offline.",
keywords="pdf,komprimieren,verkleinern,größe,kompressor,jpeg,jbig2,scan,dokument,optimieren,dpi,klein",
desc="""Fantastic PDF compressor verkleinert PDF-Dateien, ohne Seiten in Bilder zu verwandeln. Text bleibt Text: Sie können ihn weiterhin auswählen, kopieren und durchsuchen, Schriften und Vektorgrafiken behalten ihre volle Qualität.

• Fotos und Scans werden anhand ihrer tatsächlichen Größe auf der Seite auf die gewählte Auflösung verkleinert und mit JPEGli neu kodiert – 25–35 % kleiner als normales JPEG bei gleicher Qualität.
• Text, Schriften und Vektorgrafiken werden verlustfrei komprimiert, Duplikate zusammengeführt und unnötige Daten entfernt.
• 5 Voreinstellungen von 72 bis 300 dpi sowie manuelle Auflösung und Qualität.
• Graustufenmodus und 1-Bit-Schwarzweißmodus mit verlustfreiem JBIG2 und CCITT G4 – gescannte Dokumente werden 5–20× kleiner.
• Master-Modus: Ausgewählte Seiten oder Bilder unverändert lassen und den Farbmodus pro Seite festlegen.
• Stapelverarbeitung mit Sortierung nach Name oder Größe, ausführlicher Bericht zu jedem Bild, passwortgeschützte und beschädigte PDFs.
• Alles läuft offline auf Ihrem Mac. Ihre Dateien verlassen nie Ihren Computer.
• Benutzeroberfläche in 16 Sprachen.""")
M["fr-FR"] = dict(
subtitle="Réduire les PDF, texte intact",
promo="Rendez vos PDF bien plus légers : les photos sont réencodées avec JPEGli, le texte et les vecteurs restent nets et consultables. Mode JBIG2 1 bit pour les scans.",
keywords="pdf,compresser,compression,réduire,taille,jpeg,jbig2,scan,document,optimiser,dpi,léger",
desc="""Fantastic PDF compressor réduit la taille des fichiers PDF sans transformer les pages en images. Le texte reste du texte : vous pouvez toujours le sélectionner, le copier et le rechercher, et les polices et graphiques vectoriels gardent toute leur qualité.

• Les photos et scans sont réduits à la résolution choisie, selon leur taille réelle sur la page, puis réencodés avec JPEGli — 25 à 35 % plus légers qu’un JPEG classique à qualité égale.
• Le texte, les polices et les graphiques vectoriels sont compressés sans perte ; les doublons sont fusionnés et les données inutiles supprimées.
• 5 préréglages de 72 à 300 dpi, plus résolution et qualité manuelles.
• Mode niveaux de gris et mode noir et blanc 1 bit avec JBIG2 sans perte et CCITT G4 — les documents scannés deviennent 5 à 20× plus légers.
• Mode expert : conservez intactes les pages ou images choisies et définissez le mode couleur de chaque page.
• Traitement par lots avec tri par nom ou taille, rapport détaillé pour chaque image, PDF protégés par mot de passe ou endommagés.
• Tout fonctionne hors ligne sur votre Mac. Vos fichiers ne quittent jamais votre ordinateur.
• Interface en 16 langues.""")
M["es-ES"] = dict(
subtitle="Reduce PDF, texto intacto",
promo="Haz tus PDF mucho más ligeros: las fotos se recodifican con JPEGli y el texto y los vectores siguen nítidos y con búsqueda. Modo JBIG2 de 1 bit para escaneos.",
keywords="pdf,comprimir,compresor,reducir,tamaño,jpeg,jbig2,escaneo,documento,optimizar,ppp,ligero",
desc="""Fantastic PDF compressor reduce el tamaño de los archivos PDF sin convertir las páginas en imágenes. El texto sigue siendo texto: puedes seleccionarlo, copiarlo y buscarlo, y las fuentes y los gráficos vectoriales conservan toda su calidad.

• Las fotos y los escaneos se reducen a la resolución que elijas, según su tamaño real en la página, y se recodifican con JPEGli: entre un 25 y un 35 % más pequeños que un JPEG normal con la misma calidad.
• El texto, las fuentes y los gráficos vectoriales se comprimen sin pérdida; los duplicados se combinan y se eliminan los datos innecesarios.
• 5 ajustes predefinidos de 72 a 300 ppp, además de resolución y calidad manuales.
• Modo de escala de grises y modo blanco y negro de 1 bit con JBIG2 sin pérdida y CCITT G4: los documentos escaneados quedan de 5 a 20 veces más pequeños.
• Modo experto: deja intactas las páginas o imágenes que elijas y define el modo de color de cada página.
• Procesamiento por lotes con orden por nombre o tamaño, informe detallado de cada imagen, PDF protegidos con contraseña y dañados.
• Todo funciona sin conexión en tu Mac. Tus archivos nunca salen de tu ordenador.
• Interfaz en 16 idiomas.""")
M["it"] = dict(
subtitle="Riduci i PDF, testo intatto",
promo="Rendi i PDF molto più leggeri: le foto vengono ricodificate con JPEGli, testo e vettori restano nitidi e ricercabili. Modalità JBIG2 a 1 bit per le scansioni. Offline.",
keywords="pdf,comprimere,compressore,ridurre,dimensione,jpeg,jbig2,scansione,documento,ottimizzare,dpi",
desc="""Fantastic PDF compressor riduce le dimensioni dei file PDF senza trasformare le pagine in immagini. Il testo resta testo: puoi ancora selezionarlo, copiarlo e cercarlo, e font e grafica vettoriale mantengono la piena qualità.

• Foto e scansioni vengono ridotte alla risoluzione scelta, in base alla loro dimensione reale sulla pagina, e ricodificate con JPEGli: il 25–35% più piccole di un normale JPEG a parità di qualità.
• Testo, font e grafica vettoriale vengono compressi senza perdita; i duplicati vengono uniti e i dati inutili rimossi.
• 5 preimpostazioni da 72 a 300 dpi, più risoluzione e qualità manuali.
• Modalità scala di grigi e modalità bianco e nero a 1 bit con JBIG2 senza perdita e CCITT G4: i documenti scansionati diventano da 5 a 20 volte più piccoli.
• Modalità esperto: lascia invariate pagine o immagini scelte e imposta la modalità colore per ogni pagina.
• Elaborazione in batch con ordinamento per nome o dimensione, rapporto dettagliato per ogni immagine, PDF protetti da password e danneggiati.
• Tutto funziona offline sul tuo Mac. I tuoi file non lasciano mai il computer.
• Interfaccia in 16 lingue.""")
M["pt-BR"] = dict(
subtitle="Reduza PDFs, texto intacto",
promo="Deixe seus PDFs muito menores: as fotos são recodificadas com JPEGli e o texto e os vetores continuam nítidos e pesquisáveis. Modo JBIG2 1 bit para digitalizações.",
keywords="pdf,comprimir,compressor,reduzir,tamanho,jpeg,jbig2,digitalização,documento,otimizar,dpi",
desc="""O Fantastic PDF compressor reduz o tamanho de arquivos PDF sem transformar as páginas em imagens. O texto continua sendo texto: você ainda pode selecioná-lo, copiá-lo e pesquisá-lo, e as fontes e os gráficos vetoriais mantêm a qualidade total.

• Fotos e digitalizações são reduzidas à resolução escolhida, de acordo com o tamanho real na página, e recodificadas com JPEGli — 25–35% menores que um JPEG comum com a mesma qualidade.
• Texto, fontes e gráficos vetoriais são comprimidos sem perdas; duplicatas são mescladas e dados desnecessários removidos.
• 5 predefinições de 72 a 300 dpi, além de resolução e qualidade manuais.
• Modo tons de cinza e modo preto e branco de 1 bit com JBIG2 sem perdas e CCITT G4 — documentos digitalizados ficam de 5 a 20 vezes menores.
• Modo avançado: mantenha intactas as páginas ou imagens escolhidas e defina o modo de cor de cada página.
• Processamento em lote com ordenação por nome ou tamanho, relatório detalhado de cada imagem, PDFs protegidos por senha e danificados.
• Tudo funciona offline no seu Mac. Seus arquivos nunca saem do computador.
• Interface em 16 idiomas.""")
M["nl-NL"] = dict(
subtitle="Kleinere pdf’s, scherpe tekst",
promo="Maak pdf’s veel kleiner: foto’s worden opnieuw gecodeerd met JPEGli, terwijl tekst en vectoren scherp en doorzoekbaar blijven. 1-bit JBIG2 voor scans. Werkt offline.",
keywords="pdf,comprimeren,verkleinen,grootte,compressor,jpeg,jbig2,scan,document,optimaliseren,dpi",
desc="""Fantastic PDF compressor maakt pdf-bestanden kleiner zonder pagina’s in afbeeldingen te veranderen. Tekst blijft tekst: je kunt hem nog steeds selecteren, kopiëren en doorzoeken, en lettertypen en vectorafbeeldingen behouden hun volledige kwaliteit.

• Foto’s en scans worden verkleind tot de gekozen resolutie, op basis van hun werkelijke grootte op de pagina, en opnieuw gecodeerd met JPEGli — 25–35% kleiner dan gewone JPEG bij dezelfde kwaliteit.
• Tekst, lettertypen en vectorafbeeldingen worden verliesvrij gecomprimeerd; duplicaten worden samengevoegd en overbodige gegevens verwijderd.
• 5 voorinstellingen van 72 tot 300 dpi, plus handmatige resolutie en kwaliteit.
• Grijswaardenmodus en 1-bit zwart-witmodus met verliesvrije JBIG2 en CCITT G4 — gescande documenten worden 5–20× kleiner.
• Expertmodus: laat gekozen pagina’s of afbeeldingen ongewijzigd en stel per pagina de kleurmodus in.
• Batchverwerking met sorteren op naam of grootte, een gedetailleerd rapport per afbeelding, met wachtwoord beveiligde en beschadigde pdf’s.
• Alles werkt offline op je Mac. Je bestanden verlaten je computer nooit.
• Interface in 16 talen.""")
M["pl"] = dict(
subtitle="Mniejsze PDF, ostry tekst",
promo="Zmniejszaj PDF wielokrotnie: zdjęcia są ponownie kodowane przez JPEGli, a tekst i wektory pozostają ostre i przeszukiwalne. Tryb JBIG2 1 bit dla skanów. Bez internetu.",
keywords="pdf,kompresja,kompresor,zmniejszyć,rozmiar,jpeg,jbig2,skan,dokument,optymalizacja,dpi",
desc="""Fantastic PDF compressor zmniejsza pliki PDF bez zamieniania stron w obrazy. Tekst pozostaje tekstem: nadal można go zaznaczać, kopiować i przeszukiwać, a czcionki i grafika wektorowa zachowują pełną jakość.

• Zdjęcia i skany są pomniejszane do wybranej rozdzielczości na podstawie ich rzeczywistego rozmiaru na stronie i ponownie kodowane przez JPEGli — o 25–35% mniejsze niż zwykły JPEG przy tej samej jakości.
• Tekst, czcionki i grafika wektorowa są kompresowane bezstratnie, duplikaty są scalane, a zbędne dane usuwane.
• 5 ustawień od 72 do 300 dpi oraz ręczny wybór rozdzielczości i jakości.
• Tryb odcieni szarości i czarno-biały tryb 1 bit z bezstratnym JBIG2 i CCITT G4 — zeskanowane dokumenty stają się 5–20 razy mniejsze.
• Tryb zaawansowany: pozostaw wybrane strony lub obrazy bez zmian i ustaw tryb koloru dla każdej strony.
• Przetwarzanie wsadowe z sortowaniem według nazwy lub rozmiaru, szczegółowy raport dla każdego obrazu, PDF chronione hasłem i uszkodzone.
• Wszystko działa offline na Twoim Macu. Pliki nigdy nie opuszczają komputera.
• Interfejs w 16 językach.""")
M["tr"] = dict(
subtitle="PDF küçült, metin net kalsın",
promo="PDF’leri çok daha küçük yapın: fotoğraflar JPEGli ile yeniden kodlanır, metin ve vektörler net ve aranabilir kalır. Taramalar için 1 bit JBIG2 modu. Çevrimdışı çalışır.",
keywords="pdf,sıkıştır,sıkıştırma,küçült,boyut,jpeg,jbig2,tarama,belge,optimize,dpi,kompresör",
desc="""Fantastic PDF compressor, sayfaları resme dönüştürmeden PDF dosyalarını küçültür. Metin metin olarak kalır: seçebilir, kopyalayabilir ve arayabilirsiniz; fontlar ve vektör grafikler tam kalitesini korur.

• Fotoğraflar ve taramalar, sayfadaki gerçek boyutlarına göre seçtiğiniz çözünürlüğe küçültülür ve JPEGli ile yeniden kodlanır — aynı kalitede normal JPEG’den %25–35 daha küçük.
• Metin, fontlar ve vektör grafikler kayıpsız sıkıştırılır; kopyalar birleştirilir, gereksiz veriler kaldırılır.
• 72’den 300 dpi’ye 5 hazır ayar ve elle çözünürlük ve kalite seçimi.
• Gri tonlama modu ile kayıpsız JBIG2 ve CCITT G4 kullanan 1 bit siyah beyaz mod — taranan belgeler 5–20 kat küçülür.
• Uzman modu: seçtiğiniz sayfaları veya görüntüleri değiştirmeden bırakın ve her sayfa için renk modunu ayarlayın.
• Ada veya boyuta göre sıralamalı toplu işleme, her görüntü için ayrıntılı rapor, parola korumalı ve hasarlı PDF’ler.
• Her şey Mac’inizde çevrimdışı çalışır. Dosyalarınız bilgisayarınızdan asla çıkmaz.
• 16 dilde arayüz.""")
M["zh-Hans"] = dict(
subtitle="压缩 PDF，文字依然清晰",
promo="让 PDF 大幅变小：照片使用 JPEGli 重新编码，文字和矢量保持清晰并可搜索。为扫描件提供 1 位 JBIG2 模式。完全离线运行。",
keywords="pdf,压缩,缩小,减小,大小,压缩器,jpeg,jbig2,扫描,文档,优化,dpi,体积",
desc="""Fantastic PDF compressor 能缩小 PDF 文件，而不会把页面变成图片。文字依然是文字：你仍可选择、拷贝和搜索，字体和矢量图形保持完整质量。

• 照片和扫描件会根据其在页面上的实际大小缩小到你选择的分辨率，并用 JPEGli 重新编码——同等质量下比普通 JPEG 小 25–35%。
• 文字、字体和矢量图形进行无损压缩；合并重复内容，移除多余数据。
• 72 至 300 dpi 的 5 种预设，以及手动设置分辨率和质量。
• 灰度模式和 1 位黑白模式，使用无损 JBIG2 和 CCITT G4——扫描文档可缩小 5–20 倍。
• 高级模式：让所选页面或图像保持原样，并为每一页设置颜色模式。
• 批量处理并可按名称或大小排序，每张图像的详细报告，支持受密码保护和已损坏的 PDF。
• 一切都在你的 Mac 上离线运行，文件绝不会离开你的电脑。
• 界面支持 16 种语言。""")
M["ja"] = dict(
subtitle="PDFを圧縮、文字はくっきり",
promo="PDFを大幅に小さく：写真はJPEGliで再エンコードし、テキストとベクターは鮮明で検索可能なまま。スキャン用の1ビットJBIG2モード。完全オフラインで動作。",
keywords="pdf,圧縮,縮小,軽量化,サイズ,コンプレッサ,jpeg,jbig2,スキャン,書類,最適化,dpi",
desc="""Fantastic PDF compressorは、ページを画像に変えずにPDFファイルを小さくします。テキストはテキストのまま。選択、コピー、検索ができ、フォントとベクターグラフィックは完全な品質を保ちます。

• 写真やスキャン画像は、ページ上の実際のサイズに基づいて選択した解像度に縮小され、JPEGliで再エンコードされます。同じ品質で通常のJPEGより25〜35%小さくなります。
• テキスト、フォント、ベクターグラフィックはロスレスで圧縮され、重複は統合され、不要なデータは削除されます。
• 72〜300 dpiの5つのプリセットに加え、解像度と品質を手動で設定できます。
• グレースケールモードと、ロスレスJBIG2とCCITT G4による1ビット白黒モード。スキャンした書類は5〜20分の1になります。
• マスターモード：選んだページや画像をそのまま残し、ページごとにカラーモードを設定できます。
• 名前やサイズで並べ替えられる一括処理、画像ごとの詳細レポート、パスワード保護されたPDFや破損したPDFにも対応。
• すべてMac上でオフライン動作。ファイルがコンピュータの外に出ることはありません。
• 16言語のインターフェイス。""")
M["ko"] = dict(
subtitle="PDF는 작게, 텍스트는 선명하게",
promo="PDF를 훨씬 작게 만드십시오. 사진은 JPEGli로 다시 인코딩되고 텍스트와 벡터는 선명하고 검색 가능하게 유지됩니다. 스캔용 1비트 JBIG2 모드. 오프라인 작동.",
keywords="pdf,압축,압축기,줄이기,크기,용량,jpeg,jbig2,스캔,문서,최적화,dpi",
desc="""Fantastic PDF compressor는 페이지를 그림으로 바꾸지 않고 PDF 파일을 작게 만듭니다. 텍스트는 텍스트로 유지되어 선택, 복사, 검색할 수 있으며 서체와 벡터 그래픽은 원래 품질을 유지합니다.

• 사진과 스캔은 페이지에서의 실제 크기를 기준으로 선택한 해상도로 축소되고 JPEGli로 다시 인코딩됩니다. 같은 품질에서 일반 JPEG보다 25–35% 작습니다.
• 텍스트, 서체 및 벡터 그래픽은 무손실로 압축되며 중복은 병합되고 불필요한 데이터는 제거됩니다.
• 72–300dpi의 5가지 사전 설정과 수동 해상도 및 품질 설정.
• 회색조 모드와 무손실 JBIG2 및 CCITT G4를 사용하는 1비트 흑백 모드로 스캔 문서가 5–20배 작아집니다.
• 마스터 모드: 선택한 페이지나 이미지를 그대로 유지하고 페이지마다 색상 모드를 설정할 수 있습니다.
• 이름이나 크기순으로 정렬되는 일괄 처리, 이미지별 상세 보고서, 암호로 보호되거나 손상된 PDF 지원.
• 모든 작업은 Mac에서 오프라인으로 실행됩니다. 파일이 컴퓨터 밖으로 나가지 않습니다.
• 16개 언어 인터페이스.""")
M["ar-SA"] = dict(
subtitle="صغّر PDF مع بقاء النص واضحًا",
promo="اجعل ملفات PDF أصغر بكثير: يُعاد ترميز الصور باستخدام JPEGli بينما تبقى النصوص والمتجهات واضحة وقابلة للبحث. وضع JBIG2 بدقة 1 بت للمسح الضوئي. يعمل دون إنترنت.",
keywords="pdf,ضغط,تصغير,حجم,ضاغط,jpeg,jbig2,مسح ضوئي,مستند,تحسين,dpi",
desc="""يصغّر Fantastic PDF compressor ملفات PDF دون تحويل الصفحات إلى صور. يبقى النص نصًا: يمكنك تحديده ونسخه والبحث فيه، وتحتفظ الخطوط والرسومات المتجهة بجودتها الكاملة.

• تُصغَّر الصور والمستندات الممسوحة ضوئيًا إلى الدقة التي تختارها وفقًا لحجمها الفعلي على الصفحة، ثم يُعاد ترميزها باستخدام JPEGli — أصغر بنسبة 25–35% من JPEG العادي بالجودة نفسها.
• تُضغط النصوص والخطوط والرسومات المتجهة دون فقدان، وتُدمج التكرارات وتُزال البيانات غير الضرورية.
• 5 إعدادات مسبقة من 72 إلى 300 نقطة/بوصة، بالإضافة إلى دقة وجودة يدوية.
• وضع تدرج الرمادي ووضع الأبيض والأسود بدقة 1 بت مع JBIG2 دون فقدان وCCITT G4 — تصبح المستندات الممسوحة أصغر بـ 5–20 مرة.
• الوضع المتقدم: أبقِ الصفحات أو الصور المختارة دون تغيير وحدد وضع اللون لكل صفحة.
• معالجة دفعية مع الفرز حسب الاسم أو الحجم، وتقرير مفصل لكل صورة، ودعم ملفات PDF المحمية بكلمة سر والتالفة.
• يعمل كل شيء دون إنترنت على جهاز Mac. لا تغادر ملفاتك جهازك أبدًا.
• واجهة بـ 16 لغة.""")

errors = []
for loc, d in M.items():
    for field, limit in [("subtitle", 30), ("promo", 170), ("keywords", 100), ("desc", 4000)]:
        if len(d[field]) > limit:
            errors.append(f"{loc} {field}: {len(d[field])} > {limit}")
if len(NAME) > 30:
    errors.append("name too long")
if errors:
    print("\n".join(errors)); sys.exit(1)
for loc, d in M.items():
    p = os.path.join(ROOT, "AppStore/metadata", loc)
    os.makedirs(p, exist_ok=True)
    files = {"name.txt": NAME, "subtitle.txt": d["subtitle"], "promotional_text.txt": d["promo"],
             "keywords.txt": d["keywords"], "description.txt": d["desc"],
             "privacy_url.txt": PRIVACY, "support_url.txt": SUPPORT}
    for fn, text in files.items():
        with open(os.path.join(p, fn), "w", encoding="utf-8") as f:
            f.write(text + "\n")
print(f"OK: {len(M)} App Store locales")
