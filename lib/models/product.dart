class Product {
  const Product({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.price,
    required this.currency,
    this.rating,
    this.stock,
    required this.image,
    required this.brand,
  });

  final String id;
  final String title;
  final String description;
  final String category;
  final double price;
  final String currency;
  final double? rating;
  final int? stock;
  final String image;
  final String brand;

  factory Product.fromJson(Map<String, dynamic> json) {
    final rawId = json['id'] ?? json['product_id'] ?? json['sku'] ?? 'item';
    final images = json['images'];
    final rawPrice = json['price'] ??
        json['sale_price'] ??
        json['product_price'] ??
        json['productPrice'];
    final image = json['image'] ??
        json['thumbnail'] ??
        (images is List && images.isNotEmpty ? images.first : '') ??
        '';
    return Product(
      id: rawId.toString(),
      title: (json['title'] ?? json['name'] ?? 'İsimsiz ürün').toString(),
      description: (json['description'] ?? 'Bu ürün için açıklama bulunmuyor.')
          .toString(),
      category: (json['category'] ?? 'Genel').toString(),
      price: _parsePrice(rawPrice),
      currency: (json['currency'] ?? _currencyFrom(rawPrice) ?? 'TRY')
          .toString()
          .toUpperCase(),
      rating: _optionalNumber(
          json['rating'] is Map ? json['rating']['rate'] : json['rating']),
      stock: _optionalNumber(json['stock'] ?? json['quantity'])?.round(),
      image: image.toString(),
      brand: (json['brand'] ?? '').toString(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'description': description,
        'category': category,
        'price': price,
        'currency': currency,
        'rating': rating,
        'stock': stock,
        'image': image,
        'brand': brand,
      };

  static double _parsePrice(dynamic value) {
    if (value is num) return value.toDouble();
    var text = value?.toString().trim() ?? '';
    if (text.isEmpty) return 0;
    text = text.replaceAll(RegExp(r'[^0-9,.\-]'), '');
    final comma = text.lastIndexOf(',');
    final dot = text.lastIndexOf('.');
    if (comma >= 0 && dot >= 0) {
      text = comma > dot
          ? text.replaceAll('.', '').replaceFirst(',', '.')
          : text.replaceAll(',', '');
    } else if (comma >= 0) {
      final decimalDigits = text.length - comma - 1;
      text = decimalDigits == 3
          ? text.replaceAll(',', '')
          : text.replaceFirst(',', '.');
    }
    return double.tryParse(text) ?? 0;
  }

  static String? _currencyFrom(dynamic value) {
    final text = value?.toString() ?? '';
    if (text.contains(r'$')) return 'USD';
    if (text.contains('€')) return 'EUR';
    if (text.contains('£')) return 'GBP';
    if (text.contains('₺')) return 'TRY';
    return null;
  }

  static double? _optionalNumber(dynamic value) {
    if (value == null || value.toString().trim().isEmpty) return null;
    if (value is num) return value.toDouble();
    return double.tryParse(value.toString());
  }
}
