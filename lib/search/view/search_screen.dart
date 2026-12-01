import 'package:stock_check/_lib.dart';

class SearchScreen extends StatelessWidget {
  const SearchScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        const LargeTitleBar(title: 'Search'),
        const SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.fromLTRB(16, 4, 16, 0),
            child: CupertinoSearchTextField(
              placeholder: 'Companies, tickers, lessons',
            ),
          ),
        ),
        const SliverToBoxAdapter(child: SectionHeader(title: 'Try')),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final s in [
                  'NASCON',
                  'Banks',
                  'Dividends',
                  'What is EPS?',
                  'Rights issue',
                ])
                  _Suggestion(text: s),
              ],
            ),
          ),
        ),
        const TabBarSpacer(),
      ],
    );
  }
}

class _Suggestion extends StatelessWidget {
  const _Suggestion({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
      decoration: BoxDecoration(
        color: p.card,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: TextStyle(fontWeight: FontWeight.w600, color: p.textPrimary),
      ),
    );
  }
}
