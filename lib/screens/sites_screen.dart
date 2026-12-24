import 'package:flutter/material.dart';

import '../data/models.dart';
import '../data/sites.dart';
import '../services/link_service.dart';
import '../widgets/centered_body.dart';

/// قائمة المواقع الأثرية. تتحول إلى شبكة من عمودين على الشاشات العريضة.
class SitesScreen extends StatelessWidget {
  const SitesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final twoColumns = constraints.maxWidth >= 640;
        final cards = [
          for (final site in kSites)
            _SiteCard(
              site: site,
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => SiteDetailScreen(site: site),
                ),
              ),
            ),
        ];

        return SingleChildScrollView(
          child: CenteredBody(
            maxWidth: 960,
            child: twoColumns
                ? Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      for (final c in cards)
                        SizedBox(
                          width:
                              (constraints.maxWidth.clamp(0, 960) - 32 - 12) /
                              2,
                          child: c,
                        ),
                    ],
                  )
                : Column(
                    children: [
                      for (final c in cards)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 16),
                          child: c,
                        ),
                    ],
                  ),
          ),
        );
      },
    );
  }
}

class _SiteCard extends StatelessWidget {
  final HeritageSite site;
  final VoidCallback onTap;

  const _SiteCard({required this.site, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Material(
      color: Theme.of(context).colorScheme.surface,
      borderRadius: BorderRadius.circular(18),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _SiteImage(site: site),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          site.name,
                          style: text.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      // تنعكس الأيقونة تلقائيًا في الاتجاه من اليمين إلى اليسار.
                      const Icon(Icons.chevron_right),
                    ],
                  ),
                  Text(
                    site.era,
                    style: text.bodyMedium?.copyWith(
                      color: site.color,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    site.summary,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(height: 1.5),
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

class _SiteImage extends StatelessWidget {
  final HeritageSite site;
  const _SiteImage({required this.site});

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 16 / 9,
      child: Image.asset(
        site.image,
        fit: BoxFit.cover,
        semanticLabel: 'رسم توضيحي: ${site.name}',
      ),
    );
  }
}

/// تفاصيل الموقع: تاريخه، أهميته، ما يهدده، وكيف يساعد الزائر في حمايته.
class SiteDetailScreen extends StatelessWidget {
  final HeritageSite site;

  const SiteDetailScreen({super.key, required this.site});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(site.name)),
      body: SingleChildScrollView(
        child: CenteredBody(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: _SiteImage(site: site),
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _InfoTag(icon: Icons.history_edu, text: site.era),
                  _InfoTag(icon: Icons.place_outlined, text: site.governorate),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                site.summary,
                style: const TextStyle(height: 1.7, fontSize: 16),
              ),
              _Section(
                title: 'قصة المكان',
                icon: Icons.auto_stories_outlined,
                color: site.color,
                items: site.history,
              ),
              _Section(
                title: 'لماذا هو مهم؟',
                icon: Icons.star_outline,
                color: site.color,
                items: site.importance,
              ),
              _Section(
                title: 'ما الذي يهدده؟',
                icon: Icons.warning_amber,
                color: site.color,
                items: site.threats,
              ),
              _Section(
                title: 'كيف تساعد في حمايته؟',
                icon: Icons.volunteer_activism_outlined,
                color: site.color,
                items: site.howToHelp,
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                onPressed: () => openLink(context, mapUri(site.mapQuery)),
                icon: const Icon(Icons.map_outlined),
                label: const Text('افتح الموقع على الخريطة'),
              ),
              const SizedBox(height: 8),
              TextButton.icon(
                onPressed: () => openLink(context, Uri.parse(site.sourceUrl)),
                icon: const Icon(Icons.link),
                label: Text('المصدر: ${site.sourceName}'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoTag extends StatelessWidget {
  final IconData icon;
  final String text;
  const _InfoTag({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: scheme.primary),
          const SizedBox(width: 6),
          Flexible(child: Text(text)),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color color;
  final List<String> items;

  const _Section({
    required this.title,
    required this.icon,
    required this.color,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          for (final item in items)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 5),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 9),
                    child: Container(
                      width: 7,
                      height: 7,
                      decoration: BoxDecoration(
                        color: color,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(item, style: const TextStyle(height: 1.6)),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
