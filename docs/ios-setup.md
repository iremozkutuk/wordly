# iOS / Xcode kurulumu

## Apple hesabı ve imzalama

iOS Simulator için Apple Developer takımı seçmeniz gerekmez. Aşağıdaki imzalama ve App Groups ayarları fiziksel cihaz içindir. Kendi takımınızı Xcode'da seçtiğinizde `project.pbxproj` dosyasına yazılan `DEVELOPMENT_TEAM` değerini paylaşmadan önce değişikliklerinizi gözden geçirin.

1. `flutter pub get` çalıştırın; `ios` içinde `pod install` yapın. Xcode'da **ios/Runner.xcworkspace** dosyasını açın (xcodeproj değil).
2. Runner → Signing & Capabilities: kendi Apple Developer takımınızı seçin. Bundle ID'yi hesabınıza ait benzersiz bir değer yapın, örneğin `com.sirketiniz.wordly`.
3. WordlyWidget target'ında aynı takımı seçin. Widget Bundle ID ana uygulamanın alt kimliği olmalıdır: `com.sirketiniz.wordly.WordlyWidget`. RunnerTests ID'sini de kendi prefix'inize göre değiştirin.
4. **Runner ve WordlyWidget** için Signing & Capabilities → + Capability → App Groups. Apple Developer hesabında oluşturduğunuz **aynı** grubu ikisinde de seçin, örneğin `group.com.sirketiniz.wordly`. App Groups provisioning desteği olan bir Apple Developer üyeliği gerekir. Xcode'un profilleri yenilemesine izin verin.
5. Şu dört dosyada App Group değerini aynı olacak şekilde güncelleyin:
   - `lib/core/constants/app_constants.dart`
   - `ios/WordlyWidget/WordCatalog.swift`
   - `ios/Runner/Runner.entitlements`
   - `ios/WordlyWidget/WordlyWidget.entitlements`
6. İki target'ın Deployment Target değerini **16.0 veya üstünde** tutun. Build Settings → Code Signing Entitlements dosyaları projede bağlıdır. Runner → Build Phases altında **Embed App Extensions → WordlyWidget.appex** ve target dependency hazırdır. İkinci bir Widget Extension eklemeyin.
7. Widget target'ının Copy Bundle Resources listesinde **words.json** bulunduğunu doğrulayın. Dosya referansı `assets/data/words.json` kaynağına gider; ayrı katalog düzenlemeyin.
8. App ve widget için sürüm/build numaralarını birlikte artırın (`pubspec.yaml` ve `WordlyWidget/Info.plist`). Gerçek cihazda Developer Mode'u etkinleştirip uygulamayı çalıştırın.

Bildirim delegate'i AppDelegate'e eklendi; sistem izin diyaloğu hatırlatıcı açıldığında çıkar. Yerel bildirim ve yerel WidgetKit timeline için Push Notifications, Background Fetch veya Background Modes açılması gerekmez. URL scheme **wordly** ve `FlutterDeepLinkingEnabled` Info.plist'te hazırdır. HomeWidget'in ayrıca click stream'i dinlenmez; deep link'i Flutter/GoRouter işler.

## Fiziksel cihaz doğrulaması

- Temiz kurulumda üç onboarding adımını tamamlayın; A1 dışında bir seviye seçin.
- Favori ve öğrenildi durumunu değiştirin. Uygulamayı kapatıp açınca durumlar, tema ve seviye korunmalıdır.
- Ayarlar → Widget rehberi adımlarını izleyerek kilit ekranındaki saat altına dikdörtgen Wordly widget'ını ekleyin. Wordly görünmüyorsa uygulamayı en az bir kez açın ve doğru extension'ın kurulu olduğunu kontrol edin.
- Home kelimesi ve widget kelimesi aynı olmalıdır. Seviye değiştirince yeni timeline istenir; iOS kısa bir gecikme uygulayabilir.
- Widget'a hem uygulama açıkken hem uygulama kapalıyken dokunun: gösterilen kelimenin detayına gitmelidir. İlk kurulum deep link'i önce onboarding'i, tamamlandıktan sonra hedef kelimeyi açmalıdır.
- Uygulamayı kapatın ve gerçek gece yarısı geçişinde widget'ı kontrol edin. Timeline Flutter çalışmadan devam etmelidir. Sadece cihaz saatini ileri almak WidgetKit cache davranışı nedeniyle güvenilir bir zamanlama testi değildir.
- Bildirim iznini reddedin: anahtar açık olarak kaydedilmemeli, açıklama görünmelidir. iPhone Ayarlar → Wordly → Bildirimler üzerinden izin verip yeniden açın.
- Bildirim saatini birkaç dakika sonrasına ayarlayın, telefonu kilitleyin. Bildirimin teslimini ve bildirime dokununca Home açılmasını kontrol edin. Focus / Scheduled Summary teslim zamanını etkileyebilir.
- Sistem ve manuel açık/koyu temayı, büyük metin boyutunu, Türkçe/İngilizce arayüzü ve internet kapalı kullanımını kontrol edin.
- iOS takvim/saat dilimi değişiminden sonra uygulamayı ön plana getirin; günlük kelime ve bildirim saati yeniden yerel zamana göre hesaplanmalıdır.

Simülatörde deep link kontrolü:

```sh
xcrun simctl openurl booted 'wordly:///word/c1-024'
```

## Harici disk derleme sorunu

macOS exFAT diskte `._*.dart` / `._*.xcconfig` dosyaları oluşturabilir. Bunlar metin dosyası değildir; Flutter bunları test veya CocoaPods kaynakları gibi okuyup UTF-8 hatası verebilir. `.gitignore` bu dosyaların kaynak kontrolüne alınmasını engeller, araçların keşfini engellemez. Test dosyalarını açıkça belirtin; Simülatörde harici diskteki asıl projeyi `bash tool/run_ios.sh` ile çalıştırın. Betik derleme sonrası paketteki metadata dosyalarını siler ve temizlenmiş paketi yeniden derlemeden kurar. Derleme tamamlanıp yalnızca kurulum hatası oluştuysa `bash tool/run_ios.sh --no-build` kullanın.

## Kaynaklar

- [Apple: WidgetKit güncellemeleri ve timeline bütçesi](https://developer.apple.com/documentation/widgetkit/keeping-a-widget-up-to-date)
- [Apple: Widget extension oluşturma](https://developer.apple.com/documentation/widgetkit/creating-a-widget-extension)
- [home_widget](https://pub.dev/packages/home_widget)
- [flutter_local_notifications](https://pub.dev/packages/flutter_local_notifications/versions/19.5.0)
