import 'package:flutter/material.dart';

class AppPageScaffold extends StatelessWidget {
  const AppPageScaffold({
    super.key,
    required this.child,
    this.backgroundColor,
    this.safeArea = true,
    this.bottomNavigationBar,
    this.floatingActionButton,
  });

  final Widget child;
  final Color? backgroundColor;
  final bool safeArea;
  final Widget? bottomNavigationBar;
  final Widget? floatingActionButton;

  static const double _maxContentWidth = 480;

  @override
  Widget build(BuildContext context) {
    final content = Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: _maxContentWidth),
        child: child,
      ),
    );

    return Scaffold(
      backgroundColor: backgroundColor ??
          Theme.of(context).colorScheme.background.withOpacity(0.04),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final view = safeArea ? SafeArea(child: content) : content;
          return SizedBox(
            width: constraints.maxWidth,
            height: constraints.maxHeight,
            child: view,
          );
        },
      ),
      bottomNavigationBar: bottomNavigationBar,
      floatingActionButton: floatingActionButton,
    );
  }
}

