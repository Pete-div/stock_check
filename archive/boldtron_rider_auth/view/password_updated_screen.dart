import 'package:boldtron_driver/_lib.dart';

class PasswordUpdatedScreen extends StatelessWidget {
  const PasswordUpdatedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return StatusResultView(
      title: 'Password updated',
      message:
          'Your password has been reset successfully. You can now sign in.',
      buttonText: 'Back to Sign In',
      onPressed: () => Constant.sendToAndClear(context, Routes.loginRoute),
    );
  }
}
