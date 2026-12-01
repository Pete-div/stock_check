import 'package:boldtron_driver/_lib.dart';

/// "Already have an account? Sign In" line.
class AuthFooterPrompt extends StatelessWidget {
  const AuthFooterPrompt({
    super.key,
    required this.question,
    required this.action,
    required this.onTap,
  });

  final String question;
  final String action;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        BoldText(question, size: 12, color: AppColor.muted),
        const XMargin(6),
        LinkText(action, onTap: onTap, size: 12),
      ],
    );
  }
}

/// Small "ⓘ helper text" line under a field.
class FieldHint extends StatelessWidget {
  const FieldHint(this.text, {super.key, this.icon = Icons.info_outline_rounded});

  final String text;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 1),
          child: Icon(icon, size: 13, color: AppColor.blue),
        ),
        const XMargin(6),
        Expanded(child: BoldText.subtitle(text, size: 11)),
      ],
    );
  }
}
