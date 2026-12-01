import 'package:stock_check/_lib.dart';

/// Headlines from the API; each opens the publisher's page.
class NewsList extends StatelessWidget {
  const NewsList({super.key, required this.news});

  final List<NewsItem> news;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: SurfaceCard(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Column(
          children: [
            for (var i = 0; i < news.length; i++) ...[
              _NewsRow(item: news[i]),
              if (i < news.length - 1)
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

class _NewsRow extends StatelessWidget {
  const _NewsRow({required this.item});

  final NewsItem item;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final meta = [
      item.source,
      if (item.publishedAt != null) timeAgo(item.publishedAt!),
      ...item.tickers.take(2),
    ].where((s) => s.isNotEmpty).join(' · ');
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: item.url == null ? null : () => ExternalLinks.open(item.url!),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.headline,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 15,
                      height: 1.3,
                      fontWeight: FontWeight.w600,
                      color: p.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    meta,
                    style: TextStyle(fontSize: 12.5, color: p.textSecondary),
                  ),
                ],
              ),
            ),
            if (item.url != null) ...[
              const SizedBox(width: 10),
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Icon(
                  CupertinoIcons.arrow_up_right,
                  size: 14,
                  color: p.textSecondary,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
