# Wordly

Wordly, Flutter ile geliştirdiğim iOS odaklı bir İngilizce kelime öğrenme uygulaması. A1–C1 seviyelerinde 1.000 kelime sunar, kelime pratiğini çevrimdışı çalıştırır ve öğrenme ilerlemesini cihazda saklar.

- Günün kelimesini uygulamada ve SwiftUI/WidgetKit widget’ında gösterir. Widget’a dokununca ilgili kelimenin detay ekranı açılır.
- Kelime kartları, eşleştirme, kelime avı ve boşluk doldurma ile pratik sunar. Favorileri ve öğrenme serisini SQLite’ta saklar.
- İsteğe bağlı sohbet, bilgisayarda çalışan bir Python servisi ve yerel Ollama modeli üzerinden İngilizce pratik yapmayı sağlar.

**Teknolojiler** · Flutter, Dart, Riverpod, GoRouter, SQLite, SwiftUI, WidgetKit, Python, Ollama

[Kurulum](#çalıştırma) · [Mimari](#mimari) · [Testler](#doğrulama) · [Yerel sohbet](docs/local-assistant.md)

## Ekran görüntüleri

| Giriş | Kelime oyunları | Yerel sohbet |
| :---: | :---: | :---: |
| <img src="docs/previews/login-ios.png" alt="Wordly iOS giriş ekranı ve misafir olarak devam etme seçeneği" width="220"> | <img src="docs/previews/vocabulary-games.png" alt="Beş kelime oyununun listelendiği ekran" width="220"> | <img src="docs/previews/local-chat.png" alt="Wordly asistanının İngilizce pratik seçenekleri" width="220"> |

## Çalıştırma

Minimum iOS sürümü 16. Projeyi Flutter 3.38.5 ve Dart 3.10.4 ile geliştirdim. macOS’ta Xcode üzerinden bir iPhone simülatörü açın ve `flutter devices` çıktısındaki cihaz kimliğini kullanın.

```sh
flutter pub get
flutter devices
flutter run -d <iphone-simulator-id>
```

Uygulama açıldığında **Misafir olarak devam et** seçeneğiyle kelime kataloğunu ve alıştırmaları deneyebilirsiniz.

Gerçek cihaz için önce [iOS kurulumunu](docs/ios-setup.md) tamamlayın. Widget extension target, Runner bağımlılığı, Embed App Extensions, URL scheme ve entitlement dosyaları projeye eklenmiştir; extension target'ını yeniden oluşturmayın.

Harici diskte çalışırken macOS `._` metadata dosyaları oluşturabilir. Derleme tamamlandıktan sonra bunların uygulama paketinden temizlenmesi gerekir. Projeyi harici diskte tutarak simülatörde çalıştırmak için:

```sh
bash tool/run_ios.sh
```

Betik açık simülatörü bulur, uygulamayı derler, `._*` dosyalarını temizler ve temizlenen paketi `simctl` ile doğrudan kurup açar. Terminal uygulama çıktısını göstermeye devam eder; Ctrl+C uygulamayı durdurur. Birden fazla simülatör açıksa cihaz kimliğini son argüman olarak verebilirsiniz.

Derleme zaten tamamlandıysa mevcut çıktıyı kullanın. Bu yöntem Flutter derleyicisini başlatmadan hazır paketi açar; Mac'in geçici klasöründe ikinci bir `app.dill` dosyası oluşturulmaz:

```sh
bash tool/run_ios.sh --no-build
```

Kaynak kodu değiştikten sonra güncel bir derleme için `--no-build` olmadan çalıştırın. Testlerde metadata keşif hatalarını önlemek için aşağıdaki açık dosya listesini kullanın.

Hot reload ile geliştirmek için:

```sh
bash tool/run_ios.sh --hot
```

Bu seçenek temizlenen uygulama paketini `flutter run` üzerinden başlatır ve aynı terminalde hata ayıklama bağlantısını kurar. Bağlantı kurulduktan sonra `r` hot reload, `R` hot restart yapar. Ayrı bir `flutter attach` komutu gerekmez. Hazır derleme için `bash tool/run_ios.sh --no-build --hot` kullanılabilir. Büyük derleyici çıktısı `--output-dill` ile `.local-assistant/flutter-hot/app.dill` dosyasına yönlendirilir. Küçük sistem geçici dosyaları Mac'in yerel geçici klasöründe kalır; exFAT diskteki klasör silme hatalarından kaçınmak için `TMPDIR` harici diske yönlendirilmez. Xcode, simülatör ve SDK kendi verilerini Mac'te tutmaya devam edebilir.

## Mimari

```text
lib/
  app/                       # MaterialApp, GoRouter, merkezi temalar
  core/
    constants/               # App Group, widget kind, seviyeler
    errors/                  # Kullanıcıya gösterilebilir hatalar
    extensions/              # Takvim günü ve tarih anahtarı
    services/                # Platform servislerinin Riverpod DI tanımları
    widgets/                 # Sayfa, kart, işlem hatası bileşenleri
  features/
    words/
      domain/                # Word, repository arayüzü, DailyWord
      data/                  # JSON repository
      presentation/          # Arama, filtre, detay
    learning/
      domain/                # Öğrenme durumu, repository arayüzü, streak
      data/                  # SQLite repository / schema v1
      presentation/          # AsyncNotifier, repository DI, seri yazma işlemleri
    home/presentation/
    onboarding/presentation/
    progress/presentation/
    settings/presentation/
    practice/
      domain/                # Kart turu, test soruları ve tekrar sonuçları
      presentation/          # Riverpod kontrolcüsü, kaydırma ve test ekranı
    notifications/data/      # iOS yerel bildirimleri
    widget/
      data/                  # home_widget / atomik JSON paylaşımı
      presentation/          # Widget kurulum rehberi
assets/data/words.json        # Tek kaynak kelime kataloğu
ios/WordlyWidget/             # SwiftUI, TimelineProvider, Swift seçim algoritması
```

Özellikler gerektirdikleri katmanlara sahiptir; yalnızca görünüm sunan özellikler için boş data/domain dosyaları oluşturulmadı. Domain katmanında Flutter/Riverpod/SQLite bağımlılığı yoktur. Repository'ler provider üzerinden değiştirilebilir. SQLite favorileri, ilk öğrenme tarihini, onboarding ve ayarları kalıcı saklar. Kelimeler JSON asset'ten yüklenir ve provider tarafından önbelleğe alınır. Yazma işlemleri sıralanır; aynı kelime tekrar öğrenilirse ilk tarih korunur.

## Davranış

- Üç onboarding adımı, A1–C1 seviye seçimi; sonuç kalıcıdır.
- Günün kelimesi, IPA telaffuz, Türkçe karşılık, iki dilde örnek cümle, favori ve öğrenildi işlemleri.
- İngilizce/Türkçe arama; seviye, kategori, favori ve öğrenilen filtreleri; kelime detay ekranı.
- Öğrenilen toplamı, son yedi gün, seviye başına ilerleme ve streak. Streak uygulamayı açmakla değil, yeni bir kelimeyi öğrendim olarak işaretlemekle artar; aynı gün birden fazla kelime bir gün sayılır. Bugün henüz öğrenilmediyse dünkü seri korunur.
- Sistem/açık/koyu tema, Türkçe/İngilizce arayüz, bildirim saati ve widget rehberi.
- Yükleme, veri yükleme hatası ve tekrar dene ekranı; işlem hataları SnackBar, platform eşitleme hataları banner ile gösterilir.
- Widget deep link: `wordly:///word/a1-000`. Üç eğik çizgi bilinçlidir: host boş, GoRouter yolu `/word/a1-000` olur. İlk açılışta onboarding tamamlanana kadar hedef rota korunur.

## Bugün ekranı tasarımı

Kullanıcının görsel referansına uygun mor/lavanta tasarım; yerel küre ve kitap illüstrasyonları, güncel tarih, dinamik kelime kartı, favori/öğrenme işlemleri ve dört istatistik içerir. Renkler `HomePalette` üzerinden yönetilir. Alt menü sabit kalır. iOS hoparlör düğmesi AVSpeechSynthesizer ile İngilizce telaffuzu oynatır. Ekran dar cihazlarda ve büyük yazı boyutunda kaydırılarak kullanılabilir.

Görsel dosyaları ve üretim istemleri [ana ekran](docs/home-design.md), [açılış ekranı](docs/design/splash-prompts.md) ve [kelime sorgulama](docs/word-query-design.md) tasarım notlarında yer alır. Yeni PNG'ler ve yerel ses kanalı için `bash tool/run_ios.sh` ile tam derleme yapın.

## İçerik kaynakları

Kelime kataloğu ve uygulamadaki görseller hazırlanırken yapay zekâ araçlarından yararlanıldı. Bazı görsellerin üretim istemleri ve kullanılan referanslar yukarıdaki tasarım notlarında belgelenmiştir. Uygulamadaki Old Standard TT yazı tipi [SIL Open Font License 1.1](fonts/OFL.txt) ile dağıtılır.

## JSON kelime dosyası

`assets/data/words.json`, boş olmayan bir JSON listesi olmalıdır. Hem `english / turkish / translation` hem de `word / meaning / exampleTranslation` alan adları desteklenir. `id`, metin veya tam sayı olabilir; uygulama ve widget sayısal ID'yi aynı metin değerine dönüştürür. `id`, İngilizce kelime, Türkçe anlam ve `level` zorunludur. ID'ler benzersiz, seviye A1–C1 arasında olmalıdır. `pronunciation`, `example` ve çevirisi boş olabilir; eksik kategori `General` (Genel) olarak gösterilir.

[Katalog üretim betiği](scripts/generate_words.py) yerel bir `scripts/english_turkish.csv` dosyasından içe aktarım yapabilir. Uygulamayı çalıştırmak için bu CSV'ye ihtiyaç yoktur.

Geçersiz kayıtta kayıt sırası ve alan adı hata ekranında gösterilir. Başlangıç veri provider'larında otomatik yeniden deneme kapalıdır; kullanıcı **Tekrar dene** ile yeniden yükler. JSON yüklemesinin zaman aşımı 10 saniyedir. Asset dosyasını değiştirdikten sonra hot restart gerekir. Widget bundle'ının da yeni dosyayı alması için tam derleme yapın: `bash tool/run_ios.sh` (`--no-build` kullanmayın). ID değişirse önceki favori/öğrenme kayıtlarının eski ID'ye bağlı kaldığını unutmayın.

Günlük seçim ve pratik regresyon testleri, üretim kataloğu genişlerken sabit kalmak için `test/fixtures/seed_words.json` içindeki 30 kelimelik test verisini kullanır. Ayrı import testleri gerçek üretim dosyasının tamamını da doğrular.

## Kelime pratiği

Kelimeler sayfasındaki **Kelime pratiği** kartı, mevcut arama ve filtrelere uyan kelimelerle bir tur açar. Karta dokununca Türkçe anlamı görünür. **Sağa kaydırma: öğrendim; sola kaydırma: tekrar etmeliyim.** Aynı işlemler erişilebilir butonlarla da yapılabilir.

Tur sonunda iki kelime listesi gösterilir. **Öğrenemediklerimi tekrar et** butonu, tekrar listesini Türkçe anlam seçmeli teste dönüştürür. Seçenekler tam katalogdan, mümkün olduğunda aynı seviyeden seçilir; doğru anlam yalnızca bir kez yer alır ve seçenekler soru boyunca sabit kalır. Cevap sonrası doğru seçenek yeşil, yanlış seçim kırmızı gösterilir. Kullanıcı açıklamayı gördükten sonra sonraki soruya geçer. Test sonunda **Yanlışları tekrar et**, yalnızca son turda yanlış cevaplanan kelimeleri sorar.

Öğrendim olarak işaretlenen ve doğru cevaplanan kelimeler mevcut SQLite öğrenme kayıtlarına eklenir. Önceden öğrenilen bir kelimeyi bu turda tekrar listesine almak geçmiş öğrenme kaydını silmez. Turun kart/test durumu ekran açık kaldığı sürece korunur; ekrandan çıkıp yeni tur açınca sıfırlanır. Kaydetme başarısız olursa kelime atlanmaz ve tekrar denenebilir. Ekranlar dar telefonlarda ve büyük yazı boyutunda test edilmiştir.

## Günlük seçim ve widget

Her iki platformda aynı sözleşme uygulanır: seçili seviyedeki kelimeleri değişmez ASCII `id` alanına göre sırala, cihazın yerel Gregoryen takvim gününün 2024-01-01 tarihine uzaklığını hesapla, pozitif modulo ile kelimeyi seç. Gün uzaklığı UTC'de aynı yıl/ay/gün bileşenlerinden hesaplandığından yaz saati değişimi günleri kaydırmaz. App Group içine katalog + seviye + sürüm tek JSON değeri olarak yazılır.

Swift extension 14 günlük timeline üretir. Her entry yerel takvimle hesaplanan gece yarısına tarihlenir; iOS'tan 13. gün yeni timeline istenir. Extension sonraki timeline'ı kendi başına üretebilir; Flutter sürecinin arka planda çalışmasına ihtiyaç yoktur. Katalog uygulama bundle'ı yerine extension bundle'ına da aynı JSON kaynağından eklenmiştir; henüz paylaşım yoksa A1 yedeği kullanılır. App Group doğru kurulmadan seviye paylaşımı sağlanamaz.

**iOS güncelleme saatini yönetir; tam 00:00 garantisi yoktur.** Geçmişe/saat dilimine geçişte yeni timeline isteğini sistem yönetir. App ön plana geldiğinde widget eşitlemesi ve bildirim saat dilimi yenilenir; açık uygulamada gece yarısı ekran yenilenir. Ayrıntılar: [Apple WidgetKit güncellemeleri](https://developer.apple.com/documentation/widgetkit/keeping-a-widget-up-to-date), [home_widget](https://pub.dev/packages/home_widget).

Bildirim kullanıcının seçtiği saatte günlük tekrarlanan, günün kelimesine davet eden bir hatırlatmadır; bildirimin içinde kelime gösterilmez. Böylece iOS bekleyen bildirim sınırına bağlı sınırlı gün listesi gerektirmez. İzin onboarding sırasında istenmez; kullanıcı hatırlatıcıyı açınca istenir. İzin reddedilirse açık durumu kaydedilmez. Saat dilimi cihazdan `flutter_timezone` ile alınır; `timezone` ile tarih hesaplanır. Bildirime dokununca Home açılır. Yerel bildirimler ve widget bu sürümde iOS içindir; diğer platformlar doğrulanmadı.

Mevcut katalog 1000 kelimedir (A1: 100, A2: 200, B1: 300, B2: 250, C1: 150). Döngü tamamlandığında kelimeler tekrar eder. ID'leri değiştirmeyin; yeni içerik eklendiğinde seviyedeki kelime sayısı değiştiğinden günlük seçim de değişebilir. Uygulama ve extension aynı katalog sürümüne sahip olmalıdır.

## Doğrulama

```sh
flutter analyze
flutter test test/daily_word_test.dart test/widget_test.dart test/platform_services_test.dart test/practice_test.dart test/catalog_import_test.dart test/home_design_test.dart --reporter expanded
sh tool/test_widget.sh
flutter build ios --simulator --debug
```

Testler ortak seçim fixture'ları, artık gün, yaz saati tarihleri, epoch öncesi tarihler, seviye döngüleri, bozuk asset, streak, eşzamanlı favori işlemleri, idempotent öğrenme, onboarding, ana ekran, arama, detay deep link'i ve İngilizce/koyu tema akışlarını kapsar. Platform testleri App Group payload sırasını, bildirim izin reddini ve yerel saatte tekrarlama/iptal davranışını da kapsar. Swift CLI testi dört saat diliminde 420 ortak fixture kontrolü yapar. Fiziksel iPhone'da App Group provisioning, kilit ekranı timeline ve bildirim teslimi ayrıca [kontrol listesinden](docs/ios-setup.md) doğrulanmalıdır.

## Yerel AI sohbeti

Alt menünün ortasındaki animasyonlu **Sohbet** düğmesi, bilgisayarınızda çalışan yerel İngilizce asistanını açar. Ollama kurulumundan sonra `bash tool/run_assistant.sh` ile başlatın. Telefonda denemek için `--lan` ekleyin ve sohbet ayarlarına bilgisayarınızın yerel IP adresini girin. Kurulum, model seçenekleri ve bağlantı ayrıntıları: [yerel asistan rehberi](docs/local-assistant.md).

Sohbetler cihazda SQLite ile hesaba bağlı saklanır. Önceki konuşmalar sohbet ekranının alt bölümünde listelenir; yeniden açılıp devam edilebilir. Yeni sohbet açmak geçmişi silmez.
