import 'package:flutter/material.dart';

import '../../core/theme/app_spacing.dart';
import '../../core/widgets/public_band.dart';
import '../../core/widgets/public_bar.dart';
import '../../core/widgets/public_footer.dart';

/// Policy: the two statements the navbar links to.
///
/// Placeholder copy on purpose — the store has no accounts, cart, or payment
/// on the site, so the real text is short and it is the owner's to write.
class PolicyPage extends StatelessWidget {
  const PolicyPage({super.key});

  static const _sections = [
    (
      'KEBIJAKAN PRIVASI',
      [
        'Situs ini tidak membuat akun, tidak menyimpan keranjang, dan tidak '
            'memproses pembayaran. Tidak ada data pribadi yang diminta untuk '
            'melihat katalog.',
        'Pesanan dibicarakan langsung lewat WhatsApp. Nomor, nama, dan alamat '
            'pengiriman yang kamu kirim di sana hanya dipakai untuk memproses '
            'pesanan itu.',
        'Pembelian lewat Shopee atau Tokopedia mengikuti kebijakan privasi '
            'masing-masing platform, bukan situs ini.',
        '[ Ketentuan penyimpanan dan penghapusan data — diisi pemilik. ]',
      ],
    ),
    (
      'KEBIJAKAN PENGEMBALIAN',
      [
        'Semua transaksi diselesaikan lewat WhatsApp, Shopee, atau Tokopedia. '
            'Pengembalian dan penukaran mengikuti kanal tempat pesanan dibuat.',
        'Barang yang diterima dalam kondisi rusak atau salah ukuran perlu '
            'dilaporkan dengan foto sebelum dipakai, supaya bisa ditukar.',
        '[ Batas waktu klaim dan ketentuan ongkos kirim — diisi pemilik. ]',
      ],
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: const PublicBar(location: '/policy'),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            PublicBand(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('KEBIJAKAN', style: theme.textTheme.displayMedium),
                  const SizedBox(height: AppSpacing.xl),
                  for (final (heading, paragraphs) in _sections) ...[
                    Text(heading, style: theme.textTheme.headlineLarge),
                    const SizedBox(height: AppSpacing.md),
                    for (final paragraph in paragraphs) ...[
                      Text(paragraph, style: theme.textTheme.bodyLarge),
                      const SizedBox(height: AppSpacing.lg),
                    ],
                    const SizedBox(height: AppSpacing.xl),
                  ],
                ],
              ),
            ),
            const PublicFooter(),
          ],
        ),
      ),
    );
  }
}
