import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../widgets/glass_tab_bar.dart';
import 'home_screen.dart';
import 'placeholder_tabs.dart';

/// Main app frame: four tabs plus search, under a floating glass tab bar.
class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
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
          const CompaniesTab(),
          const CalendarTab(),
          const LearnTab(),
          const SearchTab(),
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
