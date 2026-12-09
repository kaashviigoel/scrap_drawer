import 'dart:io';

import 'package:flutter/material.dart';

import '../add_scrap/add_scrap_screen.dart';
import '../../models/scrap.dart';
import '../../state/scrap_store.dart';
import '../../widgets/soundtrack_player.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.store,
    required this.onAddScrap,
    required this.onOpenDrawer,
  });
  final ScrapStore store;
  final VoidCallback onAddScrap;
  final ValueChanged<String> onOpenDrawer;

  @override
  Widget build(BuildContext context) {
    final latest = store.publicScraps.isEmpty ? null : store.publicScraps.last;
    return ColoredBox(
      color: const Color(0xfff7f5f1),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(46, 42, 46, 36),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1180),
            child: ListView(
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _dateLabel(),
                            style: Theme.of(context).textTheme.labelLarge,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Your archive',
                            style: Theme.of(context).textTheme.displaySmall,
                          ),
                        ],
                      ),
                    ),
                    TextButton.icon(
                      onPressed: onAddScrap,
                      icon: const Icon(Icons.add, size: 18),
                      label: const Text('New memory'),
                    ),
                  ],
                ),
                const SizedBox(height: 34),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final stacked = constraints.maxWidth < 780;
                    final latestPanel = _LatestMemory(
                      scrap: latest,
                      onNew: onAddScrap,
                      onOpen: latest == null
                          ? null
                          : () => _showMemory(context, latest),
                    );
                    final details = _ArchiveDetails(
                      store: store,
                      onNew: onAddScrap,
                    );
                    return stacked
                        ? Column(
                            children: [
                              latestPanel,
                              const SizedBox(height: 20),
                              details,
                            ],
                          )
                        : Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(flex: 6, child: latestPanel),
                              const SizedBox(width: 20),
                              Expanded(flex: 4, child: details),
                            ],
                          );
                  },
                ),
                const SizedBox(height: 42),
                Row(
                  children: [
                    Text(
                      'Drawers',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const Spacer(),
                    Text(
                      '${store.collections.length} collections',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 14,
                  runSpacing: 14,
                  children: store.collections.map((collection) {
                    final scraps = store.scrapsIn(collection.id);
                    return _DrawerCard(
                      name: collection.name,
                      count: scraps.length,
                      cover: scraps.isEmpty ? null : scraps.first,
                      onTap: () => onOpenDrawer(collection.id),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _dateLabel() {
    const names = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    final now = DateTime.now();
    return '${names[now.weekday - 1]}, ${months[now.month - 1]} ${now.day}'
        .toUpperCase();
  }

  void _showMemory(BuildContext context, Scrap scrap) => showDialog<void>(
    context: context,
    builder: (context) => _MemoryDialog(
      scrap: scrap,
      collectionName: store.collectionName(scrap.collectionId),
      onEdit: () {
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
    ),
  );
}

class _LatestMemory extends StatelessWidget {
  const _LatestMemory({required this.scrap, required this.onNew, this.onOpen});
  final Scrap? scrap;
  final VoidCallback onNew;
  final VoidCallback? onOpen;
  @override
  Widget build(BuildContext context) => Container(
    clipBehavior: Clip.antiAlias,
    decoration: BoxDecoration(
      color: const Color(0xffded9d1),
      borderRadius: BorderRadius.circular(14),
    ),
    child: AspectRatio(
      aspectRatio: 1.48,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (scrap?.imagePaths.isNotEmpty ?? false)
            Image.file(File(scrap!.imagePaths.first), fit: BoxFit.cover)
          else
            const _QuietEmptyImage(),
          if (scrap != null)
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.transparent,
                    Colors.black.withValues(alpha: .64),
                  ],
                  begin: Alignment.center,
                  end: Alignment.bottomCenter,
                ),
              ),
            ),
          Positioned(
            left: 26,
            right: 26,
            bottom: 24,
            child: scrap == null
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Nothing saved yet',
                        style: TextStyle(
                          color: Color(0xff2d2724),
                          fontSize: 24,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Start with a photo, a sentence, or a song.',
                        style: TextStyle(color: Color(0xff4d4641)),
                      ),
                      const SizedBox(height: 18),
                      OutlinedButton(
                        onPressed: onNew,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xff312824),
                          side: const BorderSide(color: Color(0xff312824)),
                        ),
                        child: const Text('Create a memory'),
                      ),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'MOST RECENT',
                        style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          color: const Color(0xfff5eee9),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        scrap!.title,
                        style: Theme.of(context).textTheme.headlineMedium
                            ?.copyWith(color: Colors.white),
                      ),
                      const SizedBox(height: 12),
                      TextButton(
                        onPressed: onOpen,
                        style: TextButton.styleFrom(
                          foregroundColor: Colors.white,
                          padding: EdgeInsets.zero,
                        ),
                        child: const Text('Open memory  →'),
                      ),
                    ],
                  ),
          ),
        ],
      ),
    ),
  );
}

class _QuietEmptyImage extends StatelessWidget {
  const _QuietEmptyImage();
  @override
  Widget build(BuildContext context) => CustomPaint(painter: _PaperPainter());
}

class _PaperPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = const Color(0xffe7dfd3);
    canvas.drawRect(Offset.zero & size, paint);
    paint.color = const Color(0xffc7b8a8);
    paint.strokeWidth = 1;
    for (var y = 26.0; y < size.height; y += 34) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
    final circle = Paint()..color = const Color(0x22805a48);
    canvas.drawCircle(Offset(size.width * .72, size.height * .28), 96, circle);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _ArchiveDetails extends StatelessWidget {
  const _ArchiveDetails({required this.store, required this.onNew});
  final ScrapStore store;
  final VoidCallback onNew;
  @override
  Widget build(BuildContext context) => Column(
    children: [
      _SidePanel(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'IN THIS DRAWER',
              style: TextStyle(
                letterSpacing: 1.2,
                fontSize: 11,
                color: Color(0xff665b54),
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: _Stat(
                    value: '${store.publicScraps.length}',
                    label: 'memories',
                  ),
                ),
                Container(width: 1, height: 44, color: const Color(0xffded7d0)),
                Expanded(
                  child: _Stat(
                    value:
                        '${store.publicScraps.fold<int>(0, (total, scrap) => total + scrap.imagePaths.length)}',
                    label: 'photos',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 22),
            Text(
              'Every memory stays on this device and is behind your device lock.',
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(height: 1.45),
            ),
          ],
        ),
      ),
      const SizedBox(height: 20),
      _SidePanel(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'MAKE A MEMORY',
              style: TextStyle(
                letterSpacing: 1.2,
                fontSize: 11,
                color: Color(0xff665b54),
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Keep photos, a small note, and the song attached to the moment.',
            ),
            const SizedBox(height: 18),
            FilledButton.icon(
              onPressed: onNew,
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Add memory'),
            ),
          ],
        ),
      ),
    ],
  );
}

class _SidePanel extends StatelessWidget {
  const _SidePanel({required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(24),
    decoration: BoxDecoration(
      color: const Color(0xfffffefd),
      border: Border.all(color: const Color(0xffded7d0)),
      borderRadius: BorderRadius.circular(14),
    ),
    child: child,
  );
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label});
  final String value;
  final String label;
  @override
  Widget build(BuildContext context) => Column(
    children: [
      Text(value, style: Theme.of(context).textTheme.headlineSmall),
      const SizedBox(height: 2),
      Text(
        label,
        style: const TextStyle(fontSize: 12, color: Color(0xff665b54)),
      ),
    ],
  );
}

class _DrawerCard extends StatelessWidget {
  const _DrawerCard({
    required this.name,
    required this.count,
    this.cover,
    required this.onTap,
  });
  final String name;
  final int count;
  final Scrap? cover;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(12),
    child: Container(
      width: 202,
      height: 128,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: const Color(0xffebe6df),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (cover?.imagePaths.isNotEmpty ?? false)
            Image.file(File(cover!.imagePaths.first), fit: BoxFit.cover)
          else
            const ColoredBox(color: Color(0xffe9e3db)),
          DecoratedBox(
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: cover == null ? .04 : .34),
            ),
          ),
          Positioned(
            left: 14,
            right: 14,
            bottom: 12,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: cover == null
                        ? const Color(0xff302b27)
                        : Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  '$count ${count == 1 ? 'memory' : 'memories'}',
                  style: TextStyle(
                    color: cover == null
                        ? const Color(0xff665b54)
                        : Colors.white70,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

class _MemoryDialog extends StatelessWidget {
  const _MemoryDialog({
    required this.scrap,
    required this.collectionName,
    required this.onEdit,
  });
  final Scrap scrap;
  final String collectionName;
  final VoidCallback onEdit;
  @override
  Widget build(BuildContext context) => Dialog(
    backgroundColor: const Color(0xfffffefd),
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 720, maxHeight: 720),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        collectionName.toUpperCase(),
                        style: Theme.of(context).textTheme.labelLarge,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        scrap.title,
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            if (scrap.imagePaths.isNotEmpty) ...[
              const SizedBox(height: 20),
              SizedBox(
                height: 300,
                child: PageView.builder(
                  itemCount: scrap.imagePaths.length,
                  itemBuilder: (_, index) => Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 3),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Image.file(
                        File(scrap.imagePaths[index]),
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                ),
              ),
              Text(
                '${scrap.imagePaths.length} photos',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
            if (scrap.note.isNotEmpty) ...[
              const SizedBox(height: 18),
              Expanded(
                child: SingleChildScrollView(
                  child: Text(
                    scrap.note,
                    style: Theme.of(
                      context,
                    ).textTheme.titleMedium?.copyWith(height: 1.45),
                  ),
                ),
              ),
            ],
            if (scrap.songUrl != null) ...[
              const SizedBox(height: 16),
              SoundtrackPlayer(
                title: scrap.songTitle ?? 'Song link',
                url: scrap.songUrl!,
              ),
            ],
            const SizedBox(height: 12),
            TextButton.icon(
              onPressed: onEdit,
              icon: const Icon(Icons.edit_outlined),
              label: const Text('Edit memory'),
            ),
          ],
        ),
      ),
    ),
  );
}
