import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

/// The owner's order number, carried over from the source Contact page.
/// Digits only, country code first — that is the shape `wa.me` expects.
const whatsappNumber = '6285363728456';

/// A `wa.me` link with the message pre-filled, so the buyer never has to
/// retype which product and size they want.
Uri whatsappUri({String? productName, String? size}) {
  final text = StringBuffer('Halo Hello Monday');
  if (productName == null) {
    text.write(', saya mau tanya produk');
  } else {
    text.write(', saya mau pesan $productName');
    if (size != null) text.write(' ukuran $size');
  }
  text.write('.');
  return Uri.parse(
    'https://wa.me/$whatsappNumber?text=${Uri.encodeComponent('$text')}',
  );
}

/// Opens a link outside the app. Every tap handler on every target calls this
/// directly: browsers only honour the launch while the gesture is still live.
Future<void> openLink(BuildContext context, Uri uri) async {
  final messenger = ScaffoldMessenger.of(context);
  if (await launchUrl(uri, mode: LaunchMode.externalApplication)) return;
  messenger.showSnackBar(
    const SnackBar(content: Text('Tautan tidak bisa dibuka di perangkat ini.')),
  );
}
