import 'package:boldtron_driver/_lib.dart';

/// "How will you ride with Boldtron?"
class RiderTypeScreen extends ConsumerWidget {
  const RiderTypeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authControllerProvider);
    final selected = auth.profile.riderType;

    return BoldScaffold(
      title: 'Rider specifications',
      bottom: AppButton(
        text: 'Continue',
        enabled: selected != null,
        onTap: () => Constant.sendToNext(
          context,
          selected == RiderType.fleet
              ? Routes.fleetAssignmentRoute
              : Routes.personalInfoRoute,
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const YMargin(12),
          const ScreenHeader(
            title: 'How will you ride with Boldtron?',
            subtitle: 'Choose the option that matches your rider setup.',
          ),
          const YMargin(24),
          RiderOptionCard(
            title: 'I have my own bike',
            subtitle:
                'Register as an independent Boldtron rider using your own '
                'motorcycle.',
            icon: GetSvgImage(
              image: 'assets/svg/bike.svg',
              color: selected == RiderType.ownBike
                  ? AppColor.yellowDeep
                  : AppColor.blue,
            ),
            selected: selected == RiderType.ownBike,
            onTap: () => auth.selectRiderType(RiderType.ownBike),
          ),
          const YMargin(14),
          RiderOptionCard(
            title: "I'm a Boldtron fleet rider",
            subtitle: 'Use a motorcycle assigned to you by Boldtron.',
            icon: GetSvgImage(
              image: 'assets/svg/shield_icon.svg',
              color: selected == RiderType.fleet
                  ? AppColor.yellowDeep
                  : AppColor.blue,
            ),
            selected: selected == RiderType.fleet,
            onTap: () => auth.selectRiderType(RiderType.fleet),
          ),
        ],
      ),
    );
  }
}
