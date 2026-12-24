import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';

import '../data/sites.dart';
import '../services/link_service.dart';
import '../widgets/centered_body.dart';

/// شاشة الفيديو: تعرض فيلمًا قصيرًا عن البترا داخل التطبيق.
/// على المنصات التي لا تدعم التضمين (ويندوز / لينكس) يظهر زر لفتح الفيديو في المتصفح.
class VideoScreen extends StatefulWidget {
  const VideoScreen({super.key});

  @override
  State<VideoScreen> createState() => _VideoScreenState();
}

class _VideoScreenState extends State<VideoScreen> {
  YoutubePlayerController? _controller;

  static const _videoUrl = 'https://www.youtube.com/watch?v=$kHeritageVideoId';

  bool get _embedSupported =>
      kIsWeb ||
      const {
        TargetPlatform.android,
        TargetPlatform.iOS,
        TargetPlatform.macOS,
      }.contains(defaultTargetPlatform);

  @override
  void initState() {
    super.initState();
    if (_embedSupported) {
      _controller = YoutubePlayerController.fromVideoId(
        videoId: kHeritageVideoId,
        autoPlay: false,
        params: const YoutubePlayerParams(
          showFullscreenButton: true,
          strictRelatedVideos: true,
        ),
      );
    }
  }

  @override
  void dispose() {
    _controller?.close();
    super.dispose();
  }

  void _openExternally() => openLink(context, Uri.parse(_videoUrl));

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final controller = _controller;

    return SingleChildScrollView(
      child: CenteredBody(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'لماذا نحافظ على التراث؟',
              style: Theme.of(context)
                  .textTheme
                  .titleLarge
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            const Text(kHeritageVideoTitle),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: controller != null
                  ? YoutubePlayer(controller: controller, aspectRatio: 16 / 9)
                  : AspectRatio(
                      aspectRatio: 16 / 9,
                      child: Container(
                        color: scheme.primaryContainer,
                        child: Center(
                          child: FilledButton.icon(
                            onPressed: _openExternally,
                            icon: const Icon(Icons.play_arrow),
                            label: const Text('شاهد الفيديو'),
                          ),
                        ),
                      ),
                    ),
            ),
            const SizedBox(height: 8),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton.icon(
                onPressed: _openExternally,
                icon: const Icon(Icons.open_in_new),
                label: const Text('فتح في يوتيوب'),
              ),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: scheme.surface,
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'ماذا ستتعلّم من الفيديو؟',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  SizedBox(height: 8),
                  _Bullet('كيف كانت البترا ملتقى للقوافل بين الجزيرة العربية ومصر وبلاد الشام.'),
                  _Bullet('كيف بُني نصف المدينة ونُحت نصفها الآخر في الصخر.'),
                  _Bullet('لماذا يستحق هذا المكان أن نحميه للأجيال القادمة.'),
                  SizedBox(height: 8),
                  Text(
                    'بعد المشاهدة، جرّب لعبة التاريخ لتختبر معلوماتك.',
                    style: TextStyle(height: 1.5),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Bullet extends StatelessWidget {
  final String text;
  const _Bullet(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 4),
            child: Icon(Icons.account_balance, size: 16, color: Color(0xFF9C432B)),
          ),
          const SizedBox(width: 8),
          Expanded(child: Text(text, style: const TextStyle(height: 1.5))),
        ],
      ),
    );
  }
}
