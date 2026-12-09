# Kelime Avı

Kelime Oyunları → Kelime Avı doğrudan büyüteçli robotun bulunduğu tanıtım ekranını açar. Başla, dairesel harf tahtasına geçer. Kelime kataloğundan seçilen 3–7 harfli kelimeler ve bu harflerle kurulabilen diğer katalog kelimeleri kabul edilir. Her kutu bir kelimede bir kez kullanılabilir; aynı harfin birden fazla kutusu varsa bunlar ayrı ayrı kullanılabilir. Dokunarak veya sürükleyerek seçim yapılır. Karıştırma harfleri yeniden dizer ve mevcut seçimi temizler. Silme düğmesi son seçilen harfi kaldırır.

Bulunan her yeni kelime 10 puan kazandırır. Tekrar bulunan veya katalogda olmayan kelimeler puan kazandırmaz. Seviye hedefi ilk dört seviyede en fazla dört kelime, sonraki seviyelerde en fazla beş ve altı kelimedir; gerçek uygun kelime sayısı daha azsa hedef buna uyarlanır. Hedef tamamlandığında Sonraki Seviye açılır. Onuncu seviyeden sonra Tekrar Oyna puanı sıfırlar. Süre seviye başında sıfırlanır; tamamlandığında ve uygulama arka plandayken durur.

Görsel: `assets/images/word_hunt_robot.png`. Yerleşik `image_gen.imagegen` ile şeffaf PNG üretildi. `word_query_robot.png` karakter referansı olarak kullanıldı.

Üretim promptu:

> Use case: stylized-concept. One transparent PNG mascot illustration for Wordly Word Hunt introduction. Reference image is character identity only: same adorable glossy white 3D robot, black rounded glass face, glowing blue upward-curved happy eyes, small smile, violet ball antenna, violet-blue circular ears, purple chest badge with white W. NEW full-body standing pose facing viewer, holding a large shiny blue magnifying glass beside its face with one hand. Complete feet and antenna visible. Six small floating colorful alphabet tiles loosely surrounding robot: pink A, yellow B, purple C, violet E, turquoise E, orange L. Premium soft polished 3D rendering, cool violet reflections, friendly playful educational mood. Robot dominates compact square composition, generous transparent margins, no book, no pencil, no trophy, no UI, no background, no captions or watermark. Genuine transparent alpha.

Kontrol: `flutter test test/word_hunt_test.dart test/vocabulary_games_test.dart`. `--dart-define=EXPORT_HUNT_PREVIEW=true` ile `.local-assistant/word-hunt-intro-preview.png` ve `.local-assistant/word-hunt-game-preview.png` üretilebilir.

## Kelime yardımı

Oyun tahtasındaki Yardım al düğmesi, mevcut harflerden kurulabilen ve henüz bulunmamış bir kelimenin Türkçe anlamını ve harf sayısını gösterir. Çeviri yoksa ilk harf ve harf sayısı kullanılır. Kelimeyi göster düğmesi İngilizce kelimeyi açar; hoparlör mevcut iOS telaffuz servisiyle dinletir. Başka ipucu, mümkün olduğunda farklı bir kelime önerir. Yardım açmak puan veya bulunan kelime eklemez; kullanıcı harfleri birleştirip bırakarak kelimeyi tamamlamalıdır. Yardım edilen kelime bulunduğunda kart sıfırlanır; seviye tamamlandığında gizlenir ve yeni seviyede temiz başlar.


## Otomatik kontrol

Kelimeyi Kontrol Et düğmesi kaldırıldı. Sürükleyerek seçim parmak kaldırıldığı anda kontrol edilir; sürükleme devam ederken geçerli bir ara kelime bulunsa bile erken kontrol yapılmaz. Tek tek dokunmayla seçilen kelime, 700 ms yeni seçim yapılmadığında otomatik kontrol edilir. Sürüklemede üçten az harf seçildiyse seçim temizlenip kısa uyarı gösterilir. Seviye tamamlandığında Sonraki Seviye / Tekrar Oyna düğmesi görünür. İptal edilen sürükleme veya arka plana geçiş kelimeyi onaylamaz.
