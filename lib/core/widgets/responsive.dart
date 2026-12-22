import 'package:flutter/widgets.dart';

/// Granice za prilagodljiv raspored (telefon / tablet).
class Breakpoints {
  Breakpoints._();

  static const medium = 600.0;
  static const expanded = 840.0;

  static bool isWide(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= medium;

  static bool isExpanded(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= expanded;
}

/// Ograničava širinu sadržaja na velikim ekranima.
class MaxWidth extends StatelessWidget {
  const MaxWidth({super.key, required this.child, this.maxWidth = 1100});

  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) => Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: SizedBox(width: double.infinity, child: child),
        ),
      );
}
