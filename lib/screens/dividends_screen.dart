import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../data/dividends.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import '../widgets/dividend_card.dart';

enum _Filter { all, open, awaitingPayment, paid }

/// Every declared dividend, filterable by where it is in its life.
class DividendsScreen extends StatefulWidget {
  const DividendsScreen({super.key});

  @override
  State<DividendsScreen> createState() => _DividendsScreenState();
}

class _DividendsScreenState extends State<DividendsScreen> {
  _Filter _filter = _Filter.all;

  static const _sectionOrder = [
    DividendStatus.open,
    DividendStatus.awaitingPayment,
    DividendStatus.paid,
  ];

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final today = DateTime.now();
    final dividends = SampleDividends.all();

    List<Dividend> withStatus(DividendStatus s) {
      final list = dividends.where((d) => d.statusOn(today) == s).toList();
      // Open and awaiting: soonest first. Paid: most recent first.
      list.sort(
        (a, b) => switch (s) {
          DividendStatus.open => a.lastDayToBuy.compareTo(b.lastDayToBuy),
          DividendStatus.awaitingPayment => a.paymentDate.compareTo(
            b.paymentDate,
          ),
          DividendStatus.paid => b.paymentDate.compareTo(a.paymentDate),
        },
      );
      return list;
    }

    final statuses = switch (_filter) {
      _Filter.all => _sectionOrder,
      _Filter.open => [DividendStatus.open],
      _Filter.awaitingPayment => [DividendStatus.awaitingPayment],
      _Filter.paid => [DividendStatus.paid],
    };

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          CupertinoSliverNavigationBar(
            largeTitle: const Text('Dividends'),
            previousPageTitle: 'Today',
            transitionBetweenRoutes: false,
            backgroundColor: p.background.withValues(alpha: 0.78),
            border: null,
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
              child: SizedBox(
                width: double.infinity,
                child: CupertinoSlidingSegmentedControl<_Filter>(
                  groupValue: _filter,
                  onValueChanged: (f) => setState(() => _filter = f ?? _filter),
                  children: const {
                    _Filter.all: _SegmentLabel('All'),
                    _Filter.open: _SegmentLabel('Open'),
                    _Filter.awaitingPayment: _SegmentLabel('To be paid'),
                    _Filter.paid: _SegmentLabel('Paid'),
                  },
                ),
              ),
            ),
          ),
          const SliverToBoxAdapter(child: _HowDatesWork()),
          for (final status in statuses) ...[
            SliverToBoxAdapter(
              child: SectionHeader(
                title: status.label,
                badge: '${withStatus(status).length}',
              ),
            ),
            if (withStatus(status).isEmpty)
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
                sliver: SliverList.separated(
                  itemCount: withStatus(status).length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (_, i) => DividendDetailCard(
                    dividend: withStatus(status)[i],
                    today: today,
                  ),
                ),
              ),
          ],
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 28, 24, 0),
              child: Text(
                'Sample data. ${AppInfo.disclaimer}',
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
      style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600),
    ),
  );
}

/// One-line lesson so users read the dates correctly (PRD: each event teaches).
class _HowDatesWork extends StatelessWidget {
  const _HowDatesWork();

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
                'NGX trades settle the next business day (T+1). To receive a '
                'dividend you must buy on or before the last day to buy, which '
                'is the business day before the qualification date.',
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
