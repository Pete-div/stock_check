import 'package:flutter/widgets.dart';

/// Vertical gap.
class YMargin extends StatelessWidget {
  const YMargin(this.height, {super.key});

  final double height;

  @override
  Widget build(BuildContext context) => SizedBox(height: height);
}
