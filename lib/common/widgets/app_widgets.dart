import 'package:stock_check/_lib.dart';

/// iOS-style large-title navigation bar that collapses on scroll.
class LargeTitleBar extends StatelessWidget {
  const LargeTitleBar({super.key, required this.title, this.trailing});

  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return CupertinoSliverNavigationBar(
      largeTitle: Text(title),
      transitionBetweenRoutes: false,
      automaticallyImplyLeading: false,
      backgroundColor: p.background.withValues(alpha: 0.78),
      border: null,
      trailing: trailing ?? const ProfileButton(),
    );
  }
}

/// Top-right avatar: opens sign-in when signed out, the account sheet when in.
class ProfileButton extends ConsumerWidget {
  const ProfileButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authViewModelProvider);
    final p = Palette.of(context);
    final user = auth.user;
    final initials = user == null
        ? ''
        : '${user.firstName.isEmpty ? '' : user.firstName[0]}'
                  '${user.lastName.isEmpty ? '' : user.lastName[0]}'
              .toUpperCase();

    return Semantics(
      button: true,
      label: auth.isSignedIn ? 'Your account' : 'Sign in',
      child: GestureDetector(
        onTap: () => auth.isSignedIn
            ? _showAccountSheet(context, ref)
            : Constant.sendToNext(context, Routes.signIn),
        child: Padding(
          padding: const EdgeInsets.only(left: 8),
          child: auth.isSignedIn && initials.isNotEmpty
              ? CircleAvatar(
                  radius: 17,
                  backgroundColor: p.accent,
                  child: Text(
                    initials,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                )
              : const LogoMark(size: 34),
        ),
      ),
    );
  }

  void _showAccountSheet(BuildContext context, WidgetRef ref) {
    final auth = ref.read(authViewModelProvider);
    final user = auth.user!;
    showCupertinoModalPopup<void>(
      context: context,
      builder: (sheetContext) => CupertinoActionSheet(
        title: Text('${user.firstName} ${user.lastName}'.trim()),
        message: Text(user.email),
        actions: [
          CupertinoActionSheetAction(
            isDestructiveAction: true,
            onPressed: () {
              Navigator.of(sheetContext).pop();
              auth.logout();
            },
            child: const Text('Sign out'),
          ),
        ],
        cancelButton: CupertinoActionSheetAction(
          onPressed: () => Navigator.of(sheetContext).pop(),
          child: const Text('Cancel'),
        ),
      ),
    );
  }
}

class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.title,
    this.action,
    this.onAction,
    this.badge,
  });

  final String title;
  final String? action;
  final VoidCallback? onAction;
  final String? badge;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 28, 20, 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Row(
              children: [
                Flexible(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.4,
                      color: p.textPrimary,
                    ),
                  ),
                ),
                if (badge != null) ...[
                  const SizedBox(width: 8),
                  Pill(text: badge!, color: p.textSecondary),
                ],
              ],
            ),
          ),
          const SizedBox(width: 12),
          if (action != null)
            GestureDetector(
              onTap: onAction,
              child: Text(
                action!,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: p.accent,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class SurfaceCard extends StatelessWidget {
  const SurfaceCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.onTap,
  });

  final Widget child;
  final EdgeInsets padding;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final card = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: p.card,
        borderRadius: BorderRadius.circular(22),
      ),
      child: child,
    );
    return onTap == null ? card : Pressable(onTap: onTap!, child: card);
  }
}

/// Small coloured label, e.g. a filing type.
class Pill extends StatelessWidget {
  const Pill({super.key, required this.text, required this.color});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w700,
          color: color,
          letterSpacing: 0.1,
        ),
      ),
    );
  }
}

/// Gentle shrink on press, like iOS cards.
class Pressable extends StatefulWidget {
  const Pressable({super.key, required this.child, required this.onTap});

  final Widget child;
  final VoidCallback onTap;

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => setState(() => _down = true),
      onTapUp: (_) => setState(() => _down = false),
      onTapCancel: () => setState(() => _down = false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _down ? 0.97 : 1,
        duration: const Duration(milliseconds: 140),
        child: widget.child,
      ),
    );
  }
}

/// Circle with a ticker's initials, coloured consistently per ticker.
class TickerAvatar extends StatelessWidget {
  const TickerAvatar({super.key, required this.ticker, this.size = 42});

  final String ticker;
  final double size;

  static const _colors = [
    Color(0xFF0A7D4F),
    Color(0xFF3B82F6),
    Color(0xFF8B5CF6),
    Color(0xFFE09A12),
    Color(0xFFEC4899),
    Color(0xFF0EA5E9),
    Color(0xFFDC2626),
    Color(0xFF475569),
  ];

  @override
  Widget build(BuildContext context) {
    final color =
        _colors[ticker.codeUnits.fold(0, (a, b) => a + b) % _colors.length];
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(size * 0.3),
      ),
      child: Text(
        ticker.length >= 2 ? ticker.substring(0, 2) : ticker,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w800,
          fontSize: size * 0.34,
        ),
      ),
    );
  }
}

void showComingSoon(BuildContext context, String what) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text('$what is coming in the next build.'),
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 96),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        duration: const Duration(seconds: 2),
      ),
    );
}

/// Bottom space so the last item scrolls clear of the floating tab bar.
class TabBarSpacer extends StatelessWidget {
  const TabBarSpacer({super.key});

  @override
  Widget build(BuildContext context) => SliverToBoxAdapter(
    child: SizedBox(height: MediaQuery.paddingOf(context).bottom + 24),
  );
}
