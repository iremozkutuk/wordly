# Doğrulama kaydı — 15 Ekim 2026

- Aşama 1, temel mimari ve ana ekran: `flutter analyze` hatasız.
- Aşama 2, onboarding, Words, Progress, Settings ve routing: `flutter analyze` hatasız.
- Aşama 3, bildirimler, WidgetKit ve platform testleri: `flutter analyze` hatasız.
- `flutter test test/daily_word_test.dart test/widget_test.dart test/platform_services_test.dart --reporter expanded`: **12 test geçti**.
- `sh tool/test_widget.sh`: **420 Swift kontrolü geçti**. Dart/Swift aynı fixture dosyasını kullanır; dört saat dilimi ve üç farklı gün içi saati kapsar.
- `flutter build ios --simulator --debug`: **Runner.app ve WordlyWidget.appex başarıyla derlendi**. exFAT AppleDouble metadata sorunu nedeniyle kaynakların temiz yerel geçici kopyasında çalıştırıldı.
- iOS 18.4 iPhone simülatörüne kuruldu ve açıldı; onboarding görsel olarak doğrulandı.
- Gerçek iOS uygulama alanında `wordly.db` ve `settings`, `favorites`, `learned` tabloları oluşturuldu.
- Simülatör App Group preferences içindeki `wordly_catalog_v1` JSON verisinde sürüm 1, A1 seviyesi ve 30 kelime doğrulandı.

Fiziksel cihaz provisioning, kilit ekranına widget ekleme, gerçek gece yarısı güncellemesi ve bildirim teslimi bu ortamda doğrulanmadı. Bunların manuel adımları `ios-setup.md` içindedir. Platform kanalı mock testleri sistemin gerçek teslim davranışını doğrulamaz.
