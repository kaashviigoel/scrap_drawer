import 'package:flutter/material.dart';

import '../../widgets/scrap_mark.dart';

class LandingScreen extends StatelessWidget {
  const LandingScreen({super.key, required this.onEnter});
  final VoidCallback onEnter;
  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xff4a3935),
    body: Stack(
      children: [
        Positioned(
          right: -90,
          top: -80,
          child: Container(
            width: 340,
            height: 340,
            decoration: const BoxDecoration(
              color: Color(0xff80685d),
              shape: BoxShape.circle,
            ),
          ),
        ),
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 620),
            child: Padding(
              padding: const EdgeInsets.all(40),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const ScrapMark(size: 60, dark: false),
                  const SizedBox(height: 28),
                  Text(
                    'Make room for the\nphotos you love.',
                    style: Theme.of(context).textTheme.displayMedium?.copyWith(
                      color: const Color(0xfffffefd),
                      height: 1.05,
                    ),
                  ),
                  const SizedBox(height: 18),
                  const Text(
                    'Pick an album. Swipe through it. Keep what still feels like you.',
                    style: TextStyle(color: Color(0xffe8ddd4), fontSize: 18),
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
      ],
    ),
  );
}
