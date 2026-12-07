/// A catalog row. Immutable; shapes come from `GET /api/products`.
class Product {
  const Product({
    this.id = 0,
    required this.slug,
    required this.name,
    required this.description,
    required this.price,
    required this.collection,
    required this.sizes,
    required this.images,
    this.shopeeUrl,
    this.tokopediaUrl,
    this.isActive = true,
    this.sortOrder = 0,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: (json['id'] as num?)?.toInt() ?? 0,
      slug: json['slug'] as String,
      name: json['name'] as String,
      description: json['description'] as String? ?? '',
      price: (json['price'] as num).toInt(),
      collection: json['collection'] as String? ?? '',
      sizes: (json['sizes'] as List<dynamic>).cast<String>(),
      images: (json['images'] as List<dynamic>).cast<String>(),
      shopeeUrl: json['shopeeUrl'] as String?,
      tokopediaUrl: json['tokopediaUrl'] as String?,
      isActive: json['isActive'] as bool? ?? true,
      sortOrder: (json['sortOrder'] as num?)?.toInt() ?? 0,
    );
  }

  /// Database id. Public rows from before the API sent it default to 0.
  final int id;

  final String slug;
  final String name;
  final String description;

  /// Whole rupiah. Formatting happens at render, never here.
  final int price;
  final String collection;
  final List<String> sizes;

  /// Root-relative `/uploads/...` paths. Resolve with `AppConfig.resolveUrl`.
  final List<String> images;
  final String? shopeeUrl;
  final String? tokopediaUrl;

  /// Inactive products are hidden from the storefront but kept in admin.
  final bool isActive;

  /// Lower numbers show first.
  final int sortOrder;
}
