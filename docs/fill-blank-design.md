# Boşluk Doldurma karşılama ekranı

Açık lavanta arka plan, 1/10 ilerleme göstergesi, kalem tutan robot, beyaz açıklama kartı ve mor gradyanlı Başla düğmesi. Başla, mevcut VocabularyGameScreen içinde fillBlank oyununun ilk seviyesini seçili öğrenme seviyesiyle açar. Boş katalogda düğme kapalıdır. Küçük ekranlarda ve büyük yazıda sayfa kaydırılabilir.

Görsel `assets/images/fill_blank_robot.png`, yerleşik `image_gen.imagegen` ile şeffaf PNG olarak üretildi. `word_query_robot.png` karakter referansı kullanıldı.

İlk üretim promptu:

> Use case: stylized-concept. Generate ONE standalone transparent PNG illustration for the Wordly fill-in-the-blank intro screen. Input image is character identity reference only. Preserve the same cute glossy white 3D robot with black glass face, happy upward-curved glowing blue eyes, tiny smile, round violet-blue ears and purple ball antenna. New pose: robot peeking over a floating white rounded rectangular sentence card, both small hands resting on top of card, holding a big cheerful yellow-orange pencil diagonally upward at viewer's right. On card show only three horizontal rounded purple blank bars, the middle one saturated violet and the other two pale lavender. No letters or words. Centered front view, complete antenna and pencil in frame, compact square composition with generous transparent margins, polished soft 3D render with cool lavender reflections. No book, trophy, confetti, UI frame, background, text or watermark. Genuine transparent alpha.

Son düzenleme promptu:

> Edit this transparent illustration. Preserve the exact robot identity, face, pencil, materials and lighting. Change ONLY the bottom white card: make it a SHORT wide rounded rectangle, about one third of its current height. On this short card display THREE small blank pill segments SIDE BY SIDE IN ONE HORIZONTAL ROW: a long pale lavender pill, a short bright purple pill, a short pale lavender pill. NOT three stacked rows. Robot peeks over the short card with hand on its top edge. Keep robot and pencil complete and centered, retain genuinely transparent background, no text, no UI. Result should resemble a compact friendly vocabulary intro mascot, with a large head above a slim single-row sentence card.

Kontrol: `flutter test test/fill_blank_test.dart test/fill_blank_design_test.dart test/vocabulary_games_test.dart`.

## Soru ekranı

Başla sonrası soru görünümü, süre/ilerleme satırı, sesli cümle kartı, dört yuvarlak seçenek, ipucu kartı ve gradyanlı Sonraki Soru düğmesi içerir. Tur, katalogda yeterli örnek cümle varsa 10 sorudur; daha az uygun örnek varsa gerçek soru sayısı gösterilir. Sayaç aktif cevaplama süresini toplar, cevap seçildiğinde ve uygulama arka plana geçtiğinde durur. Ses, cevap kelimesini açıklamamak için boşluğu “blank” olarak okur. İpucu katalogdaki Türkçe cümle çevirisini, çeviri yoksa kelimenin Türkçe anlamını kullanır. Doğru cevap yeşil, yanlış seçim kırmızı işaretlenir; sonraki soru cevap seçildikten sonra açılır.

Ek kontrol: `flutter test test/fill_blank_question_test.dart`. `--dart-define=EXPORT_FILL_QUESTION_PREVIEW=true` ile `.local-assistant/fill-blank-question-preview.png` üretilebilir.
