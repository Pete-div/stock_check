import 'package:flutter/cupertino.dart';

import '../data/dividends.dart';
import '../theme/app_theme.dart';
import '../utils/dates.dart';
import 'common.dart';

Color dividendStatusColor(Dividend d, DateTime today) {
  switch (d.statusOn(today)) {
    case DividendStatus.open:
      // Amber when the last day to buy is today or tomorrow.
      return daysBetween(today, d.lastDayToBuy) <= 1
          ? AppColors.warn
          : AppColors.good;
    case DividendStatus.awaitingPayment:
      return AppColors.results;
    case DividendStatus.paid:
      return AppColors.macro;
  }
}

/// Company, amount and status pill. Shared by the home list and the full list.
class DividendHeader extends StatelessWidget {
  const DividendHeader({
    super.key,
    required this.dividend,
    required this.today,
  });

  final Dividend dividend;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Row(
      children: [
        TickerAvatar(ticker: dividend.ticker, size: 38),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                dividend.company,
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
                    TextSpan(text: ' per share · ${dividend.kind.label}'),
                  ],
                ),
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

  final Dividend dividend;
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
                  highlight: dividendStatusColor(dividend, today),
                ),
                _divider(p),
                _DateCell(
                  label: 'Qualification',
                  date: dividend.qualificationDate,
                ),
                _divider(p),
                _DateCell(label: 'Payment', date: dividend.paymentDate),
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
  final DateTime date;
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
            shortDate(date),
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

/// Full card for the "all dividends" page, with every date and the registrar.
class DividendDetailCard extends StatelessWidget {
  const DividendDetailCard({
    super.key,
    required this.dividend,
    required this.today,
  });

  final Dividend dividend;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final status = dividend.statusOn(today);
    final rows = <(IconData, String, String, bool)>[
      (
        CupertinoIcons.cart_fill,
        'Last day to buy',
        shortDate(dividend.lastDayToBuy),
        status == DividendStatus.open,
      ),
      (
        CupertinoIcons.checkmark_seal_fill,
        'Qualification date',
        shortDate(dividend.qualificationDate),
        false,
      ),
      (
        CupertinoIcons.lock_fill,
        'Closure of register',
        shortDate(dividend.closureOfRegister),
        false,
      ),
      (
        CupertinoIcons.money_dollar_circle_fill,
        'Payment date',
        shortDate(dividend.paymentDate),
        status == DividendStatus.awaitingPayment,
      ),
      (
        CupertinoIcons.person_crop_rectangle_fill,
        'Registrar',
        dividend.registrar ?? 'Named in the filing',
        false,
      ),
    ];

    return SurfaceCard(
      child: Column(
        children: [
          DividendHeader(dividend: dividend, today: today),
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
                  Text(
                    value,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: emphasise
                          ? dividendStatusColor(dividend, today)
                          : p.textPrimary,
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
