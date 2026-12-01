import 'package:stock_check/_lib.dart';

class CalendarScreen extends StatelessWidget {
  const CalendarScreen({super.key});

  @override
  Widget build(BuildContext context) => const PlannedFeature(
    title: 'Calendar',
    icon: CupertinoIcons.calendar,
    blurb: 'Every event that affects shareholders, in one place.',
    points: [
      'Dividends with the last day to buy (T+1)',
      'AGMs, bonus and rights issues, results dates',
      'Upcoming 60 days, past 90 days, or followed only',
    ],
  );
}
