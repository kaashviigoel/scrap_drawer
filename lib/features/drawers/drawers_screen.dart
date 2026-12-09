import 'package:flutter/material.dart';

class DrawersScreen extends StatelessWidget {
  const DrawersScreen({super.key});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.all(32),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 800),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('DRAWERS', style: Theme.of(context).textTheme.labelLarge),
              const SizedBox(height: 8),
              Text('Sort your little things', style: Theme.of(context).textTheme.displaySmall),
              const SizedBox(height: 12),
              Text('These will become real, editable collections once storage is connected.', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 32),
              const Wrap(spacing: 12, runSpacing: 12, children: [
                Chip(avatar: Icon(Icons.sentiment_satisfied_alt_outlined), label: Text('happy things')),
                Chip(avatar: Icon(Icons.people_outline), label: Text('people')),
                Chip(avatar: Icon(Icons.format_quote_outlined), label: Text('words')),
                Chip(avatar: Icon(Icons.interests_outlined), label: Text('random')),
              ]),
            ]),
          ),
        ),
      );
}
