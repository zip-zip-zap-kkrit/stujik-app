import 'package:flutter/material.dart';
import 'package:marquee/marquee.dart';

class OverflowMarquee extends StatelessWidget {
  final String text;
  final TextStyle? style;

  const OverflowMarquee({super.key, required this.text, this.style});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final textPainter = TextPainter(
          text: TextSpan(text: text, style: style),
          maxLines: 1,
          textDirection: Directionality.of(context),
        )..layout();

        final isOverflowing = textPainter.width > constraints.maxWidth;

        if (!isOverflowing) {
          return Text(text, style: style, maxLines: 1);
        }

        return Marquee(
          startAfter: Duration(seconds: 2),
          pauseAfterRound: Duration(seconds: 5),
          blankSpace: constraints.maxWidth / 10,
          accelerationDuration: Duration(seconds: 1),
          decelerationDuration: Duration(seconds: 1),
          text: text,
          style: style,
        );
      },
    );
  }
}
