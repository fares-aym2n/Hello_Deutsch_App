import 'package:flutter/material.dart';
import 'package:german_app/Widget/app_theme.dart';

class Category extends StatefulWidget {
  const Category({super.key, this.text, this.color, this.onTap});

  final String? text;
  final Color? color;
  final Function()? onTap;

  @override
  State<Category> createState() => _CategoryState();
}

class _CategoryState extends State<Category> {
  static const Duration _animationDuration = Duration(milliseconds: 220);

  bool _isPressed = false;
  bool _isNavigating = false;

  Future<void> _handleTap() async {
    if (_isNavigating) return;
    _isNavigating = true;
    setState(() {
      _isPressed = true;
    });

    await Future<void>.delayed(_animationDuration);
    if (!mounted) return;

    setState(() {
      _isPressed = false;
    });
    _isNavigating = false;
    widget.onTap?.call();
  }

  @override
  Widget build(BuildContext context) {
    final baseColor = widget.color ?? AppColors.card;
    const activeColor = AppColors.appBar;

    return GestureDetector(
      onTapDown: (_) {
        if (!_isNavigating) {
          setState(() => _isPressed = true);
        }
      },
      onTapCancel: () {
        if (!_isNavigating) {
          setState(() => _isPressed = false);
        }
      },
      onTap: _handleTap,
      child: AnimatedContainer(
        duration: _animationDuration,
        curve: Curves.easeInOut,
        margin: EdgeInsets.symmetric(horizontal: _isPressed ? 12 : 0),
        padding: const EdgeInsets.only(left: 35),
        alignment: Alignment.centerLeft,
        height: _isPressed ? 62 : 70,
        width: double.infinity,
        decoration: BoxDecoration(
          color: _isPressed ? activeColor : baseColor,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          widget.text ?? '',
          style: const TextStyle(fontSize: 33, color: Colors.white),
        ),
      ),
    );
  }
}
