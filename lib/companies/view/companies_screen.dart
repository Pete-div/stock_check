import 'package:stock_check/_lib.dart';

class CompaniesScreen extends StatelessWidget {
  const CompaniesScreen({super.key});

  @override
  Widget build(BuildContext context) => const PlannedFeature(
    title: 'Companies',
    icon: CupertinoIcons.briefcase_fill,
    blurb: 'Profiles and report cards for 50 NGX companies.',
    points: [
      'What each company does and how it makes money',
      'Four-test report card from the latest results',
      'P/E and dividend-yield calculator using the price you saw',
    ],
  );
}
