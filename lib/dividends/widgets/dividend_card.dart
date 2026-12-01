import 'package:stock_check/_lib.dart';

Color dividendStatusColor(DividendItem d, DateTime today) {
  switch (d.window) {
    case DividendWindow.open:
      final left = d.daysLeftOn(today);
      // Amber when the last day to buy is today or tomorrow.
      return left != null && left <= 1 ? AppColors.warn : AppColors.good;
    case DividendWindow.toBePaid:
      return AppColors.results;
    case DividendWindow.paid:
      return AppColors.macro;
  }
}

String _date(DateTime? d) => d == null ? 'TBA' : shortDate(d);

/// Company, amount and status pill. Shared by the home list and the full list.
class DividendHeader extends StatelessWidget {
  const DividendHeader({
    super.key,
    required this.dividend,
    required this.today,
  });

  final DividendItem dividend;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final subtitle = [
      ' per share',
      if (dividend.type != null) dividend.type!,
      if (dividend.sector != null) dividend.sector!,
    ].join(' · ');

    return Row(
      children: [
        TickerAvatar(ticker: dividend.ticker, size: 38),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                dividend.companyName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w700,
                  color: p.textPrimary,
                ),
              ),
              const SizedBox(height: 1),
              Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: dividend.amountLabel,
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        color: p.textPrimary,
                      ),
                    ),
                    TextSpan(text: subtitle),
                  ],
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 13, color: p.textSecondary),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Pill(
          text: dividend.countdownOn(today),
          color: dividendStatusColor(dividend, today),
        ),
      ],
    );
  }
}

/// Compact row for the home screen: header plus the three key dates.
class DividendRow extends StatelessWidget {
  const DividendRow({super.key, required this.dividend, required this.today});

  final DividendItem dividend;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      child: Column(
        children: [
          DividendHeader(dividend: dividend, today: today),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(vertical: 10),
            decoration: BoxDecoration(
              color: p.background,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                _DateCell(
                  label: 'Last day to buy',
                  date: dividend.lastDayToBuy,
                  highlight: dividend.window == DividendWindow.open
                      ? dividendStatusColor(dividend, today)
                      : null,
                ),
                _divider(p),
                _DateCell(
                  label: 'Qualification',
                  date: dividend.qualificationDate,
                ),
                _divider(p),
                _DateCell(
                  label: 'Payment',
                  date: dividend.paymentDate,
                  highlight: dividend.window == DividendWindow.toBePaid
                      ? dividendStatusColor(dividend, today)
                      : null,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _divider(Palette p) =>
      Container(width: 0.8, height: 30, color: p.separator);
}

class _DateCell extends StatelessWidget {
  const _DateCell({required this.label, required this.date, this.highlight});

  final String label;
  final DateTime? date;
  final Color? highlight;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Expanded(
      child: Column(
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: p.textSecondary,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            _date(date),
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: highlight ?? p.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

/// Full card for the "all dividends" page, with every date we have.
class DividendDetailCard extends StatelessWidget {
  const DividendDetailCard({
    super.key,
    required this.dividend,
    required this.today,
  });

  final DividendItem dividend;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final d = dividend;
    final rows = <(IconData, String, String, bool)>[
      (
        CupertinoIcons.cart_fill,
        'Last day to buy',
        _date(d.lastDayToBuy),
        d.window == DividendWindow.open,
      ),
      (
        CupertinoIcons.checkmark_seal_fill,
        'Qualification date',
        _date(d.qualificationDate),
        false,
      ),
      if (d.closureDate != null)
        (
          CupertinoIcons.lock_fill,
          'Closure of register',
          _date(d.closureDate),
          false,
        ),
      (
        CupertinoIcons.money_dollar_circle_fill,
        'Payment date',
        _date(d.paymentDate),
        d.window == DividendWindow.toBePaid,
      ),
      if (d.agmDate != null)
        (CupertinoIcons.person_3_fill, 'AGM', _date(d.agmDate), false),
      if (d.registrar != null)
        (
          CupertinoIcons.person_crop_rectangle_fill,
          'Registrar',
          d.registrar!,
          false,
        ),
    ];

    return SurfaceCard(
      child: Column(
        children: [
          DividendHeader(dividend: d, today: today),
          const SizedBox(height: 10),
          for (final (icon, label, value, emphasise) in rows)
            Padding(
              padding: const EdgeInsets.only(top: 9),
              child: Row(
                children: [
                  Icon(icon, size: 16, color: p.textSecondary),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      label,
                      style: TextStyle(fontSize: 14, color: p.textSecondary),
                    ),
                  ),
                  Flexible(
                    child: Text(
                      value,
                      textAlign: TextAlign.right,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: emphasise
                            ? dividendStatusColor(d, today)
                            : p.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          if (d.source != null) ...[
            const SizedBox(height: 12),
            Divider(height: 1, thickness: 0.6, color: p.separator),
            const SizedBox(height: 10),
            _SourceLink(source: d.source!, url: d.sourceUrl),
          ],
        ],
      ),
    );
  }
}

/// PRD: every figure links to its source.
class _SourceLink extends StatelessWidget {
  const _SourceLink({required this.source, this.url});

  final String source;
  final String? url;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final text = Row(
      children: [
        Icon(CupertinoIcons.doc_text, size: 14, color: p.textSecondary),
        const SizedBox(width: 6),
        Text(
          'Source: ',
          style: TextStyle(fontSize: 12.5, color: p.textSecondary),
        ),
        Flexible(
          child: Text(
            source,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: url == null ? p.textSecondary : p.accent,
            ),
          ),
        ),
        if (url != null) ...[
          const SizedBox(width: 4),
          Icon(CupertinoIcons.arrow_up_right, size: 12, color: p.accent),
        ],
      ],
    );
    if (url == null) return text;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => ExternalLinks.open(url!),
      child: text,
    );
  }
}

/// Grey placeholder rows while the calendar loads.
class DividendSkeleton extends StatelessWidget {
  const DividendSkeleton({super.key, this.rows = 3});

  final int rows;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    Widget bar(double w, double h) => Container(
      width: w,
      height: h,
      decoration: BoxDecoration(
        color: p.selection,
        borderRadius: BorderRadius.circular(6),
      ),
    );
    return Column(
      children: [
        for (var i = 0; i < rows; i++)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
            child: Column(
              children: [
                Row(
                  children: [
                    bar(38, 38),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        bar(120, 14),
                        const SizedBox(height: 6),
                        bar(80, 11),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                bar(double.infinity, 48),
              ],
            ),
          ),
      ],
    );
  }
}

/// Error or empty message with an optional retry button.
class DividendMessage extends StatelessWidget {
  const DividendMessage({
    super.key,
    required this.icon,
    required this.message,
    this.onRetry,
  });

  final IconData icon;
  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Icon(icon, size: 28, color: p.textSecondary),
          const SizedBox(height: 8),
          Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 14, color: p.textSecondary),
          ),
          if (onRetry != null) ...[
            const SizedBox(height: 10),
            CupertinoButton(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              minimumSize: const Size(0, 34),
              color: p.accent.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(20),
              onPressed: onRetry,
              child: Text(
                'Try again',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: p.accent,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Home-screen card: the first few dividends, with loading / error / empty.
class DividendPreviewCard extends StatelessWidget {
  const DividendPreviewCard({
    super.key,
    required this.items,
    required this.today,
    this.isLoading = false,
    this.error,
    this.onRetry,
  });

  final List<DividendItem> items;
  final DateTime today;
  final bool isLoading;
  final String? error;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);

    final Widget child;
    if (items.isEmpty && isLoading) {
      child = const DividendSkeleton();
    } else if (items.isEmpty && error != null) {
      child = DividendMessage(
        icon: CupertinoIcons.wifi_exclamationmark,
        message: error!,
        onRetry: onRetry,
      );
    } else if (items.isEmpty) {
      child = const DividendMessage(
        icon: CupertinoIcons.calendar,
        message: 'No open dividends right now.',
      );
    } else {
      child = Column(
        children: [
          for (var i = 0; i < items.length; i++) ...[
            DividendRow(dividend: items[i], today: today),
            if (i < items.length - 1)
              Divider(
                height: 1,
                thickness: 0.6,
                indent: 16,
                color: p.separator,
              ),
          ],
        ],
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: SurfaceCard(padding: EdgeInsets.zero, child: child),
    );
  }
}
