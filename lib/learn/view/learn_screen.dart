import 'package:stock_check/_lib.dart';

class LearnScreen extends StatelessWidget {
  const LearnScreen({super.key});

  @override
  Widget build(BuildContext context) => const PlannedFeature(
    title: 'Learn',
    icon: CupertinoIcons.book_fill,
    blurb: 'Seven 5-minute lessons with real NGX examples.',
    points: [
      'From "what is a share" to making a plan',
      'A 3-question quiz after each lesson',
      'Glossary for every term used in the app',
    ],
  );
}
