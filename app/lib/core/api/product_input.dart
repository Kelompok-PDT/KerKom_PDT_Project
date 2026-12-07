/// What the admin form sends to create or replace a product.
class ProductInput {
  const ProductInput({
    required this.name,
    required this.slug,
    required this.price,
    required this.collection,
    required this.sizes,
    required this.images,
    this.description,
    this.shopeeUrl,
    this.tokopediaUrl,
    this.isActive = true,
    this.sortOrder = 0,
  });

  final String name;
  final String slug;
  final String? description;
  final int price;
  final String collection;
  final List<String> sizes;
  final List<String> images;
  final String? shopeeUrl;
  final String? tokopediaUrl;
  final bool isActive;
  final int sortOrder;

  /// Optional fields are always sent (as null when empty) so that clearing a
  /// field in the form really clears it on the server.
  Map<String, dynamic> toJson() => {
    'name': name,
    'slug': slug,
    'description': description,
    'price': price,
    'collection': collection,
    'sizes': sizes,
    'images': images,
    'shopeeUrl': shopeeUrl,
    'tokopediaUrl': tokopediaUrl,
    'isActive': isActive,
    'sortOrder': sortOrder,
  };
}
