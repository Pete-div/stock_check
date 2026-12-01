import 'package:stock_check/_lib.dart';

/// Placeholder page for a tab that is not built yet: what it will hold.
class PlannedFeature extends StatelessWidget {
  const PlannedFeature({
    super.key,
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
