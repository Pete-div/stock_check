import 'package:boldtron_driver/_lib.dart';

class RiderReadyScreen extends ConsumerWidget {
  const RiderReadyScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return StatusResultView(
      title: "You're ready to set up your rider app",
      message:
          'Your rider account and assigned motorcycle have been confirmed.',
      buttonText: 'Continue',
      onPressed: () async {
        await ref.read(authControllerProvider).finishSetup();
        if (!context.mounted) return;
        Constant.sendToAndClear(context, Routes.dashboardRoute);
      },
    );
  }
}
