import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import 'api_client.dart';
import 'api_error.dart';
import 'product.dart';
import 'product_input.dart';

/// Everything under `/api/admin/products`. The token is added by the API client.
class AdminProductsRepository {
  const AdminProductsRepository(this._dio);

  final Dio _dio;

  Future<List<Product>> fetchAll() => _guard(() async {
    final response = await _dio.get<List<dynamic>>('/api/admin/products');
    return (response.data ?? const [])
        .map((row) => Product.fromJson(row as Map<String, dynamic>))
        .toList(growable: false);
  }, 'Gagal memuat produk. Coba lagi.');

  Future<Product> fetchOne(int id) => _guard(() async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/api/admin/products/$id',
    );
    return Product.fromJson(response.data!);
  }, 'Gagal memuat produk. Coba lagi.');

  Future<Product> create(ProductInput input) => _guard(() async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/api/admin/products',
      data: input.toJson(),
    );
    return Product.fromJson(response.data!);
  }, 'Gagal menyimpan produk. Coba lagi.');

  Future<Product> update(int id, ProductInput input) => _guard(() async {
    final response = await _dio.put<Map<String, dynamic>>(
      '/api/admin/products/$id',
      data: input.toJson(),
    );
    return Product.fromJson(response.data!);
  }, 'Gagal menyimpan produk. Coba lagi.');

  Future<Product> setActive(int id, {required bool isActive}) =>
      _guard(() async {
        final response = await _dio.patch<Map<String, dynamic>>(
          '/api/admin/products/$id',
          data: {'isActive': isActive},
        );
        return Product.fromJson(response.data!);
      }, 'Gagal mengubah status produk. Coba lagi.');

  Future<void> delete(int id) => _guard(() async {
    await _dio.delete<void>('/api/admin/products/$id');
  }, 'Gagal menghapus produk. Coba lagi.');

  /// Uploads one picture and returns its `/uploads/...` path.
  Future<String> uploadImage(XFile file) => _guard(() async {
    final mime = file.mimeType ?? _mimeFromName(file.name);
    if (mime == null) {
      throw const ApiException('Format gambar harus JPG, PNG, atau WebP.');
    }
    final form = FormData.fromMap({
      'file': MultipartFile.fromBytes(
        await file.readAsBytes(),
        filename: file.name,
        contentType: DioMediaType.parse(mime),
      ),
    });
    final response = await _dio.post<Map<String, dynamic>>(
      '/api/admin/uploads',
      data: form,
      // Uploads are bigger than JSON calls; give them room.
      options: Options(sendTimeout: const Duration(seconds: 60)),
    );
    return response.data!['path'] as String;
  }, 'Gagal mengunggah gambar. Coba lagi.');

  Future<T> _guard<T>(Future<T> Function() run, String fallback) async {
    try {
      return await run();
    } on DioException catch (error) {
      throw ApiException(describeDioError(error, fallback: fallback));
    }
  }

  static String? _mimeFromName(String name) {
    final lower = name.toLowerCase();
    if (lower.endsWith('.jpg') || lower.endsWith('.jpeg')) return 'image/jpeg';
    if (lower.endsWith('.png')) return 'image/png';
    if (lower.endsWith('.webp')) return 'image/webp';
    return null;
  }
}

final adminProductsRepositoryProvider = Provider<AdminProductsRepository>(
  (ref) => AdminProductsRepository(ref.watch(apiClientProvider)),
);

/// Every product, active or not. Invalidate after any write.
final adminProductsProvider = FutureProvider.autoDispose<List<Product>>(
  (ref) => ref.watch(adminProductsRepositoryProvider).fetchAll(),
);

final adminProductProvider = FutureProvider.autoDispose.family<Product, int>(
  (ref, id) => ref.watch(adminProductsRepositoryProvider).fetchOne(id),
);
