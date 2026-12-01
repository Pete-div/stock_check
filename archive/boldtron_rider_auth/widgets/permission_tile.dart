import 'package:boldtron_driver/_lib.dart';

/// A permission row on "Set up your rider app".
class PermissionTile extends StatelessWidget {
  const PermissionTile({
    super.key,
    required this.icon,
    required this.title,
    required this.description,
    required this.tag,
    required this.enabled,
    required this.actionText,
    required this.onEnable,
  });

  final IconData icon;
  final String title;
  final String description;
  final AppTag tag;
  final bool enabled;
  final String actionText;
  final VoidCallback onEnable;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          IconBox(icon: icon, size: 32, circle: true),
          const XMargin(12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                BoldText(title, size: 13, weight: FontWeight.w700),
                const YMargin(4),
                BoldText.subtitle(description, size: 11),
                const YMargin(8),
                tag,
                const YMargin(10),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  child: enabled
                      ? AppTag(
                          key: const ValueKey('on'),
                          label: 'Enabled ✓',
                          uppercase: false,
                          color: AppColor.success,
                          background: AppColor.successSoft,
                        )
                      : GestureDetector(
                          key: const ValueKey('off'),
                          onTap: onEnable,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 7,
                            ),
                            decoration: BoxDecoration(
                              color: AppColor.blueSoft,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: AppColor.blueBorder),
                            ),
                            child: BoldText(
                              actionText,
                              size: 11,
                              weight: FontWeight.w700,
                              color: AppColor.blue,
                            ),
                          ),
                        ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
