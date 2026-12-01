import 'package:flutter/cupertino.dart';

import '../theme/app_theme.dart';
import '../widgets/common.dart';

// Shells for the other tabs. Each lists what the PRD says will live there.

class CompaniesTab extends StatelessWidget {
  const CompaniesTab({super.key});

  @override
  Widget build(BuildContext context) => const _PlannedTab(
    title: 'Companies',
    icon: CupertinoIcons.briefcase_fill,
    blurb: 'Profiles and report cards for 50 NGX companies.',
    points: [
      'What each company does and how it makes money',
      'Four-test report card from the latest results',
      'P/E and dividend-yield calculator using the price you saw',
    ],
  );
}

class CalendarTab extends StatelessWidget {
  const CalendarTab({super.key});

  @override
  Widget build(BuildContext context) => const _PlannedTab(
    title: 'Calendar',
    icon: CupertinoIcons.calendar,
    blurb: 'Every event that affects shareholders, in one place.',
    points: [
      'Dividends with the last day to buy (T+1)',
      'AGMs, bonus and rights issues, results dates',
      'Upcoming 60 days, past 90 days, or followed only',
    ],
  );
}

class LearnTab extends StatelessWidget {
  const LearnTab({super.key});

  @override
  Widget build(BuildContext context) => const _PlannedTab(
    title: 'Learn',
    icon: CupertinoIcons.book_fill,
    blurb: 'Seven 5-minute lessons with real NGX examples.',
    points: [
      'From "what is a share" to making a plan',
      'A 3-question quiz after each lesson',
      'Glossary for every term used in the app',
    ],
  );
}

class SearchTab extends StatelessWidget {
  const SearchTab({super.key});

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        const LargeTitleBar(title: 'Search'),
        const SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.fromLTRB(16, 4, 16, 0),
            child: CupertinoSearchTextField(
              placeholder: 'Companies, tickers, lessons',
            ),
          ),
        ),
        const SliverToBoxAdapter(child: SectionHeader(title: 'Try')),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final s in [
                  'NASCON',
                  'Banks',
                  'Dividends',
                  'What is EPS?',
                  'Rights issue',
                ])
                  _Suggestion(text: s),
              ],
            ),
          ),
        ),
        const TabBarSpacer(),
      ],
    );
  }
}

class _Suggestion extends StatelessWidget {
  const _Suggestion({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
      decoration: BoxDecoration(
        color: p.card,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: TextStyle(fontWeight: FontWeight.w600, color: p.textPrimary),
      ),
    );
  }
}

class _PlannedTab extends StatelessWidget {
  const _PlannedTab({
    required this.title,
    required this.icon,
    required this.blurb,
    required this.points,
  });

  final String title;
  final IconData icon;
  final String blurb;
  final List<String> points;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return CustomScrollView(
      slivers: [
        LargeTitleBar(title: title),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: SurfaceCard(
              padding: const EdgeInsets.all(22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: p.accent.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Icon(icon, color: p.accent, size: 26),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    blurb,
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.3,
                      color: p.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 14),
                  for (final point in points)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(top: 2),
                            child: Icon(
                              CupertinoIcons.checkmark_circle_fill,
                              size: 17,
                              color: p.accent,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              point,
                              style: TextStyle(
                                fontSize: 15,
                                height: 1.35,
                                color: p.textSecondary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  const SizedBox(height: 6),
                  const Pill(text: 'Coming next', color: AppColors.warn),
                ],
              ),
            ),
          ),
        ),
        const TabBarSpacer(),
      ],
    );
  }
}
