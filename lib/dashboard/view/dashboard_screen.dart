import 'package:stock_check/_lib.dart';

/// Main app frame: four tabs plus search, under a floating glass tab bar.
/// Each tab is its own URL (see [Routes]); [shell] keeps every tab's state
/// alive while switching.
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key, required this.shell});

  final StatefulNavigationShell shell;

  /// Branch order in [Routes.router]: the four tabs, then search.
  static const searchBranch = 4;

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  /// Tab to highlight while search is open.
  int _lastTab = 0;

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

  void _go(int branch) {
    final shell = widget.shell;
    // Tapping the current tab again returns it to its first page.
    shell.goBranch(branch, initialLocation: branch == shell.currentIndex);
  }

  @override
  Widget build(BuildContext context) {
    final current = widget.shell.currentIndex;
    final searching = current == DashboardScreen.searchBranch;
    if (!searching) _lastTab = current;

    return Scaffold(
      extendBody: true,
      body: widget.shell,
      bottomNavigationBar: GlassTabBar(
        items: _tabs,
        currentIndex: _lastTab,
        onTap: _go,
        searchActive: searching,
        onSearch: () => _go(DashboardScreen.searchBranch),
      ),
    );
  }
}
