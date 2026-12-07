import 'package:stock_check/_lib.dart';

/// Every declared dividend from the API, filterable by window.
class DividendsScreen extends StatefulWidget {
  const DividendsScreen({super.key});

  @override
  State<DividendsScreen> createState() => _DividendsScreenState();
}

class _DividendsScreenState extends State<DividendsScreen> {
  @override
  void initState() {
    super.initState();
    // Asks to turn on push on every visit until the user enables it.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) FirebaseApi.instance.promptIfNeeded(context);
    });
  }

  @override
  Widget build(BuildContext context) => const _DividendsView();
}

class _DividendsView extends ConsumerWidget {
  const _DividendsView();

  static const _order = [
    DividendWindow.open,
    DividendWindow.toBePaid,
    DividendWindow.paid,
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vm = ref.watch(dividendViewModelProvider);
    final p = Palette.of(context);
    final calendar = vm.calendar;
    final windows = vm.filter == null ? _order : [vm.filter!];

    String segment(String label, DividendWindow? w) {
      if (calendar == null || w == null) return label;
      return '$label ${calendar.countFor(w)}';
    }

    return Scaffold(
      body: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        slivers: [
          CupertinoSliverNavigationBar(
            largeTitle: const Text('Dividends'),
            previousPageTitle: 'Today',
            transitionBetweenRoutes: false,
            backgroundColor: p.background.withValues(alpha: 0.78),
            border: null,
          ),
          CupertinoSliverRefreshControl(onRefresh: vm.load),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
              child: SizedBox(
                width: double.infinity,
                child: CupertinoSlidingSegmentedControl<int>(
                  groupValue: vm.filter == null ? -1 : vm.filter!.index,
                  onValueChanged: (i) => vm.setFilter(
                    i == null || i < 0 ? null : DividendWindow.values[i],
                  ),
                  children: {
                    -1: const _SegmentLabel('All'),
                    for (final w in _order)
                      w.index: _SegmentLabel(segment(w.label, w)),
                  },
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: _SettlementNote(
              text: calendar?.settlementNote.isNotEmpty == true
                  ? calendar!.settlementNote
                  : 'NGX trades settle the next business day (T+1). To '
                        'receive a dividend you must buy on or before the last '
                        'day to buy.',
            ),
          ),
          if (calendar == null)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
                child: SurfaceCard(
                  padding: EdgeInsets.zero,
                  child: vm.isLoading || vm.error == null
                      ? const DividendSkeleton(rows: 4)
                      : DividendMessage(
                          icon: CupertinoIcons.wifi_exclamationmark,
                          message: vm.error!,
                          onRetry: vm.load,
                        ),
                ),
              ),
            )
          else
            for (final w in windows) ..._section(context, vm, w),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 28, 24, 0),
              child: Text(
                AppInfo.disclaimer,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12.5, color: p.textSecondary),
              ),
            ),
          ),
          const TabBarSpacer(),
        ],
      ),
    );
  }

  List<Widget> _section(
    BuildContext context,
    DividendViewModel vm,
    DividendWindow window,
  ) {
    final p = Palette.of(context);
    final items = vm.calendar!.itemsIn(window);
    return [
      SliverToBoxAdapter(
        child: SectionHeader(
          title: window.label,
          badge: '${vm.calendar!.countFor(window)}',
        ),
      ),
      if (items.isEmpty)
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Text(
              'Nothing here right now.',
              style: TextStyle(color: p.textSecondary),
            ),
          ),
        )
      else
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          sliver: _withAds(
            count: items.length,
            itemBuilder: (i) =>
                DividendDetailCard(dividend: items[i], today: vm.today),
          ),
        ),
    ];
  }

  /// Dividends shown between banner ads.
  static const _adEvery = 4;

  /// A list with a banner ad first and another after every [_adEvery] items:
  /// ad, 4 cards, ad, 4 cards, ... Where ads aren't supported (web) it is
  /// just the cards.
  Widget _withAds({
    required int count,
    required Widget Function(int index) itemBuilder,
  }) {
    const gap = EdgeInsets.only(bottom: 12);
    if (!AdHelper.isSupported) {
      return SliverList.builder(
        itemCount: count,
        itemBuilder: (_, i) => Padding(padding: gap, child: itemBuilder(i)),
      );
    }

    const block = _adEvery + 1; // one ad + its cards
    final adCount = (count + _adEvery - 1) ~/ _adEvery;
    return SliverList.builder(
      itemCount: count + adCount,
      itemBuilder: (_, row) {
        final pos = row % block;
        if (pos == 0) return const BannerAdWidget(padding: gap);
        final index = (row ~/ block) * _adEvery + pos - 1;
        return Padding(padding: gap, child: itemBuilder(index));
      },
    );
  }
}

class _SegmentLabel extends StatelessWidget {
  const _SegmentLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Text(
      text,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
    ),
  );
}

class _SettlementNote extends StatelessWidget {
  const _SettlementNote({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: p.accent.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(CupertinoIcons.info_circle_fill, size: 18, color: p.accent),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                text,
                style: TextStyle(
                  fontSize: 13.5,
                  height: 1.4,
                  color: p.textPrimary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
