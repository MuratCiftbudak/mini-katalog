# Mini Katalog: öğrenme notları

Bu notlar proje yönergesindeki haftalık müfredatın final uygulamasındaki karşılıklarını açıklar.

## Widget ağacı ve state

`MiniKatalogApp` uygulamanın Material temasını ve detay rotasını kurar. `CatalogShell` seçili sekme, kaynak yükleme ve sepet göstergesini yönetir. `HomeScreen` ve `ProductCard` gibi değişmeyen görünüm parçaları `StatelessWidget`; kullanıcı girdisine göre değişen arama/kategori ekranı `StatefulWidget` kullanır.

## Dart veri yapıları ve null safety

`Product` alanları nullable değildir ve constructor'da zorunludur. API alanları değişken olabildiği için `fromJson` girdileri kontrollü biçimde dönüştürülür. Ürünler `List<Product>`, benzersiz kategoriler `Set`, sepet miktarları `Map<String, int>` ile tutulur.

## Gezinme ve argüman aktarımı

Katalog kartı `/detail` isimli rotayı açar ve ürünün `toJson()` çıktısını route arguments olarak taşır. Detay ekranı argümanı `Product.fromJson` ile modele dönüştürür. Geri dönüşte `Navigator.pop` kullanılır.

## JSON, listeleme ve hata yedeği

`CatalogService` seçilen API'den JSON alır. `Product.fromJson` kaynak alanlarını ortak modele çevirir. Bağlantı kurulamazsa `assets/data/products.json` yüklenir; bu sayede demo internet olmadan da katalog gösterebilir.

## State güncellemesi

`CartStore` demo sepet adetlerini bellekte tutar. Ürün ekleme/çıkarma ana menüdeki badge ve sepet ara toplamını anında günceller. Ödeme backend'i bulunmaz; sipariş penceresi eğitim simülasyonudur.
