# Yönerge kapsamı ve teslim durumu

Bu liste, paylaşılan beş sayfalık mobil uygulama yönergesini kullanıcı isteği doğrultusunda zorunlu ve isteğe bağlı maddeler dahil ele alır. Yönergedeki haftalık eğitim başlıkları, uygulama teslim ölçütlerinden ayrı değerlendirilmiştir.

## Uygulama teslim ölçütleri

| Yönerge maddesi | Uygulama karşılığı | Durum |
|---|---|---|
| Flutter/Dart ile Mini Katalog | Flutter/Dart kaynakları ve Material 3 arayüzü | Hazır; kullanıcı uygulamayı çalıştırdı, son fiyat eşlemesi değişikliği analyzer’dan hatasız geçti |
| Ana sayfa, ürün listesi ve ürün detayı | Keşfet, Katalog, Ürün detayı ekranları | Kaynakta hazır |
| Navigator, route ve route arguments | `/detail` adlı rota, `Navigator.pushNamed`, ürün JSON argümanı, geri dönüşte `Navigator.pop` | Kaynakta hazır |
| GridView ile kart tabanlı ürünler | Katalogta `GridView.builder` ve ürün kartları | Kaynakta hazır |
| JSON modelleme, `fromJson` / `toJson` | `Product` modeli ve yerel örnek JSON | Kaynakta hazır |
| Görsel ve asset yönetimi | Banner URL'si; PNG ürün asset'leri; `Image.asset` ve ağ görseli hata yedeği | Kaynakta hazır |
| Basit arama ve filtreleme | Ürün adı/marka araması ve kategori filtresi | Kaynakta hazır |
| Sepet state simülasyonu | Ekle/çıkar, adet, badge, ara toplam ve demo sipariş | Kaynakta hazır |
| Basit UI teması ve uygun klasör yapısı | Material tema, `models`, `services`, `assets`, `screenshots` | Kaynakta hazır |
| Yönergede zorunlu tutulan ek Flutter paketi olmaması | Yalnızca Flutter SDK; Dart `dart:io` ile HTTP | Sağlandı |
| README: ad, açıklama, Flutter sürümü ve çalıştırma | `README.md` | Sağlandı; hedeflenen sürüm belirtilmiştir |
| Ekran görüntüleri | 5 güncel PNG: Keşfet, WantAPI kataloğu, DummyJSON kataloğu, ürün detayı ve Sepet | Tamamlandı |
| Herkese açık GitHub repository URL'si | [MuratCiftbudak/mini-katalog](https://github.com/MuratCiftbudak/mini-katalog); alakasız `screenshots/hayatımın beyni/` klasörü `.gitignore` ile hariç | Tamamlandı; public depo doğrulandı |

## İsteğe bağlı API'ler

| Kaynak | Kullanımı | Durum |
|---|---|---|
| WantAPI ürünleri | Varsayılan kaynak | Uygulandı |
| WantAPI banner | Ana sayfa banner'ı; ağ hatasında yerel çizim yedeği | Uygulandı |
| Fake Store API | Kaynak seçicisinden seçilebilir | Uygulandı |
| DummyJSON | Kaynak seçicisinden seçilebilir | Uygulandı |
| Çevrimdışı örnek veri | Bağlantı/API hatasında otomatik yedek; ayrıca seçilebilir | Uygulandı |

API çıktıları farklı JSON şekillerinde gelebileceği için servis üst seviye listeyi `products`, `data` veya `items` anahtarlarından okur; ürün modeli yaygın alan adlarını normalize eder. WantAPI fiyatı `$999` gibi metin ve USD olarak döndürür; model artık fiyatı/para birimini ayrıştırır, yanıtta olmayan stok ve puanı 0 diye göstermez. Servis hatada örnek JSON'a döner.

## Eğitim programı başlıklarının projedeki izleri

- Gün 1: Flutter/Dart widget ağacı; `StatelessWidget` ve `StatefulWidget`; Material uygulama başlangıcı.
- Gün 2: Değişkenler, fonksiyonlar, null safety, List/Set/Map; Text, Container, Row/Column, Padding, Expanded, kartlar ve butonlar.
- Gün 3: Named route, `Navigator.pushNamed` / `pop`, route arguments.
- Gün 4: Ürün modeli, JSON dönüştürme, `ListView`, `GridView`, `Image.asset`, arama/filtre.
- Gün 5: Katalog ekranı, detay sayfası, sepet simülasyonu ve tema.

Flutter SDK kurulumunu, Android Studio/VS Code kurulumunu ve başlangıçtaki ayrı “Hello World” ders adımını kaynak kodu içinde otomatik tamamlamak mümkün değildir; bunlar geliştirme ortamı/eğitim aşamalarıdır. Çalıştırma ve ekran yakalama adımları README'de verilmiştir.

## Son teslim durumu

Flutter uygulaması, platform klasörleri ve ekran görüntüleri hazırlandı; public GitHub deposu oluşturuldu ve URL README'ye eklendi.
