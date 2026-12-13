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

/// Footer channels. One constant each, so the owner moves a link without
/// touching the layout; an empty string drops that icon instead of shipping a
/// dead one.
const instagramUrl =
    'https://www.instagram.com/xeereyvan_?lqvp=MXN3b3NqcjVxNW9zag==';
const tiktokUrl = 'https://www.tiktok.com/@mothershipsg?_r=1&_t=ZS-9CBixl6YNlP';
const shopeeUrl = 'https://id.shp.ee/CngMXcJG';
const tokopediaUrl = 'https://tk.tokopedia.com/ZSGkJkE8S/';
const contactEmail = 'mhdreyvan12@gmail.com';

/// `mailto:` hands the address to whichever mail app the device has.
Uri mailtoUri() => Uri(scheme: 'mailto', path: contactEmail);

/// Opens a link outside the app. Every tap handler on every target calls this
/// directly: browsers only honour the launch while the gesture is still live.
Future<void> openLink(BuildContext context, Uri uri) async {
  final messenger = ScaffoldMessenger.of(context);
  if (await launchUrl(uri, mode: LaunchMode.externalApplication)) return;
  messenger.showSnackBar(
    const SnackBar(content: Text('Tautan tidak bisa dibuka di perangkat ini.')),
  );
}
