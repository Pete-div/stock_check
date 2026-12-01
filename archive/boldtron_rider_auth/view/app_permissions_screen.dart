import 'package:boldtron_driver/_lib.dart';

/// "Set up your rider app" – location (required) and notifications.
class AppPermissionsScreen extends ConsumerWidget {
  const AppPermissionsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authControllerProvider);

    void next() => Constant.sendToAndClear(context, Routes.riderReadyRoute);

    return BoldScaffold(
      title: 'App Permissions',
      showBack: false,
      showDecor: false,
      bottom: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AppButton(
            text: 'Continue to Home',
            enabled: auth.locationEnabled,
            onTap: next,
          ),
          if (!auth.notificationsEnabled) ...[
            const YMargin(10),
            AppButton.outline(
              text: 'Skip Notifications for Now',
              enabled: auth.locationEnabled,
              onTap: next,
            ),
          ],
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const YMargin(12),
          const ScreenHeader(
            title: 'Set up your rider app',
            subtitle:
                'Boldtron needs a few permissions to support deliveries and '
                'job updates.',
          ),
          const YMargin(22),
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                PermissionTile(
                  icon: Icons.location_on_outlined,
                  title: 'Location',
                  description:
                      "Used while you're online for deliveries and during "
                      'active jobs.',
                  tag: AppTag.required(),
                  enabled: auth.locationEnabled,
                  actionText: 'Enable Location',
                  onEnable: auth.enableLocation,
                ),
                const Divider(height: 1, color: AppColor.divider),
                PermissionTile(
                  icon: Icons.notifications_none_rounded,
                  title: 'Notifications',
                  description:
                      'Receive new job alerts and important delivery updates.',
                  tag: AppTag.recommended(),
                  enabled: auth.notificationsEnabled,
                  actionText: 'Enable',
                  onEnable: auth.enableNotifications,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
