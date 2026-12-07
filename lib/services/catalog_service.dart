import 'dart:convert';
import 'dart:io';
import 'package:flutter/services.dart';
import '../models/product.dart';

enum CatalogSource { wantApi, fakeStore, dummyJson, local }

extension CatalogSourceLabel on CatalogSource {
  String get label => switch (this) {
        CatalogSource.wantApi => 'WantAPI',
        CatalogSource.fakeStore => 'Fake Store API',
        CatalogSource.dummyJson => 'DummyJSON',
        CatalogSource.local => 'Çevrimdışı örnek veri',
      };
  String? get endpoint => switch (this) {
        CatalogSource.wantApi => 'https://wantapi.com/products.php',
        CatalogSource.fakeStore => 'https://fakestoreapi.com/products',
        CatalogSource.dummyJson => 'https://dummyjson.com/products',
        CatalogSource.local => null,
      };
}

class CatalogResult {
  const CatalogResult(this.products,
      {required this.offline, required this.message});
  final List<Product> products;
  final bool offline;
  final String message;
}

class CatalogService {
  Future<CatalogResult> load(CatalogSource source) async {
    if (source == CatalogSource.local) {
      return CatalogResult(await _local(),
          offline: true, message: 'Yerel örnek veri kullanılıyor');
    }
    try {
      final client = HttpClient()
        ..connectionTimeout = const Duration(seconds: 8);
      try {
        final request = await client
            .getUrl(Uri.parse(source.endpoint!))
            .timeout(const Duration(seconds: 10));
        request.headers.set(HttpHeaders.acceptHeader, 'application/json');
        final response =
            await request.close().timeout(const Duration(seconds: 10));
        if (response.statusCode < 200 || response.statusCode >= 300) {
          throw HttpException('Sunucu ${response.statusCode} yanıtı verdi');
        }
        final decoded =
            jsonDecode(await response.transform(utf8.decoder).join());
        final list = decoded is List
            ? decoded
            : decoded is Map
                ? (decoded['products'] ?? decoded['data'] ?? decoded['items'])
                : null;
        if (list is! List || list.isEmpty)
          throw const FormatException('Ürün listesi bulunamadı');
        final products = list.whereType<Map>().map((item) {
          final normalized = Map<String, dynamic>.from(item);
          normalized.putIfAbsent('currency', () => 'USD');
          return Product.fromJson(normalized);
        }).toList();
        if (products.isEmpty)
          throw const FormatException('Ürün verisi okunamadı');
        return CatalogResult(products, offline: false, message: source.label);
      } finally {
        client.close(force: true);
      }
    } catch (_) {
      return CatalogResult(await _local(),
          offline: true,
          message: 'Bağlantı kurulamadı; yerel örnek veriye geçildi');
    }
  }

  Future<List<Product>> _local() async {
    final text = await rootBundle.loadString('assets/data/products.json');
    final rows = jsonDecode(text) as List;
    return rows
        .map((row) => Product.fromJson(Map<String, dynamic>.from(row)))
        .toList();
  }
}
