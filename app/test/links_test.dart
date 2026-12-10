import 'package:flutter_test/flutter_test.dart';
import 'package:hello_monday/core/utils/links.dart';

void main() {
  test('the WhatsApp link carries the order details', () {
    final plain = whatsappUri();
    expect(plain.host, 'wa.me');
    expect(plain.path, '/$whatsappNumber');
    expect(
      Uri.decodeComponent(plain.queryParameters['text']!),
      'Halo Hello Monday, saya mau tanya produk.',
    );

    final order = whatsappUri(productName: 'Wish Me Luck Tee', size: 'L');
    expect(
      Uri.decodeComponent(order.queryParameters['text']!),
      'Halo Hello Monday, saya mau pesan Wish Me Luck Tee ukuran L.',
    );
  });
}
