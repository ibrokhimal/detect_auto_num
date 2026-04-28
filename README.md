# Avtomobil raqamini aniqlash (Flutter + ML Kit)

Kamera oqimidan O'zbekiston avtomobil raqamlarini real vaqtda aniqlovchi Flutter ilovasi. Google ML Kit'ning **Text Recognition** modulidan foydalanadi.

## O'rnatish

```bash
flutter create plate_detector
cd plate_detector
# pubspec.yaml va lib/ ichidagi fayllarni almashtiring
flutter pub get
```

## Platforma sozlamalari

### Android — `android/app/build.gradle`

```gradle
android {
    defaultConfig {
        minSdkVersion 21      // ML Kit uchun majburiy
        targetSdkVersion 34
    }
}
```

### Android — `android/app/src/main/AndroidManifest.xml`
`<application>` tegi ichiga qo'shing:

```xml
<uses-permission android:name="android.permission.CAMERA" />
<uses-feature android:name="android.hardware.camera" />
```

`<application>` tegi ichiga (model avtomatik yuklab olinishi uchun):

```xml
<meta-data
    android:name="com.google.mlkit.vision.DEPENDENCIES"
    android:value="ocr" />
```

### iOS — `ios/Runner/Info.plist`

```xml
<key>NSCameraUsageDescription</key>
<string>Avtomobil raqamlarini aniqlash uchun kamera kerak</string>
<key>io.flutter.embedded_views_preview</key>
<true/>
```

`ios/Podfile` ichida minimal versiyani 15.5 ga qo'ying:

```ruby
platform :ios, '15.5'
```

## Ishga tushirish

```bash
flutter run
```

## Qanday ishlaydi

1. `camera` paketi orqali kameradan kadr-oqim olinadi (`startImageStream`).
2. Har bir kadr `InputImage`'ga aylantirilib, ML Kit `TextRecognizer`'ga uzatiladi.
3. Aniqlangan matn `PlateValidator` regex'lari orqali O'zbekiston raqamlari formatiga moslashtirib tekshiriladi:
   - Yangi: `01 A 123 BC`
   - Eski: `01 123 ABC`
   - 4-raqamli: `01 1234 AB`
4. Mos kelganlari ekranning pastki panelida ko'rsatiladi. Chip'ni bosib clipboard'ga nusxalash mumkin.

## Ishlash unumdorligini oshirish maslahatlari

- `_isBusy` flagi parallel ishlovni cheklab, FPS'ni stabil ushlaydi.
- `ResolutionPreset.medium` ga o'tkazsangiz tezlashadi (lekin uzoq raqamlarni o'qish kamayadi).
- Faqat ramka ichidagi sohani kesib (`crop`) ML Kit'ga uzatish — eng yaxshi natija beradi. Buni `image` paketi yordamida qilish mumkin.
- ML Kit modeli birinchi ishga tushganda yuklab olinadi — internet kerak (faqat 1-marta).

## Aniqlik past bo'lsa

- Yorug'lik yetarli bo'lsin
- Telefonni raqamga **parallel** ushlang (egri burchak xato beradi)
- 50 sm – 2 m masofadan eng yaxshi ishlaydi
- Iflos yoki shikastlangan raqamlar uchun tasvir oldindan ishlovi (kontrast oshirish) kerak bo'lishi mumkin
