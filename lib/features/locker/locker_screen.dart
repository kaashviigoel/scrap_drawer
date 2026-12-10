import 'dart:io';

import 'package:flutter/material.dart';

import '../add_scrap/add_scrap_screen.dart';
import '../../models/scrap.dart';
import '../../state/scrap_store.dart';
import '../../widgets/soundtrack_player.dart';

class LockerScreen extends StatelessWidget {
  const LockerScreen({
    super.key,
    required this.store,
    required this.onAddPrivate,
  });
  final ScrapStore store;
  final VoidCallback onAddPrivate;
  @override
  Widget build(BuildContext context) {
    final memories = store.privateScraps.reversed.toList();
    final compact = MediaQuery.sizeOf(context).width < 700;
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xffe8dddc), Color(0xffeee8e4), Color(0xffded0d1)],
        ),
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          compact ? 20 : 46,
          compact ? 24 : 42,
          compact ? 20 : 46,
          compact ? 16 : 28,
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1080),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                compact
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'THE PRIVATE SHELF',
                            style: Theme.of(context).textTheme.labelLarge,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Small things, kept softly out of sight',
                            style: Theme.of(context).textTheme.displaySmall,
                          ),
                          const SizedBox(height: 14),
                          FilledButton.icon(
                            onPressed: onAddPrivate,
                            icon: const Icon(Icons.add),
                            label: const Text('Add private memory'),
                          ),
                        ],
                      )
                    : Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'THE PRIVATE SHELF',
                                  style: Theme.of(context).textTheme.labelLarge,
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Small things, kept softly out of sight',
                                  style: Theme.of(
                                    context,
                                  ).textTheme.displaySmall,
                                ),
                              ],
                            ),
                          ),
                          FilledButton.icon(
                            onPressed: onAddPrivate,
                            icon: const Icon(Icons.add),
                            label: const Text('Add private memory'),
                          ),
                        ],
                      ),
                const SizedBox(height: 14),
                const Text(
                  'These stay off the main board. You are the only person who gets this little key.',
                ),
                const SizedBox(height: 26),
                Expanded(
                  child: memories.isEmpty
                      ? _LockerEmpty(onAdd: onAddPrivate)
                      : SingleChildScrollView(
                          child: Wrap(
                            spacing: 14,
                            runSpacing: 14,
                            children: memories
                                .map(
                                  (scrap) => _PrivateCard(
                                    scrap: scrap,
                                    onTap: () => _open(context, scrap),
                                  ),
                                )
                                .toList(),
                          ),
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _open(BuildContext context, Scrap scrap) => showDialog<void>(
    context: context,
    builder: (_) => Dialog(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 600),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      scrap.title,
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              if (scrap.imagePaths.isNotEmpty) ...[
                const SizedBox(height: 18),
                SizedBox(
                  height: 300,
                  child: PageView(
                    children: scrap.imagePaths
                        .map(
                          (path) => ClipRRect(
                            borderRadius: BorderRadius.circular(14),
                            child: Image.file(File(path), fit: BoxFit.cover),
                          ),
                        )
                        .toList(),
                  ),
                ),
              ],
              if (scrap.note.isNotEmpty) ...[
                const SizedBox(height: 16),
                Text(
                  scrap.note,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ],
              if (scrap.songUrl != null) ...[
                const SizedBox(height: 16),
                SoundtrackPlayer(
                  title: scrap.songTitle ?? 'Song link',
                  url: scrap.songUrl!,
                ),
              ],
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  TextButton.icon(
                    onPressed: () {
                      Navigator.pop(context);
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => AddScrapScreen(
                            store: store,
                            existing: scrap,
                            onSaved: () => Navigator.of(context).pop(),
                          ),
                        ),
                      );
                    },
                    icon: const Icon(Icons.edit_outlined),
                    label: const Text('Edit memory'),
                  ),
                  TextButton.icon(
                    onPressed: () async {
                      Navigator.pop(context);
                      await store.deleteScrap(scrap);
                    },
                    style: TextButton.styleFrom(
                      foregroundColor: const Color(0xff8a4545),
                    ),
                    icon: const Icon(Icons.delete_outline),
                    label: const Text('Delete memory'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _LockerEmpty extends StatelessWidget {
  const _LockerEmpty({required this.onAdd});
  final VoidCallback onAdd;
  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    alignment: Alignment.center,
    padding: const EdgeInsets.all(40),
    decoration: BoxDecoration(
      color: const Color(0xfff8f3ef),
      border: Border.all(color: const Color(0xffd7c4c5)),
      borderRadius: BorderRadius.circular(24),
    ),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: const BoxDecoration(
            color: Color(0xffd9c3c5),
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.lock_person_outlined,
            size: 34,
            color: Color(0xff694951),
          ),
        ),
        const SizedBox(height: 14),
        Text(
          'Nothing is tucked away yet',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        const Text(
          'Make a private memory for notes, photos, or moments that deserve their own quiet corner.',
        ),
        const SizedBox(height: 18),
        OutlinedButton(onPressed: onAdd, child: const Text('Add to Locker')),
      ],
    ),
  );
}

class _PrivateCard extends StatefulWidget {
  const _PrivateCard({required this.scrap, required this.onTap});
  final Scrap scrap;
  final VoidCallback onTap;

  @override
  State<_PrivateCard> createState() => _PrivateCardState();
}

class _PrivateCardState extends State<_PrivateCard> {
  var _hovering = false;

  @override
  Widget build(BuildContext context) => MouseRegion(
    onEnter: (_) => setState(() => _hovering = true),
    onExit: (_) => setState(() => _hovering = false),
    child: AnimatedScale(
      duration: const Duration(milliseconds: 160),
      curve: Curves.easeOutBack,
      scale: _hovering ? 1.035 : 1,
      child: InkWell(
        onTap: widget.onTap,
        borderRadius: BorderRadius.circular(18),
        child: Ink(
          width: 238,
          decoration: BoxDecoration(
            color: const Color(0xfff9f4ef),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xffd4bec1)),
            boxShadow: const [
              BoxShadow(
                color: Color(0x20593c45),
                blurRadius: 14,
                offset: Offset(0, 8),
              ),
            ],
          ),
          child: Stack(
            children: [
              Padding(
                padding: const EdgeInsets.all(10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (widget.scrap.imagePaths.isNotEmpty)
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: SizedBox(
                          height: 164,
                          width: double.infinity,
                          child: Image.file(
                            File(widget.scrap.imagePaths.first),
                            fit: BoxFit.cover,
                          ),
                        ),
                      )
                    else
                      Container(
                        height: 136,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: const Color(0xffddd0cf),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.lock_outline,
                          color: Color(0xff694951),
                        ),
                      ),
                    Padding(
                      padding: const EdgeInsets.all(6),
                      child: Text(
                        widget.scrap.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                  ],
                ),
              ),
              const Positioned(top: 15, right: 15, child: _PrivateBadge()),
              if (widget.scrap.songTitle != null ||
                  widget.scrap.songUrl != null)
                const Positioned(
                  top: 17,
                  right: 54,
                  child: _LockerMusicSticker(),
                ),
              Positioned(
                top: -3,
                left: 76,
                child: Transform.rotate(
                  angle: -.08,
                  child: Container(
                    width: 76,
                    height: 21,
                    color: const Color(0x887e5963),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _PrivateBadge extends StatelessWidget {
  const _PrivateBadge();
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(7),
    decoration: const BoxDecoration(
      color: Color(0xeef8f3ef),
      shape: BoxShape.circle,
    ),
    child: const Icon(Icons.lock_rounded, size: 14, color: Color(0xff694951)),
  );
}

class _LockerMusicSticker extends StatelessWidget {
  const _LockerMusicSticker();

  @override
  Widget build(BuildContext context) => Container(
    width: 27,
    height: 27,
    decoration: const BoxDecoration(
      color: Color(0xfffff0c9),
      shape: BoxShape.circle,
    ),
    child: const Icon(
      Icons.music_note_rounded,
      size: 16,
      color: Color(0xff76554c),
    ),
  );
}
