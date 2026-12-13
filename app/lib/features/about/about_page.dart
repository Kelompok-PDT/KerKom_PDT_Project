import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/widgets/public_band.dart';
import '../../core/widgets/public_bar.dart';
import '../../core/widgets/public_footer.dart';

/// About: a 16:9 brand clip, the brand introduction, the vision, the mission.
///
/// The clip is a silent asset so every browser permits autoplay. Linux and
/// Windows have no `video_player` implementation; there the poster frame stays
/// in place instead of an empty box.
class AboutPage extends StatefulWidget {
  const AboutPage({super.key});

  @override
  State<AboutPage> createState() => _AboutPageState();
}

class _AboutPageState extends State<AboutPage> {
  static const _clip = 'assets/media/about-hero.mp4';
  static const _poster = 'assets/media/about-hero-poster.jpg';

  VideoPlayerController? _video;

  @override
  void initState() {
    super.initState();
    _start();
  }

  Future<void> _start() async {
    // video_player has no Linux or Windows implementation. Keep the poster
    // frame rather than constructing a controller that can never initialize.
    if (!kIsWeb &&
        (defaultTargetPlatform == TargetPlatform.linux ||
            defaultTargetPlatform == TargetPlatform.windows)) {
      return;
    }
    final video = VideoPlayerController.asset(_clip);
    try {
      await video.initialize();
      await video.setLooping(true);
      // shortcut: the shipped clip has no audio track, so volume 0 is what lets
      // browsers autoplay it. Add a mute toggle if a clip with sound ships.
      await video.setVolume(0);
      await video.play();
    } catch (_) {
      // A failed initialize leaves its completer open, so only dispose a
      // controller that actually finished creating a player.
      if (video.value.isInitialized) await video.dispose();
      return;
    }
    if (!mounted) {
      await video.dispose();
      return;
    }
    setState(() => _video = video);
  }

  @override
  void dispose() {
    _video?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const PublicBar(location: '/about-us'),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _Hero(video: _video, poster: _poster),
            const _Introduction(),
            const _Vision(),
            const _Mission(),
            const PublicFooter(),
          ],
        ),
      ),
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero({required this.video, required this.poster});

  final VideoPlayerController? video;
  final String poster;

  @override
  Widget build(BuildContext context) {
    final video = this.video;
    return AspectRatio(
      aspectRatio: 16 / 9,
      child: ColoredBox(
        color: context.palette.surfaceSunken,
        child: video == null
            ? Image.asset(
                poster,
                fit: BoxFit.cover,
                excludeFromSemantics: true,
                errorBuilder: (_, _, _) => const SizedBox.shrink(),
              )
            : FittedBox(
                fit: BoxFit.cover,
                clipBehavior: Clip.hardEdge,
                child: SizedBox(
                  width: video.value.size.width,
                  height: video.value.size.height,
                  child: VideoPlayer(video),
                ),
              ),
      ),
    );
  }
}

class _Introduction extends StatelessWidget {
  const _Introduction();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return PublicBand(
      child: Column(
        children: [
          Text(
            'ABOUT',
            style: theme.textTheme.headlineLarge,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.lg),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 780),
            child: Text(
              _brand,
              style: theme.textTheme.bodyLarge,
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }
}

class _Vision extends StatelessWidget {
  const _Vision();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return PublicBand(
      sunken: true,
      child: Column(
        children: [
          Text(
            'VISI',
            style: theme.textTheme.headlineLarge,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.xl),
          for (final (index, paragraph) in _vision.indexed) ...[
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: Text(
                paragraph,
                style: theme.textTheme.bodyLarge,
                textAlign: TextAlign.center,
              ),
            ),
            if (index < _vision.length - 1)
              const SizedBox(height: AppSpacing.lg),
          ],
        ],
      ),
    );
  }
}

class _Mission extends StatelessWidget {
  const _Mission();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return PublicBand(
      child: Column(
        children: [
          Text(
            'MISI',
            style: theme.textTheme.headlineLarge,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.lg),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Text(
              _missionLead,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: AppSpacing.xxl),
          for (final (index, mission) in _missions.indexed) ...[
            Text(
              'MISI ${index + 1}',
              style: theme.textTheme.labelMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: Text(
                mission,
                style: theme.textTheme.bodyLarge,
                textAlign: TextAlign.center,
              ),
            ),
            if (index < _missions.length - 1)
              const SizedBox(height: AppSpacing.xl),
          ],
        ],
      ),
    );
  }
}

const _brand =
    'Product Hello Monday adalah sebuah brand baju yang dibuat dan dibangun '
    'untuk anak-anak gen-z yang sehari-hari senang menggunakan baju kaos '
    'untuk kuliah.';

// Copy below is a slot for the owner's own words, not invented brand claims.
const _vision = [
   'Menjadi brand kaos pilihan anak muda yang nyaman dipakai sehari-hari.',
  'Menjadi wadah bagi gen-z untuk mengekspresikan diri lewat pakaian.',
  'Tumbuh bersama komunitas anak muda Indonesia.',
];

const _missionLead = 'Membuat kaos yang nyaman, berkarakter, dan terjangkau untuk Gen Z.';

const _missions = [
  'Menghadirkan desain kaos yang unik dan relevan dengan gaya anak muda.',
  'Menjaga kenyamanan dan kualitas di setiap produk yang dirilis.',
  'Membuat produk mudah didapat lewat marketplace dan media sosial.',
];
