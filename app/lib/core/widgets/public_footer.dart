import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../theme/app_spacing.dart';
import '../utils/links.dart';
import 'public_band.dart';

/// The one ink band on a public page (`ui-context.md` → Components).
///
/// Brand and address on the left, channels on the right, copyright and legal
/// links under a rule. The spec reserves sentence-case English chrome for it,
/// the same way the navbar keeps its six English labels.
class PublicFooter extends StatelessWidget {
  const PublicFooter({super.key});

  /// Owned by the shop, not by this build — `feature-specs/4-footer.md` forbids
  /// inventing an address, and `/policy` uses the same bracketed placeholder.
  static const address = '[ Alamat toko — diisi pemilik. ]';

  static const _copyright =
      'Copyright © 2026 Hello Monday, All rights reserved.';

  static const _wide = 900.0;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final ink = scheme.onPrimary;
    final wide = MediaQuery.sizeOf(context).width >= _wide;

    final brand = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // srcIn keeps the traced shape and swaps only the ink: the black
        // wordmark is invisible on this band (`ui-context.md` → Imagery).
        Image.asset(
          'assets/logo/logo_wordmark.png',
          height: 30,
          color: ink,
          colorBlendMode: BlendMode.srcIn,
          excludeFromSemantics: true,
        ),
        const SizedBox(height: AppSpacing.lg),
        Text('Store location:', style: _heading(context, ink)),
        const SizedBox(height: AppSpacing.xs),
        Text(
          address,
          style: Theme.of(context).textTheme.bodySmall
              ?.copyWith(color: _muted(ink)),
        ),
      ],
    );

    final channels = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Follow us more on', style: _heading(context, ink)),
        const SizedBox(height: AppSpacing.sm),
        Wrap(
          spacing: AppSpacing.sm,
          children: [
            for (final social in _social)
              if (social.url.isNotEmpty)
                _Channel.icon(
                  asset: social.asset,
                  label: social.label,
                  uri: Uri.parse(social.url),
                  wordmark: social.wordmark,
                ),
          ],
        ),
        const SizedBox(height: AppSpacing.xl),
        Text('Contact', style: _heading(context, ink)),
        const SizedBox(height: AppSpacing.sm),
        Wrap(
          spacing: AppSpacing.sm,
          children: [
            _Channel.icon(
              asset: 'assets/icons/footer/whatsapp.png',
              label: 'WhatsApp',
              uri: whatsappUri(),
            ),
            _Channel.glyph(label: 'Email', uri: mailtoUri()),
          ],
        ),
      ],
    );

    return PublicBand(
      background: scheme.primary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (wide)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: brand),
                // At the right edge, not at the halfway mark: the band is wide
                // and an empty middle reads as a missing column.
                Expanded(
                  child: Align(alignment: Alignment.topRight, child: channels),
                ),
              ],
            )
          else ...[
            brand,
            const SizedBox(height: AppSpacing.xxl),
            channels,
          ],
          const SizedBox(height: AppSpacing.section),
          Container(height: 1, color: _muted(ink, .24)),
          const SizedBox(height: AppSpacing.lg),
          _BottomBar(wide: wide, copyright: _copyright),
        ],
      ),
    );
  }

  static TextStyle? _heading(BuildContext context, Color ink) =>
      Theme.of(context).textTheme.labelMedium?.copyWith(color: ink);

  static Color _muted(Color ink, [double alpha = .72]) =>
      ink.withValues(alpha: alpha);
}

const _social = [
  (
    asset: 'assets/icons/footer/instagram.png',
    label: 'Instagram',
    url: instagramUrl,
    wordmark: false,
  ),
  (
    asset: 'assets/icons/footer/tiktok.png',
    label: 'TikTok',
    url: tiktokUrl,
    wordmark: false,
  ),
  (
    asset: 'assets/icons/footer/shopee.png',
    label: 'Shopee',
    url: shopeeUrl,
    wordmark: false,
  ),
  // The owner supplied the official white lockup, not a square glyph, so this
  // one gets the width a 4.5:1 wordmark needs to stay legible.
  (
    asset: 'assets/icons/footer/tokopedia.png',
    label: 'Tokopedia',
    url: tokopediaUrl,
    wordmark: true,
  ),
];

/// A 48 px tap target with a 22 px glyph, washed on hover and focus. A light
/// block would swallow a white glyph, so both states are a white wash.
class _Channel extends StatelessWidget {
  const _Channel.icon({
    required this.asset,
    required this.label,
    required this.uri,
    this.wordmark = false,
  }) : glyph = null;

  const _Channel.glyph({required this.label, required this.uri})
    : asset = null,
      glyph = Icons.mail_outline,
      wordmark = false;

  final String? asset;
  final IconData? glyph;
  final String label;
  final Uri uri;

  /// A wordmark fills its own width; a glyph is square.
  final bool wordmark;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final ink = scheme.onPrimary;
    return Tooltip(
      message: label,
      child: InkWell(
        onTap: () => openLink(context, uri),
        hoverColor: ink.withValues(alpha: .12),
        focusColor: ink.withValues(alpha: .24),
        child: Semantics(
          button: true,
          label: label,
          child: SizedBox(
            height: 48,
            width: wordmark ? 92 : 48,
            child: Center(
              child: asset == null
                  ? Icon(glyph, size: 22, color: ink)
                  : Image.asset(
                      asset!,
                      width: wordmark ? 84 : 22,
                      height: 22,
                      fit: BoxFit.contain,
                      color: ink,
                      colorBlendMode: BlendMode.srcIn,
                      excludeFromSemantics: true,
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BottomBar extends StatelessWidget {
  const _BottomBar({required this.wide, required this.copyright});

  final bool wide;
  final String copyright;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final ink = scheme.onPrimary;
    final small = Theme.of(context).textTheme.bodySmall?.copyWith(color: ink);

    final legal =
        [('Terms & Conditions', '/policy'), ('Privacy Policy', '/policy')]
            .map(
              (link) => TextButton(
                // The shared text-button style draws a black border, which on ink is
                // nothing but 2 px of layout shift on focus.
                style: TextButton.styleFrom(
                  foregroundColor: ink,
                  minimumSize: const Size(0, 48),
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                  ),
                  shape: const RoundedRectangleBorder(),
                  side: BorderSide.none,
                  textStyle: small,
                  overlayColor: ink.withValues(alpha: .24),
                ),
                onPressed: () => GoRouter.maybeOf(context)?.go(link.$2),
                child: Text(link.$1),
              ),
            )
            .toList();

    if (!wide) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            copyright,
            style: small?.copyWith(color: PublicFooter._muted(ink)),
          ),
          const SizedBox(height: AppSpacing.xs),
          Wrap(spacing: AppSpacing.sm, children: legal),
        ],
      );
    }
    return Row(
      children: [
        Expanded(
          child: Text(
            copyright,
            style: small?.copyWith(color: PublicFooter._muted(ink)),
          ),
        ),
        ...legal,
      ],
    );
  }
}
