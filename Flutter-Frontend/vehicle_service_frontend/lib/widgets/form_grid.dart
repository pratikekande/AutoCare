import 'package:flutter/material.dart';

/// Marks a field that should span both columns.
class FullWidth extends StatelessWidget {
  const FullWidth({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => child;
}

/// 2-column grid on wide screens, 1 column on narrow ones.
class FormGrid extends StatelessWidget {
  const FormGrid({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        const gap = 20.0;
        final twoCols = constraints.maxWidth >= 560;
        final colWidth = twoCols
            ? ((constraints.maxWidth - gap) / 2).floorToDouble()
            : constraints.maxWidth;

        return Wrap(
          spacing: gap,
          runSpacing: 20,
          children: [
            for (final w in children)
              SizedBox(
                width: w is FullWidth ? constraints.maxWidth : colWidth,
                child: w,
              ),
          ],
        );
      },
    );
  }
}
