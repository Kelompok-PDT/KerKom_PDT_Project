import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'api_client.dart';
import 'product.dart';

/// A failure a buyer can act on. Raw `DioException` text never reaches a screen.
class ApiException implements Exception {
  const ApiException(this.message);

  final String message;

  @override
  String toString() => message;
}

class ProductsRepository {
  const ProductsRepository(this._dio);

  final Dio _dio;

  Future<List<Product>> fetchAll() async {
    try {
      final response = await _dio.get<List<dynamic>>('/api/products');
      return (response.data ?? const [])
          .map((row) => Product.fromJson(row as Map<String, dynamic>))
          .toList(growable: false);
    } on DioException catch (error) {
      throw ApiException(_messageFor(error));
    }
  }

  String _messageFor(DioException error) {
    final data = error.response?.data;
    if (data is Map && data['error'] is String) return data['error'] as String;

    return switch (error.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.receiveTimeout ||
      DioExceptionType.sendTimeout =>
        'Server terlalu lama merespons. Coba lagi.',
      DioExceptionType.connectionError =>
        'Tidak bisa menghubungi server. Periksa koneksi.',
      _ => 'Gagal memuat produk. Coba lagi.',
    };
  }
}

final productsRepositoryProvider = Provider<ProductsRepository>(
  (ref) => ProductsRepository(ref.watch(apiClientProvider)),
);

/// The active catalog. Landing and catalog both read this one provider, so a
/// refresh from either screen costs a single request.
final productsProvider = FutureProvider<List<Product>>(
  (ref) => ref.watch(productsRepositoryProvider).fetchAll(),
);

/// One row from [productsProvider], or `null` when no active product has that
/// slug. `GET /api/products` returns the whole catalog, so filtering here keeps
/// the app on the one endpoint the API actually exposes.
final productBySlugProvider = FutureProvider.family<Product?, String>((
  ref,
  slug,
) async {
  final products = await ref.watch(productsProvider.future);
  for (final product in products) {
    if (product.slug == slug) return product;
  }
  return null;
});
