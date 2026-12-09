# Yerel İngilizce sohbet asistanı

Wordly Chat, Flutter → yerel Python servisi → Ollama → bilgisayardaki dil modeli yoluyla çalışır. Harici AI servisi, API anahtarı veya mesaj başına ücret gerekmez. Model ilk kez indirilirken internet gerekir. Sonrasında yerel sohbet için internet bağlantısı gerekmez; telefonda bilgisayara yerel ağ bağlantısı gerekir.

## Mac'te ilk kurulum

1. [Ollama](https://ollama.com/download) uygulamasını kurun ve bir kez açın. macOS gereksinimleri için [resmî dokümantasyona](https://docs.ollama.com/macos) bakın.
2. Proje kökünde çalıştırın:

   ```sh
   bash tool/run_assistant.sh
   ```

Betik Ollama kapalıysa başlatır, `llama3.2:3b` modeli yoksa indirir ve Python servisini 8765 portunda açar. Varsayılan modelin indirmesi yaklaşık 2 GB'tır. Python 3 dışında Python paketi kurulmaz. İlk model yüklenişi sonraki yanıtlardan uzun sürebilir. İşlemci ve bellek yanıt hızını etkiler.

Bu çalışma alanına Ollama'nın bağımsız Mac sürümü `.local-assistant/runtime` altına da kurulabilir. Betik PATH'teki Ollama'yı bulamazsa bu kopyayı, ardından `/Applications/Ollama.app` içindeki komutu kullanır. Projedeki kopya kullanıldığında modeller `.local-assistant/models` altında, harici diskte saklanır. Bu klasörler kaynak kontrolüne dahil edilmez. Bu çalışma alanında yerel kopya mevcutsa ayrıca Ollama uygulamasını kurmak gerekmez.

Daha küçük modeli denemek için:

```sh
WORDLY_MODEL=llama3.2:1b bash tool/run_assistant.sh
```

Bu model yaklaşık 1.3 GB'tır; cevap kalitesi farklı olabilir. [Model seçenekleri](https://ollama.com/library/llama3.2).

Servisin hazır olduğunu doğrulamak için başka bir terminalde:

```sh
curl http://127.0.0.1:8765/health
```

`status: ready` hem Ollama'ya erişilebildiğini hem seçili modelin bulunduğunu belirtir.

## Uygulamadan bağlanma

Alt çubuğun ortasındaki yükseltilmiş **Sohbet** düğmesine dokunun. Sağ üstteki ayarlardan adresi düzenleyin:

- **iOS Simulator / aynı bilgisayardaki masaüstü uygulaması:** `http://127.0.0.1:8765` (varsayılan).
- **Android Emulator:** `http://10.0.2.2:8765` (Android varsayılanı).
- **Fiziksel telefon:** servisi `bash tool/run_assistant.sh --lan` ile başlatın. Telefon ve Mac aynı Wi-Fi ağında olsun. Mac'in Sistem Ayarları → Wi-Fi → Ayrıntılar → TCP/IP bölümündeki IP adresini kullanın; örneğin `http://192.168.1.20:8765`. iOS yerel ağ izni isterse izin verin. Güvenlik duvarı Python bağlantısını engelliyorsa yerel ağ erişimini açın.

Ollama zaten çalışıyorsa Python servisini tek başına da açabilirsiniz:

```sh
python3 tools/local_assistant/server.py --lan
```

Bilgisayar ve servis sohbet boyunca açık kalmalıdır. Ctrl+C Python servisini ve betiğin kendisinin başlattığı Ollama sürecini durdurur. Önceden açık Ollama uygulaması kapatılmaz.

## Sohbet davranışı

- Kullanıcının seçtiği A1–C1 seviyesi modele iletilir.
- İngilizce, kısa ve sohbeti sürdüren cevaplar istenir. Modelin bu kurallara uyması garantili değildir.
- “Cümlelerimi düzelt” seçeneği sunucunun yönergesini değiştirir.
- Son 20 mesaj içinden tam kullanıcı/asistan çiftleri ve son kullanıcı mesajı gönderilir. Modelin bağlam penceresi de geçmişi sınırlayabilir.
- Gönderim sırasında ikinci mesaj ve konuşma değiştirme engellenir. Kullanıcının mesajı modele gönderilmeden önce kaydedilir. Yanıt gelmeden uygulama kapanırsa, yarım kalan mesaj geçmişten açılıp çoğaltılmadan yeniden gönderilebilir. Kayıt hataları ayrıca gösterilir; alınmış bir yanıtın kaydını yeniden denemek modelden tekrar yanıt istemez.
- Sohbetler cihazda `wordly_chat.db` SQLite dosyasına, giriş yapılan hesaba bağlı olarak kaydedilir. Uygulama yeniden başlatılınca veya hesaptan çıkış yapılınca silinmez; yeniden girişte geçmiş listelenir. Yeni sohbet düğmesi boş bir konuşma açar ve önceki sohbetleri korur. Geçmiş listesi sohbet açılış ekranının alt bölümünde, aktif konuşmada ise mesajların altında görünür. Bir kayda dokunarak konuşmaya devam edilebilir; çöp kutusu düğmesi onaydan sonra yalnızca seçili sohbeti siler. Bağlantı ve düzeltme ayarları da cihazda kalıcıdır.
- Gerçek model bağlantısı yokken örnek cevap üretilmez; bağlantı hatası gösterilir.

## Deneme ortamının kapsamı

Servis varsayılan olarak yalnızca localhost'ta dinler. `--lan`, kimlik doğrulamasız geliştirme servisini yerel ağa açar; güvenilir Wi-Fi üzerinde kullanın ve portu internete açmayın. Python konuşma içeriklerini dosyaya veya loga yazmaz. Ollama bağlantısı localhost'a sabitlenmiştir. Bulut model adları kullanmayın.

Android'de kullanıcının girdiği yerel HTTP adreslerine izin vermek için açık metin ağ erişimi etkinleştirilmiştir; iOS'ta yerel ağ açıklaması ve yerel bağlantı izni eklenmiştir. İnternete dağıtılacak bir sürümün ağ ve kimlik doğrulama yapılandırması ayrıca tasarlanmalıdır. Bu prototip Flutter web tarayıcısını desteklemez; servis tarayıcı kökenli istekleri reddeder.

Ollama'nın [yerel sohbet uç noktası](https://docs.ollama.com/api/chat) kullanılır. Model sıfırdan eğitilmez; indirilen model Wordly'nin İngilizce pratiği yönergeleriyle çalışır.

## Doğrulama

```sh
python3 -m unittest discover -s tools/local_assistant -p 'test_*.py' -v
flutter test test/chat_test.dart test/chat_repository_test.dart test/navigation_refactor_test.dart
flutter analyze
```

Python testleri gerçek HTTP sunucusunda doğrulama, hata ve tekrar deneme yanıtlarını kontrol eder; model üretimi testte taklit edilir. Flutter testleri orta düğme yerleşimi, sohbetin açılması, sekme/geçmiş korunması, hata sonrası aynı mesajla yeniden deneme ve küçük ekranda ayar kaydetmeyi doğrular. Canlı model kalitesi için ayrıca yerel kurulumla sohbet edin.

## Sohbet ekranı ve sesle yazma

Wordly AI ekranı açık lavanta zemin, robot portresi, karşılama balonu ve altı konu önerisi içerir. Aynı düzenin koyu tema renkleri de vardır. Üstteki bağlantı durumu Python servisinin `/health` yanıtından alınır; model hazırsa çevrimiçi gösterilir. Durum 30 saniyede bir, uygulama yeniden öne geldiğinde ve mesaj gönderimi tamamlandığında yenilenir.

Mesaj alanındaki + düğmesi yeni sohbet açar; üç nokta bağlantı ve düzeltme ayarlarını açar. Eski konuşmalar sağ üstteki Geçmiş sohbetler düğmesinden açılır; en yeniden eskiye sıralanır. Sohbet seçildiğinde liste kapanır ve konuşmaya devam edilir. Sohbet ekranında sabit geçmiş bölümü gösterilmez. Mikrofon, ilk kullanımda mikrofon ve konuşma tanıma izni ister. Cihaz üzerinde İngilizce konuşma tanıma kullanılır; uygun dil desteği yoksa hata gösterilir. Ses, önce düzenlenebilir taslağa dönüştürülür ve kullanıcı Gönder düğmesine basmadan asistana gönderilmez. Dinleme sekme değiştirildiğinde veya uygulama arka plana geçtiğinde durdurulur. Bu işlevin gerçek ses girişiyle fiziksel cihazda doğrulanması gerekir. iOS üzerinde asistan yanıtlarındaki Dinle düğmesi mevcut İngilizce seslendirme servisini kullanır.

## Kelime anlamı kartları

“Bir kelimenin anlamını sor” önerisi kelime girişini açar. İngilizce kelime veya kısa ifade gönderildiğinde sağda soru balonu; solda robotla birlikte IPA, sözcük türü, Türkçe anlam ve iki çevirili örnek içeren kart gösterilir. Hoparlör yalnızca kelimeyi İngilizce seslendirir. Faydalı/faydalı değil ve yer imi seçimleri sohbetle birlikte yerel veritabanında saklanır; yer imi uygulamanın katalog favorilerinden bağımsızdır.

Python köprüsü bu isteklerde Ollama'nın [JSON şemasıyla yapılandırılmış çıktı](https://docs.ollama.com/capabilities/structured-outputs) desteğini kullanır; eksik kartlar hata sayılır ve yeniden denenebilir. Kelime isteği de kalıcı kaydedildiğinden yarıda kalan istek yeniden açıldığında aynı kart biçiminde denenir. Güncellenmiş Python servisi ve uygulama birlikte çalıştırılmalıdır. Anlamlar yerel model tarafından üretilir; doğrulanmış sözlük verisi değildir.

## Telaffuz pratiği

“Telaffuz çalışalım” kartı robotlu pembe/lavanta dinleme penceresini açar. İlk kullanımda cihazın mikrofon ve konuşma tanıma izinleri istenir. Ses dalgası gerçek mikrofon seviyesiyle hareket eder; hareket azaltma ayarı varsa animasyon durur. Durdurma düğmesi veya cihazın dinlemeyi tamamlaması metin kontrolünü açar. Kullanıcı metni düzeltebilir, İngilizce örneği dinleyebilir, yeniden konuşabilir ya da onaylayarak hece/vurgu alıştırması isteyebilir. Mikrofon kullanılamadığında yazıyla devam edilebilir.

Dinleme kapatıldığında veya uygulama arka plana geçtiğinde mikrofon durdurulur. Konuşma kullanıcı onaylamadan sohbet servisine gönderilmez. Yerel model yalnızca onaylanan metni alır ve metne göre telaffuz ipucu verir; akustik telaffuz puanlaması yapılmaz. Bu ekranın ses girişi gerçek iPhone üzerinde de denenmelidir; widget testlerinde mikrofon taklit edilir.
