# Өдрийн эшлэл (Flutter)

## Ажиллуулах
Төслийн хавтас дотроо:

    flutter create . --project-name odriin_eshlel --platforms=android,ios,web
    flutter pub get
    flutter test
    flutter run              # эсвэл: flutter run -d chrome

`flutter create` нь android/ios/web хавтсыг үүсгэнэ. `test/widget_test.dart` үүсвэл устгаарай.
Chrome дээр сануулга ажиллахгүй, "Зургаар хадгалах" товч харагдахгүй.

## Android тохиргоо (утас/эмулятор дээр ажиллуулахад заавал)

### 1. android/app/build.gradle.kts
Сануулгын сан "core library desugaring" шаарддаг. Файлын `android { ... }` дотор:

    compileOptions {
        isCoreLibraryDesugaringEnabled = true
        // байгаа sourceCompatibility, targetCompatibility мөрүүдийг хэвээр үлдээнэ
    }

Файлын хамгийн доор:

    dependencies {
        coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
    }

(Хэрэв `build.gradle` файлтай бол: `coreLibraryDesugaringEnabled true` ба
`coreLibraryDesugaring 'com.android.tools:desugar_jdk_libs:2.1.4'`.)

### 2. android/app/src/main/AndroidManifest.xml
`<application>`-ийн ӨМНӨ:

    <uses-permission android:name="android.permission.POST_NOTIFICATIONS"/>
    <uses-permission android:name="android.permission.RECEIVE_BOOT_COMPLETED"/>
    <uses-permission android:name="android.permission.WRITE_EXTERNAL_STORAGE" android:maxSdkVersion="29"/>

`<application>` ДОТОР:

    <receiver android:exported="false"
        android:name="com.dexterous.flutterlocalnotifications.ScheduledNotificationReceiver"/>
    <receiver android:exported="false"
        android:name="com.dexterous.flutterlocalnotifications.ScheduledNotificationBootReceiver">
        <intent-filter>
            <action android:name="android.intent.action.BOOT_COMPLETED"/>
            <action android:name="android.intent.action.MY_PACKAGE_REPLACED"/>
        </intent-filter>
    </receiver>

Android 10 дээр зураг хадгалах бол `<application>` тагт
`android:requestLegacyExternalStorage="true"` нэмнэ.

## iOS
ios/Runner/Info.plist-д `NSPhotoLibraryAddUsageDescription` түлхүүр нэмнэ.

## Бүтэц
- lib/data/quotes.dart: эшлэл, өдрийн эшлэл сонгох логик
- lib/services/store.dart: Hive (NoSQL) хадгалалт
- lib/services/reminder.dart: өдрийн сануулга
- lib/screens/: дэлгэцүүд
- test/: нэгж тест

## Гараар шалгах жагсаалт
- [ ] Эшлэл хадгалаад апп-аа хааж нээхэд хэвээр байна
- [ ] Хадгалсан дэлгэцийн шүүлтүүр ажиллана
- [ ] Бичгийн хэмжээ, харанхуй горим солигдоно
- [ ] Сэтгэл санаа сонгоход эшлэл солигдоно
- [ ] Картыг зургаар хадгалж, хуваалцана
- [ ] Сануулгыг 2-3 минутын дараа товлоход мэдэгдэл ирнэ (цаг бага зэрэг хоцорч болно)
