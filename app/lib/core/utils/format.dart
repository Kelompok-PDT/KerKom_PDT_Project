import 'package:intl/intl.dart';

final _rupiah = NumberFormat.currency(
  locale: 'id_ID',
  symbol: 'Rp ',
  decimalDigits: 0,
);

/// `149000` -> `Rp 149.000`. Prices are stored as whole rupiah.
String formatRupiah(int amount) => _rupiah.format(amount);

/// `"Wish Me Luck Tee"` -> `wish-me-luck-tee`. Matches the API's slug rule.
String slugify(String input) {
  return input
      .toLowerCase()
      .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
      .replaceAll(RegExp(r'^-+|-+$'), '');
}
