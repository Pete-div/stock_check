import 'package:flutter/widgets.dart';

/// Horizontal gap.
class XMargin extends StatelessWidget {
  const XMargin(this.width, {super.key});

  final double width;

  @override
  Widget build(BuildContext context) => SizedBox(width: width);
}
