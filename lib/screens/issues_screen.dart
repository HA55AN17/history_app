import 'package:flutter/material.dart';

import '../data/issues.dart';
import '../data/models.dart';
import '../widgets/centered_body.dart';

/// قائمة قضايا الاستدامة. تتحول إلى شبكة من عمودين على الشاشات العريضة.
class IssuesScreen extends StatelessWidget {
  const IssuesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final twoColumns = constraints.maxWidth >= 640;
        final cards = [
          for (final issue in kIssues)
            _IssueCard(
              issue: issue,
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => IssueDetailScreen(issue: issue),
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
                          width: (constraints.maxWidth.clamp(0, 960) - 32 - 12) / 2,
                          child: c,
                        ),
                    ],
                  )
                : Column(
                    children: [
                      for (final c in cards)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12),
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

class _IssueCard extends StatelessWidget {
  final SustainabilityIssue issue;
  final VoidCallback onTap;

  const _IssueCard({required this.issue, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Theme.of(context).colorScheme.surface,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 26,
                    backgroundColor: issue.color.withValues(alpha: 0.15),
                    child: Icon(issue.icon, color: issue.color, size: 28),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      issue.title,
                      style: Theme.of(context)
                          .textTheme
                          .titleMedium
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                  ),
                  const Icon(Icons.chevron_left),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                issue.summary,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// تفاصيل قضية: ما المشكلة، حقائق، ما يمكن فعله عالميًا وفرديًا.
class IssueDetailScreen extends StatelessWidget {
  final SustainabilityIssue issue;

  const IssueDetailScreen({super.key, required this.issue});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(issue.title)),
      body: SingleChildScrollView(
        child: CenteredBody(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: issue.color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  children: [
                    Icon(issue.icon, size: 64, color: issue.color),
                    const SizedBox(height: 12),
                    Text(issue.summary, style: const TextStyle(height: 1.6)),
                  ],
                ),
              ),
              _Section(
                title: 'حقائق مهمة',
                icon: Icons.lightbulb_outline,
                color: issue.color,
                items: issue.facts,
              ),
              _Section(
                title: 'ما يمكن فعله عالميًا',
                icon: Icons.public,
                color: issue.color,
                items: issue.globalActions,
              ),
              _Section(
                title: 'ما يمكنني فعله أنا',
                icon: Icons.person_outline,
                color: issue.color,
                items: issue.personalActions,
              ),
            ],
          ),
        ),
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
      padding: const EdgeInsets.only(top: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color),
              const SizedBox(width: 8),
              Text(
                title,
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 8),
          for (final item in items)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Icon(Icons.check_circle, size: 18, color: color),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(item, style: const TextStyle(height: 1.5)),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
