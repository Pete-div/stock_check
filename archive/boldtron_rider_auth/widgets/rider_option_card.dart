import 'package:boldtron_driver/_lib.dart';

/// Selectable card on "How will you ride with Boldtron?".
class RiderOptionCard extends StatelessWidget {
  const RiderOptionCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final Widget icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        boxShadow: selected
            ? [
                BoxShadow(
                  color: AppColor.yellow.withValues(alpha: 0.18),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ]
            : null,
      ),
      child: AppCard(
        onTap: onTap,
        color: selected ? const Color(0xFFFFFDF5) : Colors.white,
        borderColor: selected ? AppColor.yellow : AppColor.border,
        borderWidth: selected ? 1.4 : 1,
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 36,
              height: 36,
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: selected ? AppColor.yellowSoft : AppColor.blueSoft,
                borderRadius: BorderRadius.circular(10),
              ),
              child: icon,
            ),
            const XMargin(12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  BoldText(title, size: 13, weight: FontWeight.w700),
                  const YMargin(4),
                  BoldText.subtitle(subtitle, size: 11),
                ],
              ),
            ),
            const XMargin(8),
            AppRadio(selected: selected),
          ],
        ),
      ),
    );
  }
}
