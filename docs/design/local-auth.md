# Wordly: koşudan zorunlu yerel girişe

5,8 saniyelik splash: kız koşar; kelimeler arkasından yetişip çevresini sarar; neon bir platform üzerinde onu yukarı taşır. Son poz ve koordinatlar giriş ekranındaki `ArrivalStage` ile paylaşılır. Login formu son 0,7 saniyede görünür; görseller aynı konumda birleşir. Hareket azaltma ayarında doğrudan giriş ekranı görünür. 3D hissi sprite döngüsü, şeffaf karakter görseli ve Canvas efektleriyle sağlanır; iskeletli bir 3D model değildir.

Kullanıcının seçimiyle hesap internet gerektirmeden yalnızca bu cihazda çalışır. Tek yerel hesap, mevcut `wordly.db` içindeki kelime ilerlemesini korur; ikinci hesap mevcut hesabın üzerine yazamaz. E-posta bir hesap tanımlayıcısıdır, doğrulama veya sıfırlama e-postası gönderilmez. Oturum yalnızca bellektedir; her soğuk açılışta giriş gerekir. Arka plandan dönüşte oturum korunur; Ayarlar'daki Çıkış yap oturumu kapatır.

`StartupGate`, onboarding ve tüm uygulama rotalarından önce `authControllerProvider` durumunu doğrular. Bildirim/widget deep link hedefleri korunur, parola doğrulandıktan sonra hedef açılır. Bir düğmeye basmak veya onboarding'i tamamlamış olmak giriş yerine geçmez. Saklama hataları giriş izni vermez; yeniden deneme gösterilir. UI kendi başına oturum oluşturamaz.

Hesap kaydı `FlutterSecureStorage` ile iOS Keychain'de bu cihaza özel erişim seçeneğiyle, Android'de platformun şifreli deposunda tutulur. Parola düz metin değildir: 192 bit rastgele salt, PBKDF2-HMAC-SHA256, 600.000 tur, 256 bit doğrulayıcı. KDF ayrı isolate'te çalışır. Başarısız denemelerde kalıcı artan bekleme süresi uygulanır. Kayıt işlemleri seri yürütülür; tek atomik kayıt güncellemesi yapılır.

Kayıtta 128 bit rastgele kurtarma kodu gösterilir. Ham kod saklanmaz; salt'lı SHA256 doğrulayıcısı tutulur. Kullanıcı kodu kaydettiğini onayladıktan sonra giriş açılır. Şifre yenileme doğru hesap ve kod gerektirir, eski parolayı ve eski kurtarma kodunu geçersiz kılar; yeni kod gösterilir. Kopyalama yalnızca kullanıcı Kodu kopyala düğmesine bastığında yapılır. Kurtarma akışı oturumu otomatik açmaz.

Kaynaklar: `lib/features/auth/data/local_auth_repository.dart`, `presentation/auth_controller.dart`, `presentation/login_screen.dart`, `lib/app/splash/arrival_stage.dart`, `cinematic_scene.dart`. Native Keychain erişim grubu `ios/Runner/Runner.entitlements` içinde; Android minimum SDK 23 ve cihaz dışına yedekleme kapalı.

Testler: `test/local_auth_test.dart` parola doğrulama, gerçek üretim KDF maliyeti, salt farkı, kalıcı bekleme, kodla kurtarma/döndürme, eşzamanlı kayıt ve saklama hatalarını doğrular. `test/auth_gate_test.dart` gerçek depo ile zorunlu giriş, korunan deep link, kayıt kodu onayı, çıkış, ilerleme korunması, soğuk açılış, dar ekran/büyük metin/klavye ve splash→login karelerini doğrular. Diğer ekran testleri açıkça oturum açılmış fixture kullanır (`test/auth_fixtures.dart`); üretimde giriş atlama seçeneği yoktur.

Yeni görsel: `assets/images/login_arrival.png`. Yerleşik imagegen ile mevcut koşu karakteri referans alınarak üretildi. Önizleme: `build/wordly-arrival-login.gif`, son giriş karesi: `build/wordly-login-preview.png`.

Paket kaynakları: [cryptography/PBKDF2](https://pub.dev/documentation/cryptography/latest/cryptography/Pbkdf2-class.html), [Flutter Secure Storage](https://pub.dev/packages/flutter_secure_storage).

## Görsel üretim istemi

Use case: stylized-concept. Transparent production character asset for Wordly English learning app. Preserve the SAME friendly female cartoon companion identity, face, big brown eyes, long flowing chestnut hair, violet tracksuit and white lilac sneakers from the reference sprite sheet. ONE isolated FULL BODY pose, facing slightly right, levitating gently with knees loosely bent, arms spread in delighted surprise, smiling and looking down at magical vocabulary lifting her. Complete normal hairstyle. Premium polished 3D animated movie rendering with violet and electric blue rim lights, detailed soft surfaces, bouncy hair. Center whole figure on a square transparent alpha canvas, full body including both feet and hands visible with generous transparent margin. No words, no platform, no typography, no background, no other objects: words and platform will be animated separately in Flutter. Wholesome playful educational app illustration.

Doğrulama sonucu: 68 test geçti, statik analiz temiz. iPhone 14 simülatöründe gerçek Keychain yazma/okuma/silme testi başarılı (build/native-storage-smoke.png). Son derleme yeniden lib/main.dart hedefiyle üretildi ve simülatöre kuruldu. Native giriş ekranı: build/wordly-login-ios.png.
