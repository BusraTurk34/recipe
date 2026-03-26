# 🍽️ Tarif — Yemek Tarifleri Uygulaması

<p align="center">
  <img src="https://img.shields.io/badge/Flutter-3.x-02569B?logo=flutter&logoColor=white" alt="Flutter"/>
  <img src="https://img.shields.io/badge/Dart-3.x-0175C2?logo=dart&logoColor=white" alt="Dart"/>
  <img src="https://img.shields.io/badge/Supabase-Backend-3ECF8E?logo=supabase&logoColor=white" alt="Supabase"/>
  <img src="https://img.shields.io/badge/Riverpod-State_Management-1E88E5" alt="Riverpod"/>
  <img src="https://img.shields.io/badge/Platform-Android%20%7C%20iOS%20%7C%20Web-blue" alt="Platform"/>
</p>

<p align="center">
  <b>Lezzetli tarifleri keşfedin, kaydedin ve paylaşın!</b><br/>
  Flutter & Supabase ile geliştirilmiş modern, şık ve kullanıcı dostu bir yemek tarifleri uygulaması.
</p>

---

## 📋 İçindekiler

- [✨ Özellikler](#-özellikler)
- [🛠️ Teknoloji Yığını](#️-teknoloji-yığını)
- [📁 Proje Yapısı](#-proje-yapısı)
- [🚀 Kurulum](#-kurulum)
- [⚙️ Yapılandırma](#️-yapılandırma)
- [▶️ Çalıştırma](#️-çalıştırma)
- [📸 Ekran Görüntüleri](#-ekran-görüntüleri)
- [🤝 Katkıda Bulunma](#-katkıda-bulunma)
- [📄 Lisans](#-lisans)

---

## ✨ Özellikler

### 👤 Kullanıcı Tarafı
- 🔐 **Kimlik Doğrulama** — Kayıt olma, giriş yapma ve güvenli oturum yönetimi
- 🏠 **Ana Sayfa** — Kategorilere göre filtrelenebilen tarif listesi
- 📖 **Tarif Detayı** — Malzemeler, hazırlama adımları ve besin değerleri
- ⭐ **Puanlama Sistemi** — Tarifleri değerlendirme ve yorum yapma
- 🔍 **Arama & Filtreleme** — İstenilen tarifi kolayca bulma
- 📱 **Responsive Tasarım** — Mobil, tablet ve web uyumlu arayüz

### 🛡️ Admin Paneli
- 📊 **Dashboard** — Genel istatistikler ve yönetim paneli
- ➕ **Tarif Ekleme/Düzenleme** — Yeni tarif oluşturma ve mevcut tarifleri güncelleme
- 🗂️ **Kategori Yönetimi** — Tarif kategorilerini düzenleme
- 👥 **Kullanıcı Yönetimi** — Kullanıcı rollerini ve erişim izinlerini yönetme

---

## 🛠️ Teknoloji Yığını

| Teknoloji | Açıklama |
|---|---|
| **Flutter** | Cross-platform UI framework |
| **Dart** | Programlama dili |
| **Supabase** | Backend-as-a-Service (Veritabanı, Auth, Storage) |
| **Riverpod** | State management çözümü |
| **GoRouter** | Deklaratif routing / navigasyon |
| **Google Fonts** | Modern tipografi |
| **Cached Network Image** | Performanslı resim yükleme ve önbellekleme |

---

## 📁 Proje Yapısı

```
lib/
├── main.dart                     # Uygulama giriş noktası
├── app.dart                      # MaterialApp yapılandırması
├── core/
│   ├── constants.dart            # Supabase URL & API key sabitleri
│   ├── router.dart               # GoRouter navigasyon yapılandırması
│   └── theme.dart                # Uygulama teması ve renk paleti
├── models/
│   ├── recipe.dart               # Tarif veri modeli
│   ├── category.dart             # Kategori veri modeli
│   ├── rating.dart               # Puanlama veri modeli
│   └── profile.dart              # Kullanıcı profili veri modeli
├── services/
│   └── supabase_service.dart     # Supabase API servisleri
├── providers/
│   ├── auth_provider.dart        # Kimlik doğrulama state yönetimi
│   ├── recipe_provider.dart      # Tarif state yönetimi
│   ├── category_provider.dart    # Kategori state yönetimi
│   └── rating_provider.dart      # Puanlama state yönetimi
├── mobile/
│   ├── screens/
│   │   ├── home_screen.dart      # Ana sayfa
│   │   ├── login_screen.dart     # Giriş ekranı
│   │   ├── register_screen.dart  # Kayıt ekranı
│   │   └── recipe_detail_screen.dart  # Tarif detay ekranı
│   └── widgets/
│       └── recipe_card.dart      # Tarif kartı widget'ı
└── admin/
    └── screens/
        ├── admin_dashboard.dart  # Admin paneli ana sayfa
        └── recipe_form_screen.dart  # Tarif ekleme/düzenleme formu

supabase/
├── database_schema.sql           # Veritabanı şeması (tablolar, RLS, tetikleyiciler)
└── sample_recipes.sql            # Örnek tarif verileri
```

---

## 🚀 Kurulum

### Gereksinimler

- [Flutter SDK](https://docs.flutter.dev/get-started/install) (3.x veya üzeri)
- [Dart SDK](https://dart.dev/get-dart) (3.x veya üzeri)
- [Supabase](https://supabase.com/) hesabı (ücretsiz)
- Git

### Adımlar

```bash
# 1. Depoyu klonlayın
git clone https://github.com/BusraTurk34/recipe.git
cd recipe

# 2. Bağımlılıkları yükleyin
flutter pub get

# 3. Supabase yapılandırmasını güncelleyin (aşağıya bakın)

# 4. Uygulamayı çalıştırın
flutter run
```

---

## ⚙️ Yapılandırma

### Supabase Kurulumu

1. [Supabase](https://supabase.com/) üzerinde yeni bir proje oluşturun
2. `supabase/database_schema.sql` dosyasındaki SQL sorgularını Supabase SQL Editor'de çalıştırın
3. (İsteğe bağlı) `supabase/sample_recipes.sql` dosyasını çalıştırarak örnek tarifleri ekleyin
4. `lib/core/constants.dart` dosyasını kendi Supabase bilgilerinizle güncelleyin:

```dart
class AppConstants {
  static const String supabaseUrl = 'YOUR_SUPABASE_URL';
  static const String supabaseAnonKey = 'YOUR_SUPABASE_ANON_KEY';
}
```

> ⚠️ **Önemli:** Supabase anahtarlarınızı asla herkese açık bir depoda paylaşmayın. Gerekirse `.env` dosyası kullanın.

---

## ▶️ Çalıştırma

```bash
# Android
flutter run -d android

# iOS
flutter run -d ios

# Web
flutter run -d chrome

# Tüm cihazları listele
flutter devices
```

---

## 📸 Ekran Görüntüleri

> 🚧 Ekran görüntüleri yakında eklenecektir.

---

## 🤝 Katkıda Bulunma

Katkılarınız projeyi daha iyi hale getirir! 🎉

1. Bu depoyu **fork** edin
2. Yeni bir **branch** oluşturun (`git checkout -b feature/yeni-ozellik`)
3. Değişikliklerinizi **commit** edin (`git commit -m 'Yeni özellik eklendi'`)
4. Branch'inizi **push** edin (`git push origin feature/yeni-ozellik`)
5. Bir **Pull Request** açın

---

## 📄 Lisans

Bu proje [MIT Lisansı](LICENSE) altında lisanslanmıştır.

---

<p align="center">
  💜 <b>Büşra Türk</b> tarafından geliştirilmiştir
</p>
