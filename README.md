# Sınav Koçu AI 🎓

YKS gibi sınavlara hazırlanan öğrenciler için yapay zeka destekli mobil uygulama.

## ✨ Özellikler

### 1. Deneme Girişi ve AI Çözücü
- Deneme sınavı sonuçlarını gir (Doğru/Yanlış/Boş)
- Yanlış yapılan sorular için fotoğraf veya metin yükle
- AI destekli adım adım çözüm al

### 2. YKS Sıralama Tahmini 🆕
- YKS puanı ve OBP girişi
- 2020-2025 yıllarına göre sıralama tahmini
- Simüle edilmiş sıralama bantları ile gerçekçi tahminler

### 3. Pomodoro & Şehir Kurma 🆕
- 25/5 dakikalık Pomodoro zamanlayıcı (özelleştirilebilir)
- Başarılı çalışma sonrası şehir inşa et (Ev, Market, Kasap, Otel)
- AI destekli motivasyon mesajları
- Şehir grid görünümü ile tüm binaları gör

### 4. Çalışma Takvimi 🆕
- Günlük çalışma sürelerini takip et
- Takvim üzerinde toplam çalışma saatlerini gör
- Gün bazlı Pomodoro detayları

### 5. Analiz Paneli
- Tüm denemelerin listesi ve net dökümleri
- En çok yanlış yapılan dersleri gör
- Ders bazlı konu analizleri

### 6. Gelişim Grafikleri
- Netlerin zaman içindeki değişimi
- AI önerileri (örn: "Bu hafta Fonksiyonlar konusuna ağırlık ver")

### 7. Kişiselleştirilmiş Pratik
- En çok yanlış yapılan konulara göre pratik soruları
- AI tarafından oluşturulan özel sorular

## 🛠 Teknoloji Yığını

- **Frontend:** Flutter (Dart)
- **Backend & Database:** Firebase (Firestore, Authentication, Storage)
- **AI:** OpenAI GPT-4 / Gemini API
- **Grafikler:** fl_chart
- **Takvim:** table_calendar
- **State Management:** Provider

## 📁 Proje Yapısı

```
lib/
├── core/
│   ├── constants/
│   │   └── app_constants.dart      # YKS dersleri, soru sayıları
│   ├── models/
│   │   ├── user_model.dart         # Kullanıcı modeli
│   │   ├── exam_result_model.dart  # Deneme sonuç modeli
│   │   ├── incorrect_question_model.dart  # Yanlış soru modeli
│   │   ├── pomodoro_session_model.dart    # Pomodoro seans modeli 🆕
│   │   └── building_model.dart     # Şehir bina modeli 🆕
│   └── services/
│       ├── firebase_service.dart   # Firebase işlemleri
│       ├── ai_service.dart         # AI API çağrıları
│       └── ranking_service.dart    # Sıralama tahmini 🆕
├── features/
│   ├── auth/                       # Giriş/Kayıt
│   ├── exam_entry/                 # Deneme girişi
│   │   └── exam_entry_screen.dart
│   ├── ranking/                    # YKS sıralama tahmini 🆕
│   │   └── yks_ranking_screen.dart
│   ├── pomodoro/                   # Pomodoro & Şehir 🆕
│   │   └── pomodoro_city_screen.dart
│   ├── calendar/                   # Çalışma takvimi 🆕
│   │   └── calendar_screen.dart
│   ├── analytics/                  # Analiz paneli
│   ├── progress_charts/            # Gelişim grafikleri
│   └── practice/                   # Pratik sorular
└── main.dart
```

## 🚀 Kurulum

### 1. Flutter kurulumu
```bash
flutter --version  # Flutter'ın kurulu olduğunu kontrol edin
```

### 2. Bağımlılıkları yükle
```bash
cd Desktop/SinavKocuAI
flutter pub get
```

### 3. Firebase Kurulumu

#### FlutterFire CLI'yi kur:
```bash
dart pub global activate flutterfire_cli
```

#### Firebase projesini yapılandır:
```bash
flutterfire configure
```

Bu komut:
- Firebase Console'dan bir proje seçmenizi ister
- `firebase_options.dart` dosyasını otomatik oluşturur
- iOS ve Android yapılandırmalarını yapar

### 4. Firebase Authentication'ı etkinleştir
1. Firebase Console'a git
2. Authentication > Sign-in method
3. Email/Password'ü etkinleştir

### 5. Firestore Database oluştur
1. Firebase Console > Firestore Database
2. "Create database" tıkla
3. Test mode'da başlat (geliştirme için)

### 6. Firebase Storage oluştur
1. Firebase Console > Storage
2. "Get started" tıkla
3. Test mode'da başlat

## 🎯 Sonraki Adımlar

### Firebase Entegrasyonu
- [ ] Firebase entegrasyonunu tamamla (`main.dart`'ta Firebase.initializeApp)
- [ ] `firebase_options.dart` oluştur (`flutterfire configure`)
- [ ] FirebaseService sınıfını oluştur (CRUD işlemleri)

### AI Entegrasyonu
- [ ] AI Service implementasyonu (OpenAI/Gemini API)
- [ ] Yanlış soru çözüm sistemi
- [ ] Motivasyon mesajları servisi

### Özellik Geliştirme
- [ ] Yanlış soru ekleme ekranı
- [ ] Analiz paneli UI
- [ ] Gelişim grafikleri implementasyonu
- [ ] Pratik soru sistemi
- [ ] Pomodoro-Firebase entegrasyonu
- [ ] Şehir kaydetme/yükleme
- [ ] Takvim-Firebase senkronizasyonu

## 🎮 Yeni Özellikler Hakkında

### YKS Sıralama Tahmini
Simüle edilmiş sıralama bantları kullanarak 2020-2025 yılları için gerçekçi tahminler üretir. OBP bonusu hesaplaması dahildir (OBP × 0.12).

### Pomodoro & Şehir Kurma
Gamification sistemi: Her başarılı Pomodoro seansı sonunda kullanıcı şehrine bina ekler. Şehir grid üzerinde binalar görselleştirilir. AI motivasyon mesajları ile öğrenci motivasyonu arttırılır.

### Çalışma Takvimi
`table_calendar` kütüphanesi ile güçlü bir takvim görünümü. Her günün altında o güne ait toplam çalışma süresi gösterilir. Gün seçince detaylı Pomodoro seansları listelenir.

## 📝 Notlar

- **Model Yapısı:** Tüm modeller `copyWith`, `toJson`, `fromJson` metodlarına sahip
- **Net Hesaplama:** `Doğru - (Yanlış × 0.25)` formülü kullanılıyor
- **YKS Dersleri:** 10 temel ders için hazır şablonlar mevcut
- **Pomodoro Varsayılan:** 25 dakika çalışma, 5 dakika mola (özelleştirilebilir)
- **Şehir Sistemi:** 4 bina türü - Ev 🏠, Market 🏪, Kasap 🥩, Otel 🏨
- **Sıralama Bantları:** 2020-2025 yılları için simüle edilmiş gerçekçi veriler

## 📱 Çalıştırma

```bash
flutter run
```

## 🐛 Hata Ayıklama

Eğer Firebase bağlantı hatası alırsanız:
1. `flutterfire configure` komutunu tekrar çalıştırın
2. `main.dart`'taki Firebase.initializeApp satırını uncomment edin
3. `firebase_options.dart` dosyasının import edildiğinden emin olun

---

**Geliştirici:** Sınav Koçu AI Ekibi  
**Versiyon:** 1.0.0  
**Son Güncelleme:** 17 Kasım 2025
