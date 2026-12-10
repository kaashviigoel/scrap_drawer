import 'package:flutter/material.dart';

import '../../widgets/scrap_mark.dart';

class LandingScreen extends StatelessWidget {
  const LandingScreen({super.key, required this.onEnter});
  final VoidCallback onEnter;
  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xff754a52),
    body: LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 600;
        return Stack(
          children: [
            if (!compact)
              const Positioned(
                left: 54,
                top: 68,
                child: _PaperSticker(
                  label: 'keep the good bits',
                  icon: Icons.favorite_rounded,
                  angle: -.08,
                ),
              ),
            if (!compact)
              Positioned(
                right: -90,
                top: -80,
                child: Container(
                  width: 340,
                  height: 340,
                  decoration: const BoxDecoration(
                    color: Color(0xffb9797d),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            if (!compact)
              const Positioned(
                right: 70,
                bottom: 72,
                child: _PaperSticker(
                  label: 'one photo\nat a time',
                  icon: Icons.auto_awesome_rounded,
                  angle: .07,
                ),
              ),
            if (!compact)
              const Positioned(
                right: 118,
                top: 120,
                child: _TinyStar(size: 24),
              ),
            if (!compact)
              const Positioned(
                left: 120,
                bottom: 112,
                child: _TinyStar(size: 16),
              ),
            SafeArea(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 620),
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: compact ? 28 : 40,
                      vertical: compact ? 28 : 40,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const ScrapMark(
                          size: 64,
                          dark: false,
                          interactive: true,
                        ),
                        const SizedBox(height: 28),
                        Text(
                          'Make room for the\nphotos you love.',
                          style: Theme.of(context).textTheme.displayMedium
                              ?.copyWith(
                                color: const Color(0xfffffefd),
                                height: 1.05,
                                fontSize: compact ? 42 : null,
                              ),
                        ),
                        const SizedBox(height: 18),
                        const Text(
                          'Pick an album. Swipe through it. Keep what still feels like you.',
                          style: TextStyle(
                            color: Color(0xffffe9e4),
                            fontSize: 18,
                          ),
                        ),
                        const SizedBox(height: 34),
                        FilledButton(
                          onPressed: onEnter,
                          style: FilledButton.styleFrom(
                            backgroundColor: const Color(0xfffffefd),
                            foregroundColor: const Color(0xff4a3935),
                            minimumSize: const Size(190, 52),
                          ),
                          child: const Text('Start clearing photos'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    ),
  );
}

class _PaperSticker extends StatelessWidget {
  const _PaperSticker({
    required this.label,
    required this.icon,
    required this.angle,
  });
  final String label;
  final IconData icon;
  final double angle;

  @override
  Widget build(BuildContext context) => Transform.rotate(
    angle: angle,
    child: Container(
      width: 142,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xfffff8f2),
        borderRadius: BorderRadius.circular(6),
        boxShadow: const [
          BoxShadow(
            color: Color(0x330e0507),
            blurRadius: 18,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 17, color: const Color(0xff905d61)),
          const SizedBox(height: 10),
          Text(
            label,
            style: const TextStyle(
              color: Color(0xff493735),
              fontSize: 13,
              height: 1.15,
            ),
          ),
        ],
      ),
    ),
  );
}

class _TinyStar extends StatelessWidget {
  const _TinyStar({required this.size});
  final double size;

  @override
  Widget build(BuildContext context) =>
      Icon(Icons.star_rounded, size: size, color: const Color(0xffffe9ac));
}
