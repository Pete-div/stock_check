import 'package:stock_check/_lib.dart';

class PasswordUpdatedScreen extends StatelessWidget {
  const PasswordUpdatedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      showBack: false,
      icon: CupertinoIcons.checkmark_seal_fill,
      title: 'Password updated',
      subtitle: 'You can now sign in with your new password.',
      children: [
        PrimaryButton(
          label: 'Back to sign in',
          onPressed: () => Navigator.of(context).pushNamedAndRemoveUntil(
            Routes.signIn,
            (route) => route.settings.name == Routes.dashboard || route.isFirst,
          ),
        ),
      ],
    );
  }
}
