import 'package:boldtron_driver/_lib.dart';

/// "STEP 1 OF 3 ······ Personal information" + progress bar.
class StepProgressHeader extends StatelessWidget {
  const StepProgressHeader({
    super.key,
    required this.step,
    required this.total,
    required this.label,
  });

  final int step;
  final int total;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            BoldText.overline('STEP $step OF $total', color: AppColor.blue),
            const Spacer(),
            BoldText(label, size: 10, color: AppColor.muted),
          ],
        ),
        const YMargin(8),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: step / total),
            duration: const Duration(milliseconds: 400),
            builder: (context, value, _) => LinearProgressIndicator(
              value: value,
              minHeight: 3,
              backgroundColor: AppColor.divider,
              valueColor: const AlwaysStoppedAnimation(AppColor.blue),
            ),
          ),
        ),
      ],
    );
  }
}
