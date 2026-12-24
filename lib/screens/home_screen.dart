import 'package:flutter/material.dart';

import '../data/models.dart';
import '../data/questions.dart';
import '../services/score_store.dart';
import '../widgets/centered_body.dart';

class HomeScreen extends StatelessWidget {
  /// يُستدعى للانتقال إلى تبويب آخر (1 = المواقع، 2 = فيديو، 3 = اللعبة).
  final ValueChanged<int> onNavigate;

  const HomeScreen({super.key, required this.onNavigate});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: CenteredBody(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // بطاقة الترحيب: رسم البترا مع نص فوق تدرّج داكن ليبقى مقروءًا.
            ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: Stack(
                children: [
                  Positioned.fill(
                    child: Image.asset(
                      'assets/images/petra.png',
                      fit: BoxFit.cover,
                      excludeFromSemantics: true,
                    ),
                  ),
                  const Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Color(0x003B1710), Color(0xF03B1710)],
                          stops: [0.1, 0.72],
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 150, 20, 20),
                    child: SizedBox(
                      width: double.infinity,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'لكل حجر حكاية',
                            style: Theme.of(context)
                                .textTheme
                                .headlineSmall
                                ?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'اكتشف قصص المواقع الأثرية في الأردن، وتعلّم كيف '
                            'تساعد في حمايتها.',
                            style: Theme.of(context)
                                .textTheme
                                .bodyLarge
                                ?.copyWith(color: Colors.white, height: 1.5),
                          ),
                        ],
                      ),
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
                        value: '${stats.best}/$kQuestionsPerGame',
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
              icon: Icons.account_balance,
              color: const Color(0xFF9C432B),
              title: 'اكتشف المواقع',
              subtitle: 'ستة مواقع أثرية: قصتها وأهميتها وما يهددها.',
              onTap: () => onNavigate(1),
            ),
            _FeatureCard(
              icon: Icons.play_circle,
              color: const Color(0xFF3F7F93),
              title: 'شاهد الفيلم',
              subtitle: 'فيلم قصير بالعربية عن مدينة البترا.',
              onTap: () => onNavigate(2),
            ),
            _FeatureCard(
              icon: Icons.quiz,
              color: const Color(0xFFB7791F),
              title: 'العب واختبر معلوماتك',
              subtitle: 'عشرة أسئلة عن تاريخ الأردن، ثم تظهر نتيجتك.',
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
                const Icon(Icons.chevron_right),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
