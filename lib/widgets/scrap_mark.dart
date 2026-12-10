import 'dart:math' as math;

import 'package:flutter/material.dart';

/// A tiny scrapbook drawer with a heart inside. It softly bobs and gives a
/// little spin on tap, so the app mark feels alive without being distracting.
class ScrapMark extends StatefulWidget {
  const ScrapMark({
    super.key,
    this.size = 34,
    this.dark = true,
    this.interactive = false,
  });

  final double size;
  final bool dark;
  final bool interactive;

  @override
  State<ScrapMark> createState() => _ScrapMarkState();
}

class _ScrapMarkState extends State<ScrapMark>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1800),
  )..repeat(reverse: true);
  var _tapped = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _bump() {
    if (!widget.interactive) return;
    setState(() => _tapped = true);
    _controller.forward(from: 0).whenComplete(() {
      if (mounted) setState(() => _tapped = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final ink = widget.dark ? const Color(0xff59433f) : const Color(0xfffff8f5);
    return Semantics(
      button: widget.interactive,
      label: 'Scrap Drawer mark',
      child: GestureDetector(
        onTap: _bump,
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            final wave = math.sin(_controller.value * math.pi);
            return Transform.translate(
              offset: Offset(0, -wave * widget.size * .035),
              child: Transform.rotate(
                angle: _tapped ? wave * .16 : wave * .025,
                child: Transform.scale(
                  scale: 1 + wave * (widget.interactive ? .10 : .025),
                  child: child,
                ),
              ),
            );
          },
          child: SizedBox(
            width: widget.size,
            height: widget.size,
            child: CustomPaint(painter: _ScrapMarkPainter(ink)),
          ),
        ),
      ),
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
