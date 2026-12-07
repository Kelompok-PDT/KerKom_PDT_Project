import 'package:dio/dio.dart';

/// A failure a person can act on. Raw `DioException` text never reaches a screen.
class ApiException implements Exception {
  const ApiException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Turns a failed request into one readable sentence.
///
/// The API answers `{ "error": "...", "details": [{ "message": "..." }] }`.
/// A validation detail is more specific than the headline, so it wins.
String describeDioError(DioException error, {required String fallback}) {
  final data = error.response?.data;
  if (data is Map) {
    final details = data['details'];
    if (details is List && details.isNotEmpty && details.first is Map) {
      final detail = (details.first as Map)['message'];
      if (detail is String && detail.isNotEmpty) return detail;
    }
    if (data['error'] is String) return data['error'] as String;
  }

  return switch (error.type) {
    DioExceptionType.connectionTimeout ||
    DioExceptionType.receiveTimeout ||
    DioExceptionType.sendTimeout => 'Server terlalu lama merespons. Coba lagi.',
    DioExceptionType.connectionError =>
      'Tidak bisa menghubungi server. Periksa koneksi.',
    _ => fallback,
  };
}

/// Message for any error that reaches a widget.
String messageOf(Object error) =>
    error is ApiException ? error.message : 'Terjadi kesalahan. Coba lagi.';
