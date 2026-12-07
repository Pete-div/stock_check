import 'package:stock_check/_lib.dart';

/// Today (PRD feature 6), fed by `GET home`: market status and pulse,
/// today's filings, dividends, top movers, followed companies, this week,
/// news and something to learn.
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key, required this.onOpenTab});

  final ValueChanged<int> onOpenTab;

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  /// Re-evaluates the market phase (pre-open 9:30, open 10:00, close 16:00)
  /// without refetching.
  Timer? _clock;

  @override
  void initState() {
    super.initState();
    _clock = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted) setState(() {});
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) FirebaseApi.instance.promptIfNeeded(context);
    });
  }

  @override
  void dispose() {
    _clock?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vm = ref.watch(homeViewModelProvider);
    final home = vm.home;
    final now = DateTime.now();
    final status =
        home?.market.statusAt(now.toUtc()) ?? ngxSessionStatus(now.toUtc());
    final today = home?.market.date ?? dateOnly(now);
    final onOpenTab = widget.onOpenTab;

    return CustomScrollView(
      physics: const AlwaysScrollableScrollPhysics(
        parent: BouncingScrollPhysics(),
      ),
      slivers: [
        const LargeTitleBar(title: 'Today'),
        CupertinoSliverRefreshControl(onRefresh: vm.load),
        SliverToBoxAdapter(
          child: _DateLine(date: now, status: status),
        ),
        SliverToBoxAdapter(
          child: MarketPulseCard(
            pulse: home?.marketPulse,
            marketUrl: home?.ngxMarketUrl,
          ),
        ),
        if (home == null && vm.error != null)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
              child: SurfaceCard(
                padding: EdgeInsets.zero,
                child: DividendMessage(
                  icon: CupertinoIcons.wifi_exclamationmark,
                  message: vm.error!,
                  onRetry: vm.load,
                ),
              ),
            ),
          )
        else if (home == null)
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.only(top: 40),
              child: CupertinoActivityIndicator(radius: 12),
            ),
          )
        else ...[
          const SliverToBoxAdapter(
            child: BannerAdWidget(padding: EdgeInsets.only(top: 20)),
          ),
          const SliverToBoxAdapter(
            child: SectionHeader(title: "Today's filings"),
          ),
          SliverToBoxAdapter(child: _FilingsList(filings: home.todaysFilings)),
          SliverToBoxAdapter(
            child: SectionHeader(
              title: 'Dividends',
              action: 'View all',
              onAction: () => Constant.sendToNext(context, Routes.dividends),
            ),
          ),
          SliverToBoxAdapter(
            child: DividendPreviewCard(
              items: home.dividends.take(3).toList(),
              today: today,
            ),
          ),
          if (home.topMovers != null &&
              (home.topMovers!.gainers.isNotEmpty ||
                  home.topMovers!.losers.isNotEmpty)) ...[
            const SliverToBoxAdapter(child: SectionHeader(title: 'Top movers')),
            SliverToBoxAdapter(
              child: TopMoversCard(
                movers: home.topMovers!,
                delayNote: home.marketPulse?.delayNote,
              ),
            ),
          ],
          SliverToBoxAdapter(
            child: SectionHeader(
              title: 'Your companies',
              action: home.yourCompanies == null ? null : 'Edit',
              onAction: () => onOpenTab(1),
            ),
          ),
          SliverToBoxAdapter(
            child: _FollowedCarousel(companies: home.yourCompanies),
          ),
          if (home.thisWeek.isNotEmpty) ...[
            SliverToBoxAdapter(
              child: SectionHeader(
                title: 'This week',
                action: 'Calendar',
                onAction: () => onOpenTab(2),
              ),
            ),
            SliverToBoxAdapter(child: _ThisWeek(events: home.thisWeek)),
          ],
          if (home.news.isNotEmpty) ...[
            const SliverToBoxAdapter(child: SectionHeader(title: 'News')),
            SliverToBoxAdapter(child: NewsList(news: home.news)),
          ],
        ],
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
  const _DateLine({required this.date, required this.status});

  final DateTime date;
  final ({MarketPhase phase, String label}) status;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final color = switch (status.phase) {
      MarketPhase.open => AppColors.good,
      MarketPhase.preOpen => AppColors.warn,
      MarketPhase.closed => p.textSecondary,
    };
    // Date and market status on separate lines: the API's closed label
    // ("NGX closed · opens Wed 2 Dec, 10:00 am WAT") is too long to share one.
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            longDate(date),
            style: TextStyle(
              color: p.textSecondary,
              fontSize: 15,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Container(
                width: 7,
                height: 7,
                decoration: BoxDecoration(shape: BoxShape.circle, color: color),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  status.label,
                  style: TextStyle(
                    color: color,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _FilingsList extends StatelessWidget {
  const _FilingsList({required this.filings});

  final List<TodaysFiling> filings;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    if (filings.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(horizontal: 16),
        child: SurfaceCard(
          padding: EdgeInsets.zero,
          child: DividendMessage(
            icon: CupertinoIcons.doc_text,
            message:
                'No filings yet today. Results, dividends and AGM notices appear here as companies file them.',
          ),
        ),
      );
    }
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

  final TodaysFiling filing;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: filing.url == null ? null : () => ExternalLinks.open(filing.url!),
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
                                filing.companyName,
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
                              text: filing.typeLabel,
                              color: filing.type.color,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      if (filing.filedAt != null)
                        Text(
                          timeAgo(filing.filedAt!),
                          style: TextStyle(
                            fontSize: 13,
                            color: p.textSecondary,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    filing.title,
                    style: TextStyle(
                      fontSize: 14,
                      height: 1.35,
                      fontWeight: FontWeight.w600,
                      color: p.textPrimary,
                    ),
                  ),
                  if (filing.summary != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      filing.summary!,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 14,
                        height: 1.35,
                        color: p.textSecondary,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FollowedCarousel extends StatelessWidget {
  const _FollowedCarousel({required this.companies});

  /// Null when signed out.
  final List<FollowedCompanyItem>? companies;

  @override
  Widget build(BuildContext context) {
    final companies = this.companies;
    if (companies == null) return const _SignInToFollowCard();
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

  final FollowedCompanyItem company;

  static const _tests = ['Momentum', 'Quality', 'Dividends', 'Red flags'];

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final event = company.nextEvent;
    String? when;
    if (event?.date != null) {
      final days = daysBetween(DateTime.now(), event!.date!);
      when = days == 0
          ? 'Today'
          : days == 1
          ? 'Tomorrow'
          : shortDate(event.date!);
    }
    final change = company.changePercent;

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
                        [
                          company.ticker,
                          if (company.sector != null) company.sector!,
                        ].join(' · '),
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 12, color: p.textSecondary),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (company.hasNewsToday) ...[
              const SizedBox(height: 6),
              const Pill(text: 'News today', color: AppColors.results),
            ],
            const Spacer(),
            if (company.price != null)
              Row(
                children: [
                  Text(
                    formatPrice(company.price!),
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      color: p.textPrimary,
                    ),
                  ),
                  if (change != null) ...[
                    const SizedBox(width: 8),
                    Pill(
                      text: formatChange(change),
                      color: change >= 0 ? AppColors.good : AppColors.bad,
                    ),
                  ],
                ],
              ),
            if (company.buyPriceLabel != null)
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Text(
                  company.buyPriceLabel!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 12, color: p.textSecondary),
                ),
              ),
            if (company.reportCard != null) ...[
              const SizedBox(height: 10),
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
                            color:
                                company.reportCard!.grades[i]?.color ??
                                p.selection,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ),
                    ),
                    if (i < 3) const SizedBox(width: 4),
                  ],
                ],
              ),
            ],
            if (event != null) ...[
              const SizedBox(height: 10),
              Row(
                children: [
                  Icon(CupertinoIcons.calendar, size: 15, color: p.accent),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      when == null ? event.title : '${event.title} · $when',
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
          ],
        ),
      ),
    );
  }
}

/// Shown on Today when signed out.
class _SignInToFollowCard extends StatelessWidget {
  const _SignInToFollowCard();

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: SurfaceCard(
        onTap: () => Constant.sendToNext(context, Routes.signIn),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: p.accent.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(CupertinoIcons.star_fill, color: p.accent, size: 20),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Follow up to 10 companies',
                    style: TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w700,
                      color: p.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Sign in to see their report cards, next dates and your plan here.',
                    style: TextStyle(
                      fontSize: 13,
                      height: 1.35,
                      color: p.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(
              'Sign in',
              style: TextStyle(fontWeight: FontWeight.w700, color: p.accent),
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
  const _ThisWeek({required this.events});

  final List<WeekEvent> events;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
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
                if (event.detail != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    event.detail!,
                    style: TextStyle(fontSize: 13, color: p.textSecondary),
                  ),
                ],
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
    const term = LearnContent.termOfTheDay;
    const lesson = LearnContent.nextLesson;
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
