import 'package:boldtron_driver/_lib.dart';

/// "Application under review" – shown until Boldtron approves the rider.
class ApplicationReviewScreen extends ConsumerWidget {
  const ApplicationReviewScreen({super.key});

  Future<void> _checkStatus(BuildContext context, WidgetRef ref) async {
    final approved = await ref
        .read(authControllerProvider)
        .checkApplicationStatus();
    if (!approved || !context.mounted) return;
    Constant.sendToAndClear(context, Routes.appPermissionsRoute);
  }

  Future<void> _signOut(BuildContext context, WidgetRef ref) async {
    await ref.read(authControllerProvider).logout();
    if (!context.mounted) return;
    Constant.sendToAndClear(context, Routes.loginRoute);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isBusy = ref.watch(authControllerProvider.select((vm) => vm.isBusy));

    return StatusResultView(
      badge: const IconBox(
        icon: Icons.schedule_rounded,
        color: AppColor.yellowDeep,
        background: AppColor.yellowSoft,
        size: 52,
        iconSize: 24,
      ),
      label: 'Pending review',
      title: 'Application under review',
      message: 'Boldtron is reviewing your rider and motorcycle information.',
      extra: const BoldText.subtitle(
        "You'll get a notification when there's an update. Job access is not "
        'available yet.',
        size: 11,
        textAlign: TextAlign.center,
      ),
      buttonText: 'View Application Status',
      isLoading: isBusy,
      onPressed: () => _checkStatus(context, ref),
      secondaryText: 'Sign Out',
      onSecondary: () => _signOut(context, ref),
    );
  }
}
