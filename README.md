# 📅 Alarm App - Flutter + Supabase (Windows Uyumlu Rehber)

Bu proje, zaman yönetimini kolaylaştırmak için geliştirilmiş 5 farklı fonksiyona sahip bir mobil uygulamadır. Flutter kullanılarak geliştirilmiştir ve **Supabase** ile kolayca entegre olabilecek mimariye sahiptir. Proje geliştirme süreci, her aşaması ayrıntılı şekilde açıklanacak şekilde dokümente edilmiştir.

---

## 🔹 Amaç

* Alarm kurma ve yönetme
* Farklı şehirlerin saatlerini görüntüleme
* Kronometre kullanımı
* İlaç hatırlatıcı sistemi
* Pomodoro tekniği ile odaklanma
* (Sonraki aşamada) Supabase ile senkronize veri saklama ve masaüstü otomasyon entegrasyonu

---

## 🚀 Kurulum (Windows)

### 1. Flutter Kurulumu (Windows)

* Flutter SDK indir: [https://docs.flutter.dev/get-started/install/windows](https://docs.flutter.dev/get-started/install/windows)
* ZIP dosyasını `C:\src\flutter` gibi bir konuma çıkar
* Ortam Değişkenlerine `C:\src\flutter\bin` dizinini ekle

### 2. Flutter Doktor

```bash
flutter doctor
```

> Android Studio ve emülatör kuruluysa devam edebilirsin.

### 3. Yeni Proje Oluştur

```bash
flutter create alarm_app
cd alarm_app
code .
```

### 4. Gerekli Dosyaları Oluştur

```
lib\alarm_page.dart
lib\location_saat_page.dart
lib\kronometre_page.dart
lib\ilac_page.dart
lib\pomodoro_page.dart
```

---

## 🔹 `pubspec.yaml` Bağlantıları

```yaml
dependencies:
  flutter:
    sdk: flutter
  http: ^0.13.6
  supabase_flutter: ^2.9.1
```

> `http` paketi: API çağrıları için kullanılır.
> `supabase_flutter`: Supabase ile iletişimi sağlar (ileride kullanılacak).

---

## 🔹 Ana Yapı - `main.dart`

Flutter uygulaması alt menü ile 5 sayfa arasında geçiş yapar.

```dart
// importlar ve MyApp yapısı içeriği - BottomNavigationBar ile 5 sayfa bağlantısı
```

---

## 📅 Sayfa Sayfa Yapı

### 1. `alarm_page.dart`

* TimePicker ile saat seçilir
* Alarm listesi bir liste olarak saklanır
* Switch ile aktif/pasif
* LongPress ile silme işlemi

### 2. `location_saat_page.dart`

* API: `http://worldtimeapi.org/api/timezone/Europe/Istanbul`
* http paketiyle veri çekilir
* Dropdown ile saat dilimi seçilir

### 3. `kronometre_page.dart`

* Timer.periodic ile saniye sayaç
* Start/Stop/Sıfırla butonları

### 4. `ilac_page.dart`

* Kullanıcıdan ilaç adı ve saat alınır
* Liste görünümü ile çoklu ilaç öğesi görüntülenir
* Switch ve Dismissible yapıları kullanılır

### 5. `pomodoro_page.dart`

* 25 dk çalışma, 5 dk mola döngüsü
* Sayaç bittiğinde otomatik mod değiştirir
* Start/Pause ve Sıfırla butonları

---

## ☁️ Supabase Hazırlığı

### Planlanan Tablolar

#### `alarms`

| Alan        | Tip       |
| ----------- | --------- |
| id          | uuid      |
| user\_id    | uuid      |
| time        | time      |
| active      | boolean   |
| created\_at | timestamp |

#### `medications`

| Alan        | Tip       |
| ----------- | --------- |
| id          | uuid      |
| name        | text      |
| time        | time      |
| active      | boolean   |
| created\_at | timestamp |

#### `pomodoro_logs`

| Alan           | Tip       |
| -------------- | --------- |
| id             | uuid      |
| user\_id       | uuid      |
| start\_time    | timestamp |
| end\_time      | timestamp |
| total\_seconds | integer   |

---

## 🚒 Build / Çalıştırma (Windows)

```bash
flutter run              # Debug modda çalıştır
flutter build apk --release   # Yayın APK'si
```

APK dosyası: `build\app\outputs\flutter-apk\app-release.apk`

---

## 📚 Lisans

MIT Lisansı - Açık kaynaklı, ticari kullanıma açıktır.
