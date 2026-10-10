import 'package:flutter/material.dart';

/// يحدّ عرض المحتوى على الشاشات الكبيرة (تابلت / ويب) ويضيف هوامش مناسبة،
/// ليعمل التطبيق بشكل جيد على أحجام الأجهزة المختلفة.
class CenteredBody extends StatelessWidget {
  final Widget child;
  final double maxWidth;
  final EdgeInsetsGeometry padding;

  const CenteredBody({
    super.key,
    required this.child,
    this.maxWidth = 720,
    this.padding = const EdgeInsets.all(16),
  });

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}
