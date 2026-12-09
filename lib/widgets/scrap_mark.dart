import 'package:flutter/material.dart';

class ScrapMark extends StatelessWidget {
  const ScrapMark({super.key, this.size = 34, this.dark = true});
  final double size;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    final ink = dark ? const Color(0xff4a3935) : const Color(0xfffffefd);
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _ScrapMarkPainter(ink)),
    );
  }
}

class _ScrapMarkPainter extends CustomPainter {
  const _ScrapMarkPainter(this.ink);
  final Color ink;
  @override
  void paint(Canvas canvas, Size size) {
    final unit = size.shortestSide;
    final stroke = Paint()
      ..color = ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = unit * .075
      ..strokeCap = StrokeCap.round;
    final fill = Paint()
      ..color = ink
      ..style = PaintingStyle.fill;
    final box = RRect.fromRectAndRadius(
      Rect.fromLTWH(unit * .12, unit * .27, unit * .76, unit * .58),
      Radius.circular(unit * .1),
    );
    canvas.drawRRect(box, stroke);
    canvas.drawCircle(Offset(unit * .35, unit * .56), unit * .07, fill);
    canvas.drawCircle(Offset(unit * .65, unit * .56), unit * .07, fill);
    final heart = Path()
      ..moveTo(unit * .5, unit * .7)
      ..cubicTo(
        unit * .12,
        unit * .45,
        unit * .34,
        unit * .25,
        unit * .5,
        unit * .43,
      )
      ..cubicTo(
        unit * .66,
        unit * .25,
        unit * .88,
        unit * .45,
        unit * .5,
        unit * .7,
      );
    canvas.drawPath(heart, fill);
  }

  @override
  bool shouldRepaint(covariant _ScrapMarkPainter oldDelegate) =>
      oldDelegate.ink != ink;
}
