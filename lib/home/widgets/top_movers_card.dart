import 'package:stock_check/_lib.dart';

/// Top gainers / losers with a Cupertino switch between them.
class TopMoversCard extends StatefulWidget {
  const TopMoversCard({super.key, required this.movers, this.delayNote});

  final TopMovers movers;
  final String? delayNote;

  @override
  State<TopMoversCard> createState() => _TopMoversCardState();
}

class _TopMoversCardState extends State<TopMoversCard> {
  bool _gainers = true;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final list = _gainers ? widget.movers.gainers : widget.movers.losers;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: SurfaceCard(
        padding: const EdgeInsets.fromLTRB(0, 12, 0, 8),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: SizedBox(
                width: double.infinity,
                child: CupertinoSlidingSegmentedControl<bool>(
                  groupValue: _gainers,
                  onValueChanged: (v) => setState(() => _gainers = v ?? true),
                  children: const {
                    true: Padding(
                      padding: EdgeInsets.symmetric(vertical: 6),
                      child: Text(
                        'Gainers',
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    false: Padding(
                      padding: EdgeInsets.symmetric(vertical: 6),
                      child: Text(
                        'Losers',
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  },
                ),
              ),
            ),
            const SizedBox(height: 4),
            if (list.isEmpty)
              Padding(
                padding: const EdgeInsets.all(20),
                child: Text(
                  'No movers yet today.',
                  style: TextStyle(color: p.textSecondary),
                ),
              ),
            for (var i = 0; i < list.length; i++) ...[
              _MoverRow(mover: list[i]),
              if (i < list.length - 1)
                Divider(
                  height: 1,
                  thickness: 0.6,
                  indent: 68,
                  color: p.separator,
                ),
            ],
            if (widget.delayNote != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                child: Text(
                  widget.delayNote!,
                  style: TextStyle(fontSize: 11.5, color: p.textSecondary),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _MoverRow extends StatelessWidget {
  const _MoverRow({required this.mover});

  final Mover mover;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final up = mover.changePercent >= 0;
    final color = up ? AppColors.good : AppColors.bad;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
      child: Row(
        children: [
          TickerAvatar(ticker: mover.ticker, size: 38),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  mover.ticker,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: p.textPrimary,
                  ),
                ),
                Text(
                  mover.why ?? mover.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 12.5, color: p.textSecondary),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                formatPrice(mover.price),
                style: TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w700,
                  color: p.textPrimary,
                ),
              ),
              const SizedBox(height: 3),
              Pill(text: formatChange(mover.changePercent), color: color),
            ],
          ),
        ],
      ),
    );
  }
}
