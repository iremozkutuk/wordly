# Kelime eşleştirme başarı ekranı

Tüm eşleştirmeler doğru olduğunda Kontrol Et düğmesi oyun tahtasını başarı ekranına geçirir. Ekran tur süresini ve doğru/toplam eşleştirme sayısını gösterir. Sonraki Seviye, aynı seçili kelime seviyesindeki sonraki turu başlatır; öğrenen seviyesini değiştirmez. Tur tamamlandığında sayaç sabit kalır.

Görsel: `assets/images/word_matching_success.png`. Yerleşik `image_gen.imagegen` ile şeffaf PNG üretildi; `word_query_robot.png` karakter kimliği referansıdır.

Üretim prompt'u: “Create ONE transparent PNG illustration for Wordly's vocabulary matching success screen. Keep the same adorable glossy white robot, black glass face, glowing happy curved blue eyes, tiny smile, purple ball antenna and violet-blue ears. Full-body triumphant pose facing viewer, holding a shiny golden trophy high in its right hand, left hand happily raised. Purple circular chest badge with white W. Small blue and purple vocabulary tiles near feet, one with B and one with A. Pink, purple, turquoise and gold confetti. Premium polished soft 3D rendering, soft lavender lighting. Complete silhouette inside frame. No book, scene background, UI or captions. Genuine transparent alpha.”

Doğrulama: `flutter test test/word_matching_test.dart test/word_matching_game_test.dart`. `--dart-define=EXPORT_MATCHING_PREVIEW=true` ile `.local-assistant/word-matching-success-preview.png` üretilebilir.
