import 'package:stock_check/_lib.dart';

/// Green hero card: ASI, breadth and turnover, with a link to the full market.
/// Falls back to a plain "See today's market" link when there is no pulse.
class MarketPulseCard extends StatelessWidget {
  const MarketPulseCard({super.key, this.pulse, this.marketUrl});

  final MarketPulse? pulse;
  final String? marketUrl;

  static const _onCard = Colors.white;
  static const _onCardSoft = Color(0xD9FFFFFF);
  static const _onCardFaint = Color(0x99FFFFFF);

  @override
  Widget build(BuildContext context) {
    final url = marketUrl ?? ExternalLinks.marketSummary;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Pressable(
        onTap: () => ExternalLinks.open(url),
        child: Container(
          padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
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
          child: pulse == null ? _linkOnly() : _pulse(pulse!),
        ),
      ),
    );
  }

  Widget _linkOnly() => const Row(
    children: [
      Icon(CupertinoIcons.chart_bar_alt_fill, color: _onCard, size: 22),
      SizedBox(width: 14),
      Expanded(
        child: Text(
          "See today's market",
          style: TextStyle(
            color: _onCard,
            fontSize: 17,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      Icon(CupertinoIcons.arrow_up_right, color: _onCard, size: 18),
    ],
  );

  Widget _pulse(MarketPulse m) {
    final up = m.asiChangePercent >= 0;
    final total = m.advancers + m.decliners + m.unchanged;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'NGX ALL-SHARE INDEX',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: _onCardSoft,
                  fontSize: 11.5,
                  letterSpacing: 0.8,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Full market',
                    style: TextStyle(
                      color: _onCard,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(width: 4),
                  Icon(CupertinoIcons.arrow_up_right, color: _onCard, size: 12),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  formatIndex(m.asi),
                  style: const TextStyle(
                    color: _onCard,
                    fontSize: 32,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.8,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: up ? const Color(0x4D3DD68C) : const Color(0x4DE5484D),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '${up ? '▲' : '▼'} ${formatChange(m.asiChangePercent)}',
                  style: TextStyle(
                    color: up
                        ? const Color(0xFFB8F5D3)
                        : const Color(0xFFFFC9CB),
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        if (total > 0) ...[
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: SizedBox(
              height: 6,
              child: Row(
                children: [
                  if (m.advancers > 0)
                    Expanded(
                      flex: m.advancers,
                      child: Container(color: AppColors.mint),
                    ),
                  if (m.unchanged > 0)
                    Expanded(
                      flex: m.unchanged,
                      child: Container(color: _onCardFaint),
                    ),
                  if (m.decliners > 0)
                    Expanded(
                      flex: m.decliners,
                      child: Container(color: const Color(0xFFFF8A8E)),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 12,
            runSpacing: 4,
            children: [
              _breadth('▲ ${m.advancers} up', const Color(0xFFB8F5D3)),
              _breadth('▼ ${m.decliners} down', const Color(0xFFFFC9CB)),
              _breadth('${m.unchanged} flat', _onCardSoft),
            ],
          ),
          const SizedBox(height: 14),
        ],
        Row(
          children: [
            if (m.value != null) _stat('Value', formatCompactNaira(m.value!)),
            if (m.volume != null) _stat('Volume', formatCompact(m.volume!)),
            if (m.deals != null) _stat('Deals', formatCompact(m.deals!)),
          ],
        ),
        if (m.delayNote != null) ...[
          const SizedBox(height: 12),
          Text(
            m.delayNote!,
            style: const TextStyle(
              color: _onCardFaint,
              fontSize: 11.5,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ],
    );
  }

  Widget _breadth(String text, Color color) => Text(
    text,
    style: TextStyle(color: color, fontSize: 12.5, fontWeight: FontWeight.w700),
  );

  Widget _stat(String label, String value) => Expanded(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: _onCardFaint,
            fontSize: 11.5,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(
            color: _onCard,
            fontSize: 15,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    ),
  );
}
