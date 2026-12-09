# Kelime sorma popup’ı

Koyu lacivert/mor yüzey, dalga biçimli ışıklar, bulanık arka plan, kitap okuyan robot, açık renkli arama alanı ve mor ana eylem düğmesi kullanılır. Başlık, alanlar, örnek kelimeler ve düğmeler Flutter bileşenleridir. Küçük ekranlarda içerik kayar; büyük yazı boyutunda eylemler alt alta gelir.

Robot görseli: [assets/images/word_query_robot.png](../assets/images/word_query_robot.png). Mevcut robot görseli değiştirilmedi. Yeni PNG, yerleşik `image_gen.imagegen` aracıyla, şeffaf arka plan istenerek üretildi. Referans olarak `assets/images/robot.png` kullanıldı.

Kullanılan üretim prompt’u:

> Create ONE transparent-background UI illustration asset for the Wordly vocabulary popup, using the attached character sheet ONLY as character identity reference. Isolate the same adorable glossy white 3D robot, black rounded glass face, two happy upward-curved glowing blue eyes and tiny smile, violet-blue circular ears, violet ball antenna. Waist-up three-quarter front view, holding an open vivid purple hardcover book with a single white capital W on the cover. Robot looks happily down toward the book while face remains clearly visible. Premium polished soft 3D rendering, rich violet rim lighting, cool blue reflections. Compose the complete robot and book centered, antenna fully within frame, large readable face, generous transparent margin around silhouette. No background, no ground plane, no labels, no extra characters, no sheet, no UI, no speech bubbles, no text except W on book. This is a new standalone asset derived from the reference character, not an edit of the sheet layout. Output must have genuine transparent alpha.

Kontrol: `flutter test test/word_query_dialog_test.dart test/chat_test.dart`. Önizleme üretimi için `--dart-define=EXPORT_WORD_QUERY_PREVIEW=true` eklenebilir; uygulama içi önizleme `.local-assistant/word-query-preview.png` dosyasına yazılır.
