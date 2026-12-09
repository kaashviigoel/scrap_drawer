import 'dart:async';
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:photo_manager/photo_manager.dart';

import '../../state/scrap_store.dart';

/// The main decluttering flow: access device photos, choose an album, then
/// swipe through a shuffled queue. Discard deletes from the system library.
class GalleryReviewScreen extends StatefulWidget {
  const GalleryReviewScreen({super.key, required this.store});
  final ScrapStore store;

  @override
  State<GalleryReviewScreen> createState() => _GalleryReviewScreenState();
}

class _GalleryReviewScreenState extends State<GalleryReviewScreen> {
  final _random = Random();
  PermissionState? _permission;
  List<AssetPathEntity> _albums = const [];
  List<AssetEntity> _queue = const [];
  AssetPathEntity? _album;
  bool _loading = true;
  bool _deleting = false;

  @override
  void initState() {
    super.initState();
    unawaited(_requestAccess());
  }

  Future<void> _requestAccess() async {
    setState(() => _loading = true);
    final permission = await PhotoManager.requestPermissionExtend();
    if (!mounted) return;
    if (!permission.hasAccess) {
      setState(() {
        _permission = permission;
        _loading = false;
      });
      return;
    }
    final albums = await PhotoManager.getAssetPathList(
      type: RequestType.common,
      hasAll: true,
    );
    if (!mounted) return;
    setState(() {
      _permission = permission;
      _albums = albums;
      _loading = false;
    });
  }

  Future<void> _chooseAlbum(AssetPathEntity album) async {
    setState(() {
      _album = album;
      _queue = const [];
      _loading = true;
    });
    final assets = await album.getAssetListPaged(page: 0, size: 500);
    assets.shuffle(_random);
    if (!mounted) return;
    setState(() {
      _queue = assets;
      _loading = false;
    });
  }

  Future<void> _decide(bool keep) async {
    final asset = _queue.isEmpty ? null : _queue.first;
    if (asset == null || _deleting) return;
    setState(() {
      _queue = _queue.skip(1).toList(growable: false);
      _deleting = !keep;
    });
    if (keep) return;
    try {
      await PhotoManager.editor.deleteWithIds([asset.id]);
    } finally {
      if (mounted) setState(() => _deleting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: const Color(0xfffaf7f3),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 22, 24, 24),
              child: _loading
                  ? const Center(child: CircularProgressIndicator())
                  : _content(theme),
            ),
          ),
        ),
      ),
    );
  }

  Widget _content(ThemeData theme) {
    if (_permission?.hasAccess != true) {
      return _PermissionState(onTryAgain: _requestAccess);
    }
    if (_album == null) {
      return _AlbumPicker(albums: _albums, onPick: _chooseAlbum);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            IconButton(
              tooltip: 'Choose another album',
              onPressed: () => setState(() {
                _album = null;
                _queue = const [];
              }),
              icon: const Icon(Icons.arrow_back_rounded),
            ),
            const SizedBox(width: 4),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('REVIEWING', style: theme.textTheme.labelMedium),
                  Text(
                    _album!.name,
                    style: theme.textTheme.headlineSmall,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            _CountPill(count: _queue.length),
          ],
        ),
        const SizedBox(height: 14),
        Text(
          'Swipe right to keep · swipe left to discard',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: const Color(0xff746b65),
          ),
        ),
        const SizedBox(height: 16),
        Expanded(
          child: _queue.isEmpty
              ? _FinishedState(
                  onChooseAnother: () => setState(() => _album = null),
                )
              : _GlideCard(
                  key: ValueKey(_queue.first.id),
                  asset: _queue.first,
                  onDecision: _decide,
                ),
        ),
      ],
    );
  }
}

class _PermissionState extends StatelessWidget {
  const _PermissionState({required this.onTryAgain});
  final VoidCallback onTryAgain;
  @override
  Widget build(BuildContext context) => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: const BoxDecoration(
            color: Color(0xffefe5dc),
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.photo_library_outlined,
            size: 42,
            color: Color(0xff8d4b48),
          ),
        ),
        const SizedBox(height: 20),
        Text(
          'Let’s see your library.',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 9),
        const Text(
          'Allow photo access to choose an album and clear out the photos you do not want to keep.',
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 22),
        FilledButton.icon(
          onPressed: onTryAgain,
          icon: const Icon(Icons.photo_library_rounded),
          label: const Text('Allow photo access'),
        ),
      ],
    ),
  );
}

class _AlbumPicker extends StatelessWidget {
  const _AlbumPicker({required this.albums, required this.onPick});
  final List<AssetPathEntity> albums;
  final ValueChanged<AssetPathEntity> onPick;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        'YOUR PHOTO LIBRARY',
        style: Theme.of(context).textTheme.labelMedium,
      ),
      const SizedBox(height: 8),
      Text(
        'What are we clearing today?',
        style: Theme.of(context).textTheme.headlineMedium,
      ),
      const SizedBox(height: 8),
      const Text(
        'Choose a corner of your library. We’ll shuffle it, one card at a time.',
      ),
      const SizedBox(height: 24),
      Expanded(
        child: albums.isEmpty
            ? const Center(child: Text('No photo albums found yet.'))
            : GridView.builder(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 14,
                  mainAxisSpacing: 14,
                  childAspectRatio: 1.2,
                ),
                itemCount: albums.length,
                itemBuilder: (context, index) => _AlbumTile(
                  album: albums[index],
                  onTap: () => onPick(albums[index]),
                ),
              ),
      ),
    ],
  );
}

class _AlbumTile extends StatelessWidget {
  const _AlbumTile({required this.album, required this.onTap});
  final AssetPathEntity album;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => FutureBuilder<int>(
    future: album.assetCountAsync,
    builder: (context, snapshot) => InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(22),
      child: Ink(
        decoration: BoxDecoration(
          color: const Color(0xffeee6df),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: const Color(0xffded2ca)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.auto_awesome_mosaic_rounded,
                color: Color(0xffa4554c),
              ),
              const Spacer(),
              Text(
                album.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 3),
              Text(
                '${snapshot.data ?? 0} items',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _GlideCard extends StatefulWidget {
  const _GlideCard({super.key, required this.asset, required this.onDecision});
  final AssetEntity asset;
  final ValueChanged<bool> onDecision;
  @override
  State<_GlideCard> createState() => _GlideCardState();
}

class _GlideCardState extends State<_GlideCard> {
  double _dragX = 0;
  bool _dragging = false;
  bool _leaving = false;

  void _finish(double width) {
    if (_dragX.abs() < width * .20) {
      setState(() {
        _dragX = 0;
        _dragging = false;
      });
      return;
    }
    _send(_dragX > 0, width);
  }

  void _send(bool keep, double width) {
    if (_leaving) return;
    setState(() {
      _dragging = false;
      _leaving = true;
      _dragX = keep ? width * 1.35 : -width * 1.35;
    });
    Future<void>.delayed(const Duration(milliseconds: 220), () {
      if (mounted) widget.onDecision(keep);
    });
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final width = constraints.maxWidth;
      final keeping = _dragX >= 0;
      final strength = (_dragX.abs() / width).clamp(0.0, 1.0);
      return Column(
        children: [
          Expanded(
            child: Stack(
              alignment: Alignment.center,
              children: [
                AnimatedOpacity(
                  opacity: strength,
                  duration: const Duration(milliseconds: 80),
                  child: Align(
                    alignment: keeping
                        ? Alignment.centerLeft
                        : Alignment.centerRight,
                    child: _DecisionLabel(keep: keeping),
                  ),
                ),
                GestureDetector(
                  onHorizontalDragStart: (_) =>
                      setState(() => _dragging = true),
                  onHorizontalDragUpdate: (details) =>
                      setState(() => _dragX += details.delta.dx),
                  onHorizontalDragEnd: (_) => _finish(width),
                  child: AnimatedContainer(
                    duration: _dragging
                        ? Duration.zero
                        : const Duration(milliseconds: 220),
                    curve: Curves.easeOutCubic,
                    transform: Matrix4.identity()
                      ..translateByDouble(_dragX, 0, 0, 1)
                      ..rotateZ((_dragX / width) * .10),
                    child: _AssetCanvas(asset: widget.asset),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(54),
                    foregroundColor: const Color(0xff9a3e42),
                    side: const BorderSide(
                      color: Color(0xffc98f8c),
                      width: 1.4,
                    ),
                  ),
                  onPressed: _leaving ? null : () => _send(false, width),
                  icon: const Icon(Icons.close_rounded),
                  label: const Text('Discard'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(54),
                  ),
                  onPressed: _leaving ? null : () => _send(true, width),
                  icon: const Icon(Icons.favorite_rounded),
                  label: const Text('Keep'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Text('Discard removes it from your device library.'),
        ],
      );
    },
  );
}

class _AssetCanvas extends StatelessWidget {
  const _AssetCanvas({required this.asset});
  final AssetEntity asset;
  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    clipBehavior: Clip.antiAlias,
    decoration: BoxDecoration(
      color: const Color(0xffd9d1ca),
      borderRadius: BorderRadius.circular(28),
      boxShadow: const [
        BoxShadow(
          color: Color(0x26000000),
          blurRadius: 22,
          offset: Offset(0, 12),
        ),
      ],
    ),
    child: Stack(
      fit: StackFit.expand,
      children: [
        FutureBuilder<Uint8List?>(
          future: asset.thumbnailDataWithSize(const ThumbnailSize(1000, 1400)),
          builder: (context, snapshot) => snapshot.data == null
              ? const Center(child: CircularProgressIndicator())
              : Image.memory(snapshot.data!, fit: BoxFit.contain),
        ),
        if (asset.type == AssetType.video)
          const Positioned(top: 16, right: 16, child: _VideoPill()),
        Positioned(
          left: 14,
          right: 14,
          bottom: 14,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: const Color(0xca292321),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
              child: Text(
                asset.createDateTime.toLocal().toString().split('.').first,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ),
      ],
    ),
  );
}

class _VideoPill extends StatelessWidget {
  const _VideoPill();
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
    decoration: BoxDecoration(
      color: const Color(0xca292321),
      borderRadius: BorderRadius.circular(99),
    ),
    child: const Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.play_arrow_rounded, color: Colors.white, size: 17),
        SizedBox(width: 3),
        Text(
          'VIDEO',
          style: TextStyle(
            color: Colors.white,
            fontSize: 11,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    ),
  );
}

class _DecisionLabel extends StatelessWidget {
  const _DecisionLabel({required this.keep});
  final bool keep;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
    decoration: BoxDecoration(
      color: keep ? const Color(0xffa65349) : const Color(0xff873c44),
      borderRadius: BorderRadius.circular(99),
    ),
    child: Text(
      keep ? 'KEEP' : 'DISCARD',
      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
    ),
  );
}

class _CountPill extends StatelessWidget {
  const _CountPill({required this.count});
  final int count;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    decoration: BoxDecoration(
      color: const Color(0xffeee6df),
      borderRadius: BorderRadius.circular(99),
    ),
    child: Text(
      '$count left',
      style: const TextStyle(fontWeight: FontWeight.w700),
    ),
  );
}

class _FinishedState extends StatelessWidget {
  const _FinishedState({required this.onChooseAnother});
  final VoidCallback onChooseAnother;
  @override
  Widget build(BuildContext context) => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(
          Icons.auto_awesome_rounded,
          size: 44,
          color: Color(0xffa65349),
        ),
        const SizedBox(height: 12),
        Text(
          'That album is clear.',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 6),
        const Text('Pick another album whenever you feel like it.'),
        const SizedBox(height: 18),
        OutlinedButton(
          onPressed: onChooseAnother,
          child: const Text('Choose another album'),
        ),
      ],
    ),
  );
}
