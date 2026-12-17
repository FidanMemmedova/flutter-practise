class Product {
  const Product({
    required this.id,
    required this.title,
    required this.description,
    required this.price,
    required this.category,
    this.thumbnail = '',
    this.images = const [],
    this.rating = 0,
    this.stock = 0,
    this.discountPercentage = 0,
    this.brand,
  });

  final int id;
  final String title;
  final String description;
  final double price;
  final String category;
  final String thumbnail;
  final List<String> images;
  final double rating;
  final int stock;
  final double discountPercentage;
  final String? brand;

  /// Endirimdən əvvəlki qiymət (API endirimli qiyməti `price` kimi verir).
  double get oldPrice =>
      discountPercentage > 0 ? price / (1 - discountPercentage / 100) : price;

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: (json['id'] as num?)?.toInt() ?? 0,
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      price: (json['price'] as num?)?.toDouble() ?? 0,
      category: json['category'] as String? ?? '',
      thumbnail: json['thumbnail'] as String? ?? '',
      images: (json['images'] as List<dynamic>?)
              ?.whereType<String>()
              .toList() ??
          const [],
      rating: (json['rating'] as num?)?.toDouble() ?? 0,
      stock: (json['stock'] as num?)?.toInt() ?? 0,
      discountPercentage:
          (json['discountPercentage'] as num?)?.toDouble() ?? 0,
      brand: json['brand'] as String?,
    );
  }
}

/// Bir səhifəlik nəticə: məhsullar + ümumi say (pagination üçün).
class ProductPage {
  const ProductPage({required this.products, required this.total});

  final List<Product> products;
  final int total;
}
