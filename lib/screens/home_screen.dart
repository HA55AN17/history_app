import 'package:flutter/material.dart';

import '../data/models.dart';
import '../services/score_store.dart';
import '../widgets/centered_body.dart';

class HomeScreen extends StatelessWidget {
  /// يُستدعى للانتقال إلى تبويب آخر (1 = تعلّم، 2 = فيديو، 3 = اللعبة).
  final ValueChanged<int> onNavigate;

  const HomeScreen({super.key, required this.onNavigate});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return SingleChildScrollView(
      child: CenteredBody(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // بطاقة الترحيب
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                gradient: LinearGradient(
                  begin: Alignment.topRight,
                  end: Alignment.bottomLeft,
                  colors: [scheme.primary, const Color(0xFF66BB6A)],
                ),
              ),
              child: Row(
                children: [
                  const Icon(Icons.public, size: 72, color: Colors.white),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'مرحبًا بك في عالم مستدام',
                          style: Theme.of(context)
                              .textTheme
                              .titleLarge
                              ?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'تعرّف على قضايا الاستدامة حول العالم، وكيف يمكننا '
                          'جميعًا أن نساهم في حلّها.',
                          style: Theme.of(context)
                              .textTheme
                              .bodyMedium
                              ?.copyWith(color: Colors.white),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // إحصائيات اللاعب
            ValueListenableBuilder<ScoreStats>(
              valueListenable: ScoreStore.stats,
              builder: (context, stats, _) {
                return Row(
                  children: [
                    Expanded(
                      child: _StatTile(
                        icon: Icons.emoji_events,
                        label: 'أفضل نتيجة',
                        value: '${stats.best} / 10',
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _StatTile(
                        icon: Icons.sports_esports,
                        label: 'عدد الألعاب',
                        value: '${stats.games}',
                      ),
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: 16),

            _FeatureCard(
              icon: Icons.menu_book,
              color: const Color(0xFF2E7D32),
              title: 'تعلّم',
              subtitle: 'قضايا الاستدامة في العالم وما يمكن فعله لمعالجتها.',
              onTap: () => onNavigate(1),
            ),
            _FeatureCard(
              icon: Icons.play_circle,
              color: const Color(0xFF0288D1),
              title: 'شاهد',
              subtitle: 'فيديو يوضّح أهمية الاستدامة ولماذا تهمّنا جميعًا.',
              onTap: () => onNavigate(2),
            ),
            _FeatureCard(
              icon: Icons.quiz,
              color: const Color(0xFFF9A825),
              title: 'العب',
              subtitle: 'اختبر معلوماتك بعشرة أسئلة واحصل على نتيجتك.',
              onTap: () => onNavigate(3),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _StatTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Row(
        children: [
          Icon(icon, color: scheme.primary, size: 30),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: Theme.of(context).textTheme.bodySmall),
                Text(
                  value,
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FeatureCard extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _FeatureCard({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 28,
                  backgroundColor: color.withValues(alpha: 0.15),
                  child: Icon(icon, color: color, size: 30),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: Theme.of(context)
                            .textTheme
                            .titleMedium
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 4),
                      Text(subtitle),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_left),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
