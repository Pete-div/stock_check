import 'package:boldtron_driver/_lib.dart';

/// "Confirm your details" – rider record returned for the fleet code.
class ConfirmDetailsScreen extends ConsumerWidget {
  const ConfirmDetailsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final details = ref.watch(authControllerProvider).fleetDetails;

    return BoldScaffold(
      title: 'Confirm Rider Details',
      showDecor: false,
      bottom: AppButton(
        text: 'Confirm Details',
        enabled: details != null,
        onTap: () async {
          await ref.read(authControllerProvider).confirmFleetDetails();
          if (!context.mounted) return;
          Constant.sendToAndClear(context, Routes.appPermissionsRoute);
        },
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const YMargin(12),
          const ScreenHeader(
            title: 'Confirm your details',
            subtitle: 'Make sure these details match your Boldtron rider record.',
          ),
          const YMargin(22),
          if (details == null)
            const EmptyState(
              icon: Icons.badge_outlined,
              title: 'No rider record',
              message: 'Go back and enter your rider code again.',
            )
          else
            AppCard(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: Column(
                children: [
                  KeyValueRow(label: 'Rider Name', value: details.name),
                  KeyValueRow(label: 'Rider ID', value: details.riderId),
                  KeyValueRow(label: 'Phone Number', value: details.maskedPhone),
                  KeyValueRow(label: 'Rider Type', value: details.riderType),
                  KeyValueRow(label: 'Motorcycle', value: details.motorcycle),
                  KeyValueRow(
                    label: 'Status',
                    value: details.status,
                    valueColor: AppColor.success,
                    showDivider: false,
                  ),
                ],
              ),
            ),
          const YMargin(14),
          const FieldHint(
            'If any detail is wrong, contact Boldtron operations before '
            'confirming.',
          ),
        ],
      ),
    );
  }
}
