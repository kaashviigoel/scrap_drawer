import 'package:flutter/material.dart';

class AddScrapScreen extends StatelessWidget {
  const AddScrapScreen({super.key});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.all(32),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 620),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('ADD A SCRAP', style: Theme.of(context).textTheme.labelLarge),
              const SizedBox(height: 8),
              Text('Keep a small thing', style: Theme.of(context).textTheme.displaySmall),
              const SizedBox(height: 12),
              Text('The form will become live when we connect local storage.', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 32),
              const TextField(enabled: false, decoration: InputDecoration(labelText: 'A tiny title', border: OutlineInputBorder())),
              const SizedBox(height: 16),
              const TextField(enabled: false, maxLines: 4, decoration: InputDecoration(labelText: 'What do you want to remember?', border: OutlineInputBorder())),
              const SizedBox(height: 16),
              FilledButton.icon(onPressed: null, icon: Icon(Icons.add_photo_alternate_outlined), label: Text('Add a photo later')),
            ]),
          ),
        ),
      );
}
