import 'package:stock_check/_lib.dart';

/// Shared layout for every auth screen: back button, big title, subtitle,
/// a scrolling form and an optional footer.
class AuthScaffold extends StatelessWidget {
  const AuthScaffold({
    super.key,
    required this.title,
    required this.subtitle,
    required this.children,
    this.footer,
    this.showBack = true,
    this.icon,
  });

  final String title;
  final String subtitle;
  final List<Widget> children;
  final Widget? footer;
  final bool showBack;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Scaffold(
      appBar: AppBar(
        backgroundColor: p.background,
        surfaceTintColor: Colors.transparent,
        automaticallyImplyLeading: false,
        leading: showBack && Navigator.of(context).canPop()
            ? IconButton(
                tooltip: 'Back',
                icon: Icon(CupertinoIcons.back, color: p.accent),
                onPressed: () => Navigator.of(context).maybePop(),
              )
            : null,
      ),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
          children: [
            if (icon != null) ...[
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: p.accent.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Icon(icon, color: p.accent, size: 28),
              ),
              const SizedBox(height: 18),
            ] else ...[
              const Align(
                alignment: Alignment.centerLeft,
                child: LogoMark(size: 52),
              ),
              const SizedBox(height: 18),
            ],
            Text(
              title,
              style: TextStyle(
                fontSize: 30,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.6,
                color: p.textPrimary,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              subtitle,
              style: TextStyle(
                fontSize: 15.5,
                height: 1.4,
                color: p.textSecondary,
              ),
            ),
            const SizedBox(height: 28),
            ...children,
            if (footer != null) ...[const SizedBox(height: 20), footer!],
          ],
        ),
      ),
    );
  }
}

/// "Don't have an account? Sign up" style line.
class AuthFooterPrompt extends StatelessWidget {
  const AuthFooterPrompt({
    super.key,
    required this.prompt,
    required this.action,
    required this.onTap,
  });

  final String prompt;
  final String action;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Center(
      child: GestureDetector(
        onTap: onTap,
        child: Text.rich(
          TextSpan(
            text: '$prompt ',
            style: TextStyle(fontSize: 15, color: p.textSecondary),
            children: [
              TextSpan(
                text: action,
                style: TextStyle(fontWeight: FontWeight.w700, color: p.accent),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
