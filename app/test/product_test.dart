import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hello_monday/core/api/product.dart';
import 'package:hello_monday/core/api/products_repository.dart';

const _payload = '''
[
  {
    "id": 1,
    "slug": "wish-me-luck-tee",
    "name": "Wish Me Luck Tee",
    "description": "Black heavyweight tee.",
    "price": 149000,
    "collection": "Drop 01",
    "sizes": ["M", "L", "XL"],
    "images": ["/uploads/products/wish-me-luck-tee-front.jpeg"],
    "shopeeUrl": null,
    "tokopediaUrl": null,
    "isActive": true,
    "sortOrder": 0
  }
]
''';

class _StubAdapter implements HttpClientAdapter {
  _StubAdapter(this.status, this.body);

  final int status;
  final String body;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    return ResponseBody.fromString(
      body,
      status,
      headers: {
        Headers.contentTypeHeader: ['application/json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  test('parses the API row shape', () {
    final rows = jsonDecode(_payload) as List<dynamic>;
    final product = Product.fromJson(rows.first as Map<String, dynamic>);

    expect(product.slug, 'wish-me-luck-tee');
    expect(product.price, 149000);
    expect(product.sizes, ['M', 'L', 'XL']);
    expect(
      product.images.single,
      '/uploads/products/wish-me-luck-tee-front.jpeg',
    );
    expect(product.shopeeUrl, isNull);
  });

  test('repository returns products from a 200', () async {
    final dio = Dio(BaseOptions(baseUrl: 'http://test'))
      ..httpClientAdapter = _StubAdapter(200, _payload);

    final products = await ProductsRepository(dio).fetchAll();

    expect(products.single.name, 'Wish Me Luck Tee');
  });

  test(
    'repository turns a DioException into a readable ApiException',
    () async {
      final dio = Dio(BaseOptions(baseUrl: 'http://test'))
        ..httpClientAdapter = _StubAdapter(500, '{"error":"gagal"}');

      expect(
        () => ProductsRepository(dio).fetchAll(),
        throwsA(
          isA<ApiException>().having((e) => e.message, 'message', 'gagal'),
        ),
      );
    },
  );
}
