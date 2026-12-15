# HydroSen

HydroSen günlük su tüketimini mililitre ve bardak olarak gösterir. Kullanıcı hedefini, bardak boyunu ve animasyonlu termosunu seçebilir. Yazı tipleri uygulamaya dahildir.

## Geliştirme

CI ile aynı Flutter 3.47.9 sürümünü kullanın. Daha yeni SDK sürümlerinde yazı tipi yükleme zamanlaması widget testlerini etkileyebilir.

```sh
flutter pub get
flutter analyze
flutter test
flutter run
```

Web dağıtımı için `flutter build web --release --base-href /hydrosen/` çalıştırın. iOS derlemesi için macOS ve Xcode gerekir. İmzasız doğrulama komutu `flutter build ios --release --no-codesign` şeklindedir.

## Kayıtlar

Yerel takvim günü gece yarısında ve uygulamaya dönüldüğünde kontrol edilir. Önceki günün son işlemi yeni günde geri alınamaz. Su kayıtları cihazdaki SharedPreferences içinde tutulur. Her değişiklik yalnızca ilgili günün listesini günceller. Uygulama açılışında geçmiş bir kez okunur.

Eski `water_entries_v1` listesi korunur. Bir güne ait yeni kayıt varsa boş liste dahil o güne ait eski verinin yerine geçer. Eski uygulamaya dönülürse yeni değişiklikler görünmez.

## Android imzalama

`android/key.properties.example` dosyasını `android/key.properties` olarak kopyalayın. Kendi yayın anahtarınızın bilgilerini girin. `storeFile` mutlak yol veya android klasörüne göre bir yol olabilir. Anahtar dosyasını ve parolaları Git'e eklemeyin.

`flutter build appbundle --release` için imza ayarları zorunludur. Geliştirme sırasında `flutter run` imza ayarları olmadan çalışır. CI geçici bir test sertifikası kullanır.
