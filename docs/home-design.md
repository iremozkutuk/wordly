# Bugün ekranı görsel kaynakları

Kullanıcının paylaştığı referanstaki koyu mor/lavanta görünüm Flutter bileşenleriyle uygulanır. Tarih, kelime ve istatistikler gerçek uygulama verilerinden gelir. Dekoratif görseller yerel PNG asset'lerdir. Renkler `lib/app/theme/app_colors.dart` içindeki `HomePalette` üzerinden yönetilir.

Görseller, **imagegen becerisi ve yerleşik image_gen aracıyla** üretildi; CLI/API kullanılmadı. Şeffaf arka plan korundu. Projede kullanılan dosyalar:

- `assets/images/home_globe.png`
- `assets/images/home_books.png`

## Küre için kullanılan prompt

Use case: stylized-concept. Asset type: transparent PNG illustration for the upper right of a premium Flutter vocabulary app. Create one polished 3D glass violet Earth globe with recognizable Europe, Africa, and Asia silhouettes in lavender on a deep purple sphere. A luminous thin lavender elliptical Saturn-like ring orbits diagonally across the front from lower left to upper right. Glossy translucent glass, pale lilac highlights from top right, subtle violet glow. A few small four-point lilac sparkles around it. Front three-quarter view, centered, fully contained in the square frame with generous transparent padding. This is a small 180px UI decoration so the silhouette should be clean and legible. Palette violet, lavender, lilac, pearl. No words, no letters, no labels, no UI, no background panel. Actual transparent background.

## Kitaplar için kullanılan prompt

Use case: stylized-concept. Asset type: transparent PNG illustration for a lavender daily vocabulary card in a premium mobile learning app. One polished 3D still life: two thick closed books stacked slightly offset, a rich violet top cover and pale lavender lower cover, white-lilac page edges, and a dark indigo university graduation cap resting above. The cap has a magenta-pink tassel hanging on the right with one tiny gold bead. A thin pale glowing orbit swirls around the books, with two tiny lavender four-point stars. Three-quarter product view, soft studio highlights and lavender ambient shadows. Whole object centered, fully inside the frame, small generous transparent margins. Designed to display crisply at 160px. Palette glossy violet, lilac, dark navy, touch of pink. No text, no letters, no UI, no background. Actual transparent background.

## Etkileşimler

- Kalp, mevcut kelimeyi favorilere ekler veya çıkarır.
- Devam Et, günün kelimesini öğrenildi olarak kaydeder; kaydedilirken yinelenen işlem engellenir.
- Hoparlör, iOS AVSpeechSynthesizer ile İngilizce telaffuzu oynatır.
- Profil simgesi, mevcut Ayarlar sayfasına gider.
- Alt menü sabit StatefulShellRoute içinde kalır; sayfalar kayma animasyonu olmadan değişir.

Yeni PNG asset'ler ve yerel ses kanalı için tam iOS derlemesi gerekir: `bash tool/run_ios.sh`.
