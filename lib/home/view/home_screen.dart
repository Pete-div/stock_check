import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../config/external_links.dart';
import '../data/dividends.dart';
import '../data/sample_data.dart';
import '../theme/app_theme.dart';
import '../utils/dates.dart';
import '../widgets/common.dart';
import '../widgets/dividend_card.dart';
import 'dividends_screen.dart';

/// Daily home screen (PRD feature 6): market link-out, today's filings,
/// open dividends, followed companies, this week's dates and something to learn. No prices.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.onOpenTab});

  final ValueChanged<int> onOpenTab;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final session = ngxSessionStatus(now.toUtc());

    return CustomScrollView(
      slivers: [
        const LargeTitleBar(title: 'Today'),
        SliverToBoxAdapter(
          child: _DateLine(date: now, session: session),
        ),
        const SliverToBoxAdapter(child: _MarketLinkCard()),
        SliverToBoxAdapter(
          child: SectionHeader(
            title: "Today's filings",
            badge: 'Sample',
            action: 'See all',
            onAction: () => showComingSoon(context, 'The full filings feed'),
          ),
        ),
        const SliverToBoxAdapter(child: _FilingsList()),
        SliverToBoxAdapter(
          child: SectionHeader(
            title: 'Dividends',
            badge: 'Sample',
            action: 'View all',
            onAction: () => Navigator.of(
              context,
            ).push(CupertinoPageRoute(builder: (_) => const DividendsScreen())),
          ),
        ),
        const SliverToBoxAdapter(child: _DividendsPreview()),
        SliverToBoxAdapter(
          child: SectionHeader(
            title: 'Your companies',
            action: 'Edit',
            onAction: () => onOpenTab(1),
          ),
        ),
        const SliverToBoxAdapter(child: _FollowedCarousel()),
        SliverToBoxAdapter(
          child: SectionHeader(
            title: 'This week',
            action: 'Calendar',
            onAction: () => onOpenTab(2),
          ),
        ),
        const SliverToBoxAdapter(child: _ThisWeek()),
        const SliverToBoxAdapter(
          child: SectionHeader(title: 'Learn something'),
        ),
        SliverToBoxAdapter(child: _LearnCards(onOpenLearn: () => onOpenTab(3))),
        const SliverToBoxAdapter(child: _Footer()),
        const TabBarSpacer(),
      ],
    );
  }
}

class _DateLine extends StatelessWidget {
  const _DateLine({required this.date, required this.session});

  final DateTime date;
  final ({bool open, String label}) session;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
      child: Row(
        children: [
          Text(
            longDate(date),
            style: TextStyle(
              color: p.textSecondary,
              fontSize: 15,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(width: 10),
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: session.open ? AppColors.good : p.textSecondary,
            ),
          ),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              session.label,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: session.open ? AppColors.good : p.textSecondary,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// "See today's market" link-out. The app never shows prices itself.
class _MarketLinkCard extends StatelessWidget {
  const _MarketLinkCard();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Pressable(
        onTap: () => ExternalLinks.open(ExternalLinks.marketSummary),
        child: Container(
          padding: const EdgeInsets.fromLTRB(18, 18, 16, 18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF0E8F5B), AppColors.brandDeep],
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.brand.withValues(alpha: 0.3),
                blurRadius: 24,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  CupertinoIcons.chart_bar_alt_fill,
                  color: Colors.white,
                  size: 22,
                ),
              ),
              const SizedBox(width: 14),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "See today's market",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: 3),
                    Text(
                      'Index levels, gainers and losers on the NGX website',
                      style: TextStyle(
                        color: Color(0xD9FFFFFF),
                        fontSize: 13.5,
                      ),
                    ),
                    SizedBox(height: 6),
                    Text(
                      'Opens external site',
                      style: TextStyle(
                        color: Color(0x99FFFFFF),
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                width: 34,
                height: 34,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  CupertinoIcons.arrow_up_right,
                  color: AppColors.brand,
                  size: 16,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FilingsList extends StatelessWidget {
  const _FilingsList();

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    const filings = SampleData.filings;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: SurfaceCard(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Column(
          children: [
            for (var i = 0; i < filings.length; i++) ...[
              _FilingRow(filing: filings[i]),
              if (i < filings.length - 1)
                Divider(
                  height: 1,
                  thickness: 0.6,
                  indent: 72,
                  color: p.separator,
                ),
            ],
          ],
        ),
      ),
    );
  }
}

class _FilingRow extends StatelessWidget {
  const _FilingRow({required this.filing});

  final Filing filing;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => showComingSoon(context, 'The ${filing.company} filing page'),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TickerAvatar(ticker: filing.ticker),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Row(
                          children: [
                            Flexible(
                              child: Text(
                                filing.company,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 15.5,
                                  fontWeight: FontWeight.w700,
                                  color: p.textPrimary,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Pill(
                              text: filing.type.label,
                              color: filing.type.color,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        filing.time,
                        style: TextStyle(fontSize: 13, color: p.textSecondary),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    filing.headline,
                    style: TextStyle(
                      fontSize: 14,
                      height: 1.35,
                      color: p.textSecondary,
                    ),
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

/// The three open dividends with the soonest last day to buy.
class _DividendsPreview extends StatelessWidget {
  const _DividendsPreview();

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final today = DateTime.now();
    final open = SampleDividends.open().take(3).toList();
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: SurfaceCard(
        padding: EdgeInsets.zero,
        child: Column(
          children: [
            for (var i = 0; i < open.length; i++) ...[
              DividendRow(dividend: open[i], today: today),
              if (i < open.length - 1)
                Divider(
                  height: 1,
                  thickness: 0.6,
                  indent: 16,
                  color: p.separator,
                ),
            ],
          ],
        ),
      ),
    );
  }
}

class _FollowedCarousel extends StatelessWidget {
  const _FollowedCarousel();

  @override
  Widget build(BuildContext context) {
    final companies = SampleData.followed;
    return SizedBox(
      height: 176,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: companies.length + 1,
        separatorBuilder: (_, _) => const SizedBox(width: 12),
        itemBuilder: (context, i) => i < companies.length
            ? _CompanyCard(company: companies[i])
            : _FollowMoreCard(followed: companies.length),
      ),
    );
  }
}

class _CompanyCard extends StatelessWidget {
  const _CompanyCard({required this.company});

  final FollowedCompany company;

  static const _tests = ['Momentum', 'Quality', 'Dividends', 'Red flags'];

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final days = dateOnly(
      company.nextDate,
    ).difference(dateOnly(DateTime.now())).inDays;
    final when = days == 0
        ? 'Today'
        : days == 1
        ? 'Tomorrow'
        : shortDate(company.nextDate);

    return SizedBox(
      width: 232,
      child: SurfaceCard(
        onTap: () => showComingSoon(context, 'The ${company.name} report card'),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                TickerAvatar(ticker: company.ticker, size: 36),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        company.name,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: p.textPrimary,
                        ),
                      ),
                      Text(
                        '${company.ticker} · ${company.sector}',
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 12, color: p.textSecondary),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const Spacer(),
            Text(
              'REPORT CARD',
              style: TextStyle(
                fontSize: 10.5,
                letterSpacing: 0.8,
                fontWeight: FontWeight.w700,
                color: p.textSecondary,
              ),
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                for (var i = 0; i < 4; i++) ...[
                  Expanded(
                    child: Tooltip(
                      message: _tests[i],
                      child: Container(
                        height: 8,
                        decoration: BoxDecoration(
                          color: company.grades[i].color,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ),
                  ),
                  if (i < 3) const SizedBox(width: 4),
                ],
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(CupertinoIcons.calendar, size: 15, color: p.accent),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    '${company.nextEvent} · $when',
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: p.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _FollowMoreCard extends StatelessWidget {
  const _FollowMoreCard({required this.followed});

  final int followed;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return SizedBox(
      width: 140,
      child: SurfaceCard(
        onTap: () => showComingSoon(context, 'Following companies'),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: p.accent.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(CupertinoIcons.plus, color: p.accent),
            ),
            const SizedBox(height: 10),
            Text(
              'Follow a company',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: p.textPrimary,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              '$followed of 10 used',
              style: TextStyle(fontSize: 12, color: p.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}

class _ThisWeek extends StatelessWidget {
  const _ThisWeek();

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final events = SampleData.thisWeek;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: SurfaceCard(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Column(
          children: [
            for (var i = 0; i < events.length; i++) ...[
              _EventRow(event: events[i]),
              if (i < events.length - 1)
                Divider(
                  height: 1,
                  thickness: 0.6,
                  indent: 76,
                  color: p.separator,
                ),
            ],
          ],
        ),
      ),
    );
  }
}

class _EventRow extends StatelessWidget {
  const _EventRow({required this.event});

  final WeekEvent event;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 11, 16, 11),
      child: Row(
        children: [
          Container(
            width: 46,
            padding: const EdgeInsets.symmetric(vertical: 6),
            decoration: BoxDecoration(
              color: event.color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                Text(
                  weekdayShort(event.date).toUpperCase(),
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.5,
                    color: event.color,
                  ),
                ),
                Text(
                  '${event.date.day}',
                  style: TextStyle(
                    fontSize: 19,
                    height: 1.1,
                    fontWeight: FontWeight.w800,
                    color: event.color,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  event.title,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: p.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  event.detail,
                  style: TextStyle(fontSize: 13, color: p.textSecondary),
                ),
              ],
            ),
          ),
          Icon(event.icon, size: 18, color: event.color.withValues(alpha: 0.8)),
        ],
      ),
    );
  }
}

class _LearnCards extends StatelessWidget {
  const _LearnCards({required this.onOpenLearn});

  final VoidCallback onOpenLearn;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    const term = SampleData.termOfTheDay;
    const lesson = SampleData.nextLesson;
    final progress = (lesson.number - 1) / lesson.total;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          SurfaceCard(
            onTap: onOpenLearn,
            child: Row(
              children: [
                SizedBox.square(
                  dimension: 52,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      SizedBox.expand(
                        child: CircularProgressIndicator(
                          value: progress,
                          strokeWidth: 4.5,
                          strokeCap: StrokeCap.round,
                          color: p.accent,
                          backgroundColor: p.selection,
                        ),
                      ),
                      Text(
                        '${lesson.number}',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: p.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'CONTINUE · LESSON ${lesson.number} OF ${lesson.total}',
                        style: TextStyle(
                          fontSize: 10.5,
                          letterSpacing: 0.8,
                          fontWeight: FontWeight.w700,
                          color: p.accent,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        lesson.title,
                        style: TextStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w700,
                          color: p.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${lesson.minutes} min · 3-question quiz',
                        style: TextStyle(fontSize: 13, color: p.textSecondary),
                      ),
                    ],
                  ),
                ),
                Icon(
                  CupertinoIcons.chevron_right,
                  size: 16,
                  color: p.textSecondary,
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          SurfaceCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      CupertinoIcons.lightbulb_fill,
                      size: 16,
                      color: AppColors.warn,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'TERM OF THE DAY',
                      style: TextStyle(
                        fontSize: 10.5,
                        letterSpacing: 0.8,
                        fontWeight: FontWeight.w700,
                        color: p.textSecondary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  term.term,
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.3,
                    color: p.textPrimary,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  term.meaning,
                  style: TextStyle(
                    fontSize: 14.5,
                    height: 1.4,
                    color: p.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Footer extends StatelessWidget {
  const _Footer();

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 28, 24, 8),
      child: Column(
        children: [
          Text(
            AppInfo.disclaimer,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12.5, color: p.textSecondary),
          ),
          const SizedBox(height: 4),
          GestureDetector(
            onTap: () => showComingSoon(context, 'Error reporting'),
            child: Text(
              'Report an error',
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: p.accent,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
