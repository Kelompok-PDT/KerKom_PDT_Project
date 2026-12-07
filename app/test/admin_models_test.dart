import 'package:flutter_test/flutter_test.dart';
import 'package:hello_monday/core/api/product.dart';
import 'package:hello_monday/core/api/product_input.dart';
import 'package:hello_monday/core/utils/format.dart';

void main() {
  test('Product reads the admin fields and tolerates their absence', () {
    final full = Product.fromJson({
      'id': 7,
      'slug': 'x',
      'name': 'X',
      'price': 100,
      'sizes': ['M'],
      'images': <String>[],
      'isActive': false,
      'sortOrder': 3,
    });
    expect(full.id, 7);
    expect(full.isActive, isFalse);
    expect(full.sortOrder, 3);

    final bare = Product.fromJson({
      'slug': 'x',
      'name': 'X',
      'price': 100,
      'sizes': ['M'],
      'images': <String>[],
    });
    expect(bare.isActive, isTrue);
    expect(bare.sortOrder, 0);
  });

  test('ProductInput always sends optional fields, null when empty', () {
    const input = ProductInput(
      name: 'X',
      slug: 'x',
      price: 100,
      collection: 'Drop 01',
      sizes: ['M'],
      images: ['/uploads/products/a.jpg'],
    );
    final json = input.toJson();

    expect(json.containsKey('description'), isTrue);
    expect(json['description'], isNull);
    expect(json['shopeeUrl'], isNull);
    expect(json['isActive'], isTrue);
    expect(json['sortOrder'], 0);
  });

  test('slugify matches the API slug rule', () {
    expect(slugify('Wish Me Luck Tee'), 'wish-me-luck-tee');
    expect(slugify("I Ain't Faking Tee"), 'i-ain-t-faking-tee');
    expect(slugify('  --Hello   World!!  '), 'hello-world');
    expect(
      RegExp(r'^[a-z0-9]+(-[a-z0-9]+)*$').hasMatch(slugify('Kaos #1 (Baru)')),
      isTrue,
    );
  });

  test('formatRupiah groups thousands with dots', () {
    expect(formatRupiah(149000), contains('149.000'));
    expect(formatRupiah(149000), startsWith('Rp'));
  });
}
