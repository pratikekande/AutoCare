import 'package:flutter/material.dart';

/// Scrollable, centered content area (max-width 1100) used by every screen.
class PageBody extends StatelessWidget {
  const PageBody({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1100),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 32, 20, 40),
            child: child,
          ),
        ),
      ),
    );
  }
}
