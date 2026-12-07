# Nova — Mini Katalog

Flutter ve Dart ile hazırlanmış, eğitim amaçlı mobil katalog uygulaması. Ürünleri keşfetme, arama ve kategoriye göre filtreleme, ürün ayrıntılarını inceleme ve sepet durumunu yerel bellekte güncelleme akışlarını içerir. Ödeme ve sipariş işlemleri simülasyondur.

## Flutter ve Dart sürümü

Bu proje Flutter **3.50.0 stable** ve Dart **3.14** hedefiyle hazırlanmıştır. Kurulu sürümü görmek için `flutter --version` komutunu çalıştırın. Sürüm geçmişi: [Flutter 3.50 duyurusu](https://flutter.dev/blog/whats-new-in-flutter-3-50).

## Özellikler

- Ana sayfa, ürün kataloğu, ürün detayı ve sepet ekranları
- `Navigator.pushNamed` / `Navigator.pop` ile sayfa geçişleri ve route arguments ile ürün aktarımı
- `GridView.builder`, `ListView`, Material kartları ve responsive iki sütunlu ürün görünümü
- İsim, marka ve kategori alanlarında arama; kategori filtreleme
- JSON ürün modeli: `fromJson` / `toJson`; uygulama içi yerel JSON örnek verisi
- WantAPI ana kaynağı; seçilebilir Fake Store API ve DummyJSON alternatifleri; fiyat ve döviz ayrıştırma
- Ağ isteği başarısız olduğunda yerel JSON verisine otomatik dönüş
- Ekleme, adet artırma/azaltma ve demo sipariş tamamlama ile sepet state güncellemesi
- Banner ve ürün görselleri; ürün çizimleri projeye dahil yerel PNG asset'leridir
- Harici Flutter paketi kullanılmamıştır; ağ için Dart `dart:io` kullanılır

## Çalıştırma

Gereksinimler: Flutter 3.50.0 stable veya üstü, Dart 3.14 uyumlu SDK, Android Studio, Android Emulator veya fiziksel Android cihaz. iOS için macOS, Xcode ve iOS Simulator gerekir.

Flutter SDK ve Android/iOS runner dosyaları hazırlandı. Proje kökünde platform dosyalarını yeniden üretmeniz gerekirse:

```sh
./tool/bootstrap_platforms.sh
flutter run
```

Komut, standart Android ve iOS runner dosyalarını Flutter SDK ile üretir ve bağımlılıkları alır. İnternet erişimi olan cihaz WantAPI'yi dener; bağlantı sağlanamazsa yerel ürün verisiyle çalışır. İnternet izni Android manifestine eklenmiştir.

## GitHub teslimi

Bu proje yönergesindeki public repository ölçütü için GitHub oturumu gerekir. Oturum açtıktan sonra proje kökünde:

```sh
git init -b main
git add .
git commit -m "Mini katalog uygulamasını ekle"
gh repo create nova-mini-katalog --public --source=. --remote=origin --push
```

`gh auth login` ile GitHub CLI oturumunu açın. Repository oluşturulduktan sonra public URL'yi README'ye ekleyin.

## Ekran görüntüleri

Teslim yönergesi ekran görüntüsü istiyor. `screenshots/` klasöründe güncel 5 emülatör görüntüsü var: Keşfet, WantAPI kataloğu, DummyJSON kataloğu, ürün detayı ve Sepet. `screenshots/hayatımın beyni/` klasörü bu uygulamaya ait değildir; `.gitignore` ile dışarıda tutulur ve proje ZIP’ine eklenmez. Android Emulator'da `./tool/capture_screenshots.sh` kullanılabilir.

## Klasörler

```text
lib/
  main.dart                 Uygulama, ekranlar ve widget'lar
  models/product.dart       Ürün modeli ve JSON dönüştürme
  services/catalog_service.dart  API ve çevrimdışı veri kaynağı
assets/
  data/products.json        Çevrimdışı örnek katalog
  images/                   Yerel ürün görselleri
android/                    Android manifest ve MainActivity
screenshots/                Teslim ekran görüntülerinin yeri
```

## Veri kaynakları

- Banner: [wantapi.com/assets/banner.png](https://wantapi.com/assets/banner.png)
- Varsayılan ürün API'si: [wantapi.com/products.php](https://wantapi.com/products.php)
- İsteğe bağlı test kaynakları: [Fake Store API](https://fakestoreapi.com/products), [DummyJSON](https://dummyjson.com/products)

Bu uç noktalar yalnızca eğitim ve demo içindir; gerçek ödeme veya sipariş altyapısı yoktur.
