import 'package:boldtron_driver/_lib.dart';

class RequestSubmittedScreen extends StatelessWidget {
  const RequestSubmittedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return StatusResultView(
      title: 'Request submitted',
      message:
          'Support has received your request. You can follow its status from '
          'Help & Support.',
      buttonText: 'View Application Status',
      onPressed: () => Navigator.pushReplacementNamed(
        context,
        Routes.applicationReviewRoute,
      ),
    );
  }
}
