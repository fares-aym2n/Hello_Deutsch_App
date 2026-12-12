import 'package:flutter/material.dart';

/// Smoothly fades in category items using [AnimatedOpacity] when a category opens.
class AnimatedCategoryList extends StatefulWidget {
  final Widget child;
  final Duration duration;

  const AnimatedCategoryList({
    super.key,
    required this.child,
    this.duration = const Duration(milliseconds: 550),
  });

  @override
  State<AnimatedCategoryList> createState() => _AnimatedCategoryListState();
}

class _AnimatedCategoryListState extends State<AnimatedCategoryList> {
  double _opacity = 0.0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        setState(() {
          _opacity = 1.0;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedOpacity(
      opacity: _opacity,
      duration: widget.duration,
      curve: Curves.easeInOut,
      child: widget.child,
    );
  }
}
