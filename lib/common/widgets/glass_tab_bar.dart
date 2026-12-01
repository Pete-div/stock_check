import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';

import '../theme/app_theme.dart';
import 'glass.dart';

class TabItem {
  const TabItem(this.label, this.icon, this.activeIcon);

  final String label;
  final IconData icon;
  final IconData activeIcon;
}

/// Floating iOS 26-style tab bar: a glass capsule of tabs with a sliding
/// selection lens, plus a separate round search button on the right.
class GlassTabBar extends StatelessWidget {
  const GlassTabBar({
    super.key,
    required this.items,
    required this.currentIndex,
    required this.onTap,
    required this.searchActive,
    required this.onSearch,
  });

  final List<TabItem> items;
  final int currentIndex;
  final ValueChanged<int> onTap;
  final bool searchActive;
  final VoidCallback onSearch;

  static const height = 64.0;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final safeBottom = MediaQuery.paddingOf(context).bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(16, 0, 16, safeBottom > 0 ? safeBottom : 16),
      child: Row(
        children: [
          Expanded(
            child: Glass(
              padding: const EdgeInsets.all(4),
              child: SizedBox(
                height: height - 8,
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final slot = constraints.maxWidth / items.length;
                    return Stack(
                      children: [
                        AnimatedPositioned(
                          duration: const Duration(milliseconds: 420),
                          curve: Curves.easeOutBack,
                          left: slot * currentIndex,
                          top: 0,
                          bottom: 0,
                          width: slot,
                          child: AnimatedOpacity(
                            duration: const Duration(milliseconds: 200),
                            opacity: searchActive ? 0 : 1,
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                color: p.selection,
                                borderRadius: BorderRadius.circular(28),
                              ),
                            ),
                          ),
                        ),
                        Row(
                          children: [
                            for (var i = 0; i < items.length; i++)
                              Expanded(
                                child: _TabButton(
                                  item: items[i],
                                  selected: !searchActive && i == currentIndex,
                                  onTap: () => onTap(i),
                                ),
                              ),
                          ],
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Semantics(
            button: true,
            label: 'Search',
            selected: searchActive,
            child: GestureDetector(
              onTap: () {
                HapticFeedback.selectionClick();
                onSearch();
              },
              child: Glass(
                shape: BoxShape.circle,
                child: SizedBox.square(
                  dimension: height,
                  child: Icon(
                    CupertinoIcons.search,
                    size: 24,
                    color: searchActive ? p.accent : p.textPrimary,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TabButton extends StatelessWidget {
  const _TabButton({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  final TabItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final color = selected ? p.accent : p.textPrimary;

    return Semantics(
      button: true,
      selected: selected,
      label: item.label,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          HapticFeedback.selectionClick();
          onTap();
        },
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedScale(
              duration: const Duration(milliseconds: 250),
              scale: selected ? 1.08 : 1,
              child: Icon(
                selected ? item.activeIcon : item.icon,
                size: 23,
                color: color,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              item.label,
              maxLines: 1,
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                color: color,
                letterSpacing: -0.1,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
