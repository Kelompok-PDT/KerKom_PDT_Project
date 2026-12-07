import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hello_monday/core/api/api_client.dart';
import 'package:hello_monday/core/api/api_error.dart';
import 'package:hello_monday/core/auth/auth_controller.dart';
import 'package:hello_monday/core/auth/token_storage.dart';

class _StubAdapter implements HttpClientAdapter {
  _StubAdapter(this.status, this.body);

  final int status;
  final String body;
  RequestOptions? lastRequest;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    lastRequest = options;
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

ProviderContainer _container(TokenStorage storage, {_StubAdapter? adapter}) {
  final container = ProviderContainer(
    overrides: [tokenStorageProvider.overrideWithValue(storage)],
  );
  if (adapter != null) {
    container.read(apiClientProvider).httpClientAdapter = adapter;
  }
  addTearDown(container.dispose);
  return container;
}

void main() {
  test('login stores the token and flips the state', () async {
    final storage = MemoryTokenStorage();
    final container = _container(
      storage,
      adapter: _StubAdapter(200, '{"token":"abc","admin":{"id":1}}'),
    );

    expect(container.read(authControllerProvider), isNull);
    await container
        .read(authControllerProvider.notifier)
        .login(' admin@hellomonday.local ', 'secret');

    expect(container.read(authControllerProvider), 'abc');
    expect(storage.read(), 'abc');
  });

  test('a rejected login surfaces the server message and stays out', () async {
    final storage = MemoryTokenStorage();
    final container = _container(
      storage,
      adapter: _StubAdapter(401, '{"error":"Email atau password salah."}'),
    );

    await expectLater(
      container.read(authControllerProvider.notifier).login('a@b.c', 'nope'),
      throwsA(
        isA<ApiException>().having(
          (e) => e.message,
          'message',
          'Email atau password salah.',
        ),
      ),
    );
    expect(container.read(authControllerProvider), isNull);
    expect(storage.read(), isNull);
  });

  test('a stored token starts the app logged in', () {
    final container = _container(MemoryTokenStorage('saved'));
    expect(container.read(authControllerProvider), 'saved');
  });

  test('admin requests carry the token; a 401 logs the admin out', () async {
    final storage = MemoryTokenStorage('tok');
    final adapter = _StubAdapter(401, '{"error":"Sesi berakhir."}');
    final container = _container(storage, adapter: adapter);
    final dio = container.read(apiClientProvider);

    await expectLater(
      dio.get<dynamic>('/api/admin/products'),
      throwsA(isA<DioException>()),
    );

    expect(adapter.lastRequest!.headers['Authorization'], 'Bearer tok');
    expect(container.read(authControllerProvider), isNull);
    expect(storage.read(), isNull);
  });

  test('public requests never carry the token', () async {
    final adapter = _StubAdapter(200, '[]');
    final container = _container(MemoryTokenStorage('tok'), adapter: adapter);

    await container.read(apiClientProvider).get<dynamic>('/api/products');

    expect(adapter.lastRequest!.headers.containsKey('Authorization'), isFalse);
  });
}
