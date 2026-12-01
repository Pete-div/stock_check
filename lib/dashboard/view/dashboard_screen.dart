import 'package:stock_check/_lib.dart';

/// Main app frame: four tabs plus search, under a floating glass tab bar.
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _index = 0;
  bool _searching = false;

  static const _tabs = [
    TabItem('Today', CupertinoIcons.house, CupertinoIcons.house_fill),
    TabItem(
      'Companies',
      CupertinoIcons.briefcase,
      CupertinoIcons.briefcase_fill,
    ),
    TabItem('Calendar', CupertinoIcons.calendar, CupertinoIcons.calendar_today),
    TabItem('Learn', CupertinoIcons.book, CupertinoIcons.book_fill),
  ];

  void _select(int i) => setState(() {
    _index = i;
    _searching = false;
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      body: IndexedStack(
        index: _searching ? _tabs.length : _index,
        children: [
          HomeScreen(onOpenTab: _select),
          const CompaniesScreen(),
          const CalendarScreen(),
          const LearnScreen(),
          const SearchScreen(),
        ],
      ),
      bottomNavigationBar: GlassTabBar(
        items: _tabs,
        currentIndex: _index,
        onTap: _select,
        searchActive: _searching,
        onSearch: () => setState(() => _searching = true),
      ),
    );
  }
}
