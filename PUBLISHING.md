# دليل التشغيل والنشر الرسمي لتطبيق «خَاشِعُونَ» على Google Play و App Store

## الطريقة الأسرع: بناء `.ipa` (آيفون) و `.apk` (أندرويد) سحابياً مجاناً عبر GitHub Actions (بدون Xcode)

1. أنشئ مستودعاً (Repository) جديداً على **GitHub**.
2. ارفع مجلد المشروع إلى المستودع:
   ```bash
   git init
   git add .
   git commit -m "Initial Khashi'oon app"
   git branch -M main
   git remote add origin https://github.com/<USERNAME>/<REPO>.git
   git push -u origin main
   ```
3. افتح تبويب **Actions** في GitHub، وانتظر ~5 دقائق حتى يكتمل البناء تلقائياً، ثم نزّل من قسم **Artifacts**:
   - **`Khashioon-iOS-IPA`** ← يحتوي على **`Khashioon-iOS-Unsigned.ipa`** لتثبيته يدوياً على الآيفون عبر **Sideloadly** أو **AltStore** (وصّل الآيفون بالكمبيوتر، اسحب ملف `.ipa` داخل Sideloadly، وسجّل بحساب Apple ID المجاني).
   - **`Khashioon-Android-APK`** ← لتثبيته مباشرة على أي هاتف أندرويد.
   - **`Khashioon-GooglePlay-AAB`** ← جاهز للرفع على Google Play.

---

## 1. تجهيز البيئة على جهازك (مرة واحدة — للبناء المحلي)
1. ثبّت **Flutter SDK** (الإصدار 3.24+): https://docs.flutter.dev/get-started/install/macos
2. لمتجر **App Store (آيفون)**: ثبّت **Xcode** من Mac App Store و **CocoaPods** (`sudo gem install cocoapods`).
3. لمتجر **Google Play (أندرويد)**: ثبّت **Android Studio** وأدوات Android SDK.

## 2. إكمال ملفات المنصتين وتشغيل التطبيق
داخل مجلد المشروع نفّذ الأوامر التالية بالترتيب:

```bash
# 1. توليد ملفات البناء الأصلية لأندرويد وآيفون بمعرّف حزمة رسمي
flutter create . --org com.fathakkir --project-name fathakkir --platforms=android,ios

# 2. تحميل الحزم
flutter pub get

# 3. توليد أيقونات أندرويد وآيفون الرسمية من شعار assets/images/logo.jpg
dart run flutter_launcher_icons

# 4. تشغيل الاختبارات البرمجية للتأكد من دقة العدّ
flutter test

# 5. التشغيل على هاتف حقيقي متصل بالكمبيوتر
flutter run
```

> **ملاحظة:** بعد تشغيل `flutter create .` راجع `android/app/src/main/AndroidManifest.xml` و `ios/Runner/Info.plist` للتأكد من بقاء الإعدادات المخصصة (بدون إذن `INTERNET` وبقيمة `ITSAppUsesNonExemptEncryption = false`).

---

## 3. النشر على Google Play (أندرويد)
1. أنشئ مفتاح التوقيع (Upload Keystore) واضبط `android/key.properties` و `android/app/build.gradle` وفق توثيق Flutter الرسمي.
2. ابنِ حزمة المتجر الرسمية بصيغة **AAB**:
   ```bash
   flutter build appbundle --release
   ```
   ستجد الملف في: `build/app/outputs/bundle/release/app-release.aab`
3. في **Google Play Console**:
   - **Data Safety (أمان البيانات):** اختر «لا، التطبيق لا يجمع أو يشارك أي بيانات للمستخدمين».
   - **رابط سياسة الخصوصية:** انشر ملف `PRIVACY_POLICY.md` على GitHub Pages أو موقعك وضع الرابط.

---

## 4. النشر الرسمي على App Store (آيفون)
1. افتح المشروع في Xcode:
   ```bash
   open ios/Runner.xcworkspace
   ```
2. من تبويب **Signing & Capabilities**:
   - اختر حساب **Apple Developer** الخاص بك.
   - تأكد أن **Bundle Identifier** هو `com.fathakkir.app` (أو المعرّف الذي حجزته في App Store Connect).
3. ابنِ نسخة المتجر:
   ```bash
   flutter build ipa --release
   ```
   ثم ارفع الملف عبر **Xcode Organizer** أو تطبيق **Transporter** إلى **App Store Connect**.
4. في **App Store Connect**:
   - **App Privacy:** اختر **Data Not Collected**.
   - **Export Compliance:** تم ضبط `ITSAppUsesNonExemptEncryption = false` مسبقاً في `Info.plist`.
   - في **App Review Notes**: اكتب للمراجع أن التطبيق يعمل بمستشعر القرب (Proximity Sensor) وأن بالإمكان تجربته مباشرة بتغطية أعلى الشاشة باليد أو بتفعيل «وضع التجربة (محاكاة السجود)» من الإعدادات.
