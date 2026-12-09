import 'package:flutter/material.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) => const _ScreenFrame(
        eyebrow: 'HOME',
        title: 'Your little drawer',
        description: 'A quiet place for the tiny things you want to keep.',
        child: Card(child: ListTile(leading: Icon(Icons.auto_awesome), title: Text('Open a drawer'), subtitle: Text('Your first random scrap will appear here later.'))),
      );
}

class _ScreenFrame extends StatelessWidget {
  const _ScreenFrame({required this.eyebrow, required this.title, required this.description, required this.child});

  final String eyebrow;
  final String title;
  final String description;
  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.all(32),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 800),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(eyebrow, style: Theme.of(context).textTheme.labelLarge),
                const SizedBox(height: 8),
                Text(title, style: Theme.of(context).textTheme.displaySmall),
                const SizedBox(height: 12),
                Text(description, style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 32),
                child,
              ],
            ),
          ),
        ),
      );
}
