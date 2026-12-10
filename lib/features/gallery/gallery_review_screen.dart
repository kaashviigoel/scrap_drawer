import 'dart:async';
import 'dart:io';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:photo_manager/photo_manager.dart';
import 'package:flutter/services.dart';

import '../../state/scrap_store.dart';

/// The main decluttering flow: access device photos, choose an album, then
/// swipe through a shuffled queue. Discard deletes from the system library.
class GalleryReviewScreen extends StatefulWidget {
  const GalleryReviewScreen({super.key, required this.store});
  final ScrapStore store;

  @override
  State<GalleryReviewScreen> createState() => _GalleryReviewScreenState();
}

class _GalleryReviewScreenState extends State<GalleryReviewScreen>
    with WidgetsBindingObserver {
  static const _macPhotos = MethodChannel('scrap_drawer/photos');
  final _random = Random();
  PermissionState? _permission;
  List<AssetPathEntity> _albums = const [];
  List<AssetEntity> _queue = const [];
  List<AssetEntity> _discarded = const [];
  AssetPathEntity? _album;
  bool _loading = true;
  bool _reviewingTray = false;
  bool _committingDeletes = false;
  bool _requestInFlight = false;
  bool _usingPermissionRecovery = false;
  String? _libraryError;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(_requestAccess());
  }

  @override
  void dispose() {
    if (_usingPermissionRecovery) {
      unawaited(PhotoManager.setIgnorePermissionCheck(false));
    }
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && _permission?.hasAccess != true) {
      unawaited(_requestAccess());
    }
  }

  Future<void> _requestAccess() async {
    if (_requestInFlight) return;
    _requestInFlight = true;
    setState(() {
      _loading = true;
      _libraryError = null;
    });
    try {
      // Ask PhotoKit itself on macOS. This avoids treating a stale plugin
      // status as the source of truth when the user has already allowed us.
      if (Platform.isMacOS && await _requestMacPhotoAccess()) {
        await _loadMacLibrary();
        return;
      }
      const option = PermissionRequestOption();
      final current = await PhotoManager.getPermissionState(
        requestOption: option,
      ).timeout(const Duration(seconds: 5));
      if (current.hasAccess) {
        await _loadAlbums(current);
        return;
      }
      // A permission dialogue should never be able to leave the app on an
      // infinite spinner (which was happening on macOS).
      final permission = await PhotoManager.requestPermissionExtend().timeout(
        const Duration(seconds: 12),
      );
      if (!mounted) return;
      if (!permission.hasAccess) {
        if (await _recoverGrantedMacLibrary()) return;
        setState(() {
          _permission = permission;
          _loading = false;
        });
        return;
      }
      await _loadAlbums(permission);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _libraryError =
            'Scrap Drawer could not reach your photo library. Allow Photos access in System Settings, then try again.';
      });
    } finally {
      _requestInFlight = false;
    }
  }

  Future<bool> _requestMacPhotoAccess() async {
    try {
      return await _macPhotos.invokeMethod<bool>('requestReadWrite') ?? false;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
  }

  Future<void> _loadMacLibrary() async {
    await PhotoManager.setIgnorePermissionCheck(true);
    _usingPermissionRecovery = true;
    await _loadAlbums(PermissionState.authorized);
  }

  /// Some ad-hoc macOS debug builds can receive a stale denied state from
  /// PhotoKit even after the user has granted Photos access. Probe the actual
  /// library once; native PhotoKit still enforces the real OS permission.
  Future<bool> _recoverGrantedMacLibrary() async {
    try {
      await PhotoManager.setIgnorePermissionCheck(true);
      final albums = await PhotoManager.getAssetPathList(
        type: RequestType.common,
        hasAll: true,
      ).timeout(const Duration(seconds: 8));
      if (albums.isEmpty || !mounted) {
        await PhotoManager.setIgnorePermissionCheck(false);
        return false;
      }
      _usingPermissionRecovery = true;
      setState(() {
        _permission = PermissionState.authorized;
        _albums = albums;
        _loading = false;
      });
      return true;
    } catch (_) {
      await PhotoManager.setIgnorePermissionCheck(false);
      return false;
    }
  }

  Future<void> _loadAlbums(PermissionState permission) async {
    final albums = await PhotoManager.getAssetPathList(
      type: RequestType.common,
      hasAll: true,
    ).timeout(const Duration(seconds: 12));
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
    try {
      final assets = await album
          .getAssetListPaged(page: 0, size: 500)
          .timeout(const Duration(seconds: 12));
      assets.shuffle(_random);
      if (!mounted) return;
      setState(() {
        _queue = assets;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _album = null;
        _libraryError = 'That album could not be loaded. Please try again.';
      });
    }
  }

  Future<void> _decide(bool keep) async {
    final asset = _queue.isEmpty ? null : _queue.first;
    if (asset == null) return;
    setState(() {
      _queue = _queue.skip(1).toList(growable: false);
      if (!keep) _discarded = [..._discarded, asset];
    });
  }

  void _restoreFromTray(AssetEntity asset) {
    setState(
      () =>
          _discarded = _discarded.where((item) => item.id != asset.id).toList(),
    );
  }

  Future<void> _commitDeletes() async {
    if (_discarded.isEmpty || _committingDeletes) return;
    setState(() => _committingDeletes = true);
    try {
      final ids = _discarded.map((asset) => asset.id).toList();
      final deletedIds = await PhotoManager.editor.deleteWithIds(ids);
      if (!mounted) return;
      setState(() {
        _discarded = _discarded
            .where((asset) => !deletedIds.contains(asset.id))
            .toList();
        _reviewingTray = _discarded.isNotEmpty;
      });
      if (_discarded.isNotEmpty && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Some photos could not be deleted. They are still in your tray.',
            ),
          ),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Nothing was deleted. Check Photos permission and try again.',
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _committingDeletes = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: const Color(0xfff2ece8),
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xffeadbdd), Color(0xfff5efeb), Color(0xffeee4df)],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 22, 24, 24),
                child: _loading ? const _LibraryLoading() : _content(theme),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _content(ThemeData theme) {
    if (_libraryError != null) {
      return _LibraryProblem(
        message: _libraryError!,
        onTryAgain: _requestAccess,
        onOpenSettings: PhotoManager.openSetting,
      );
    }
    if (_permission?.hasAccess != true) {
      return _PermissionState(
        denied:
            _permission == PermissionState.denied ||
            _permission == PermissionState.restricted,
        onTryAgain: _requestAccess,
        onOpenSettings: PhotoManager.openSetting,
      );
    }
    if (_album == null) {
      return _AlbumPicker(albums: _albums, onPick: _chooseAlbum);
    }
    if (_reviewingTray) {
      return _CleanupTray(
        assets: _discarded,
        deleting: _committingDeletes,
        onRestore: _restoreFromTray,
        onBack: () => setState(() => _reviewingTray = false),
        onDelete: _commitDeletes,
      );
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
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: () => setState(() => _reviewingTray = true),
          icon: const Icon(Icons.delete_outline_rounded),
          label: Text(
            _discarded.isEmpty
                ? 'Exit for now'
                : 'Review ${_discarded.length} queued for deletion',
          ),
        ),
      ],
    );
  }
}

class _PermissionState extends StatelessWidget {
  const _PermissionState({
    required this.denied,
    required this.onTryAgain,
    required this.onOpenSettings,
  });
  final bool denied;
  final VoidCallback onTryAgain;
  final Future<void> Function() onOpenSettings;
  @override
  Widget build(BuildContext context) => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: const BoxDecoration(
            color: Color(0xffffdfdf),
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.photo_library_outlined,
            size: 42,
            color: Color(0xff85514d),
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
          label: const Text('Try photo access again'),
        ),
        if (denied)
          TextButton(
            onPressed: onOpenSettings,
            child: const Text('Still blocked? Open device settings'),
          ),
      ],
    ),
  );
}

class _CleanupTray extends StatelessWidget {
  const _CleanupTray({
    required this.assets,
    required this.deleting,
    required this.onRestore,
    required this.onBack,
    required this.onDelete,
  });
  final List<AssetEntity> assets;
  final bool deleting;
  final ValueChanged<AssetEntity> onRestore;
  final VoidCallback onBack;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        children: [
          IconButton(
            onPressed: onBack,
            icon: const Icon(Icons.arrow_back_rounded),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: Text(
              'One last look',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
          ),
        ],
      ),
      const SizedBox(height: 4),
      const Text(
        'Tap × on anything you changed your mind about. Nothing has been deleted yet.',
      ),
      const SizedBox(height: 16),
      Expanded(
        child: assets.isEmpty
            ? const Center(child: Text('Your cleanup tray is empty.'))
            : GridView.builder(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                ),
                itemCount: assets.length,
                itemBuilder: (context, index) => _TrayTile(
                  asset: assets[index],
                  onRestore: () => onRestore(assets[index]),
                ),
              ),
      ),
      if (assets.isNotEmpty) ...[
        const SizedBox(height: 14),
        FilledButton.icon(
          style: FilledButton.styleFrom(
            minimumSize: const Size.fromHeight(54),
            backgroundColor: const Color(0xff7d3e42),
          ),
          onPressed: deleting ? null : onDelete,
          icon: deleting
              ? const SizedBox.square(
                  dimension: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : const Icon(Icons.delete_forever_outlined),
          label: Text(
            deleting ? 'Deleting…' : 'Delete ${assets.length} permanently',
          ),
        ),
      ],
    ],
  );
}

class _TrayTile extends StatelessWidget {
  const _TrayTile({required this.asset, required this.onRestore});
  final AssetEntity asset;
  final VoidCallback onRestore;
  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(14),
    child: Stack(
      fit: StackFit.expand,
      children: [
        FutureBuilder<Uint8List?>(
          future: asset.thumbnailDataWithSize(const ThumbnailSize(360, 360)),
          builder: (context, snapshot) => snapshot.data == null
              ? const ColoredBox(color: Color(0xffe8ddd7))
              : Image.memory(snapshot.data!, fit: BoxFit.cover),
        ),
        Positioned(
          top: 5,
          right: 5,
          child: Material(
            color: const Color(0xdfffffff),
            shape: const CircleBorder(),
            child: IconButton(
              tooltip: 'Keep this photo',
              onPressed: onRestore,
              icon: const Icon(Icons.close_rounded, size: 18),
            ),
          ),
        ),
      ],
    ),
  );
}

class _LibraryLoading extends StatelessWidget {
  const _LibraryLoading();

  @override
  Widget build(BuildContext context) => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 72,
          height: 72,
          decoration: const BoxDecoration(
            color: Color(0xffffffff),
            shape: BoxShape.circle,
            boxShadow: [BoxShadow(color: Color(0x220d0620), blurRadius: 20)],
          ),
          child: const Center(child: CircularProgressIndicator()),
        ),
        const SizedBox(height: 18),
        Text(
          'Opening your photo library…',
          style: Theme.of(context).textTheme.titleMedium,
        ),
      ],
    ),
  );
}

class _LibraryProblem extends StatelessWidget {
  const _LibraryProblem({
    required this.message,
    required this.onTryAgain,
    required this.onOpenSettings,
  });
  final String message;
  final VoidCallback onTryAgain;
  final Future<void> Function() onOpenSettings;

  @override
  Widget build(BuildContext context) => Center(
    child: Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xfffffbff),
        borderRadius: BorderRadius.circular(28),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1b2c1513),
            blurRadius: 24,
            offset: Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.photo_library_outlined,
            size: 44,
            color: Color(0xff85514d),
          ),
          const SizedBox(height: 16),
          Text(
            'Photos needs permission',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 10),
          Text(message, textAlign: TextAlign.center),
          const SizedBox(height: 20),
          FilledButton(onPressed: onTryAgain, child: const Text('Try again')),
          TextButton(
            onPressed: onOpenSettings,
            child: const Text('Open device settings'),
          ),
        ],
      ),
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
        'Choose your little mess.',
        style: Theme.of(
          context,
        ).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800),
      ),
      const SizedBox(height: 8),
      const Text('A small shuffle, one photo at a time. No endless scrolling.'),
      const SizedBox(height: 24),
      Expanded(
        child: albums.isEmpty
            ? const Center(child: Text('No photo albums found yet.'))
            : GridView.builder(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 14,
                  mainAxisSpacing: 14,
                  childAspectRatio: 1.08,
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

class _AlbumTile extends StatefulWidget {
  const _AlbumTile({required this.album, required this.onTap});
  final AssetPathEntity album;
  final VoidCallback onTap;

  @override
  State<_AlbumTile> createState() => _AlbumTileState();
}

class _AlbumTileState extends State<_AlbumTile> {
  var _hovering = false;

  IconData get _emptyIcon {
    final name = widget.album.name.toLowerCase();
    if (name.contains('video')) return Icons.movie_filter_rounded;
    if (name.contains('favorite')) return Icons.star_rounded;
    if (name.contains('screen')) return Icons.screenshot_monitor_rounded;
    if (name.contains('selfie')) return Icons.face_retouching_natural_rounded;
    if (name.contains('live')) return Icons.motion_photos_on_rounded;
    if (name.contains('portrait')) return Icons.portrait_rounded;
    return Icons.photo_library_outlined;
  }

  Future<(int, AssetEntity?)> _preview() async {
    final count = await widget.album.assetCountAsync;
    if (count == 0) return (count, null);
    final assets = await widget.album.getAssetListPaged(page: 0, size: 1);
    return (count, assets.isEmpty ? null : assets.first);
  }

  List<Color> get _emptyColours {
    const palettes = [
      [Color(0xffefd7d7), Color(0xfffff5e8)],
      [Color(0xffd9e2e5), Color(0xfff2ece6)],
      [Color(0xffe4d9cc), Color(0xfffff8e8)],
      [Color(0xffdfd5e5), Color(0xfff7eff4)],
    ];
    return palettes[widget.album.name.hashCode.abs() % palettes.length];
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<(int, AssetEntity?)>(
    future: _preview(),
    builder: (context, snapshot) {
      final asset = snapshot.data?.$2;
      final empty = asset == null;
      return MouseRegion(
        onEnter: (_) => setState(() => _hovering = true),
        onExit: (_) => setState(() => _hovering = false),
        child: AnimatedScale(
          duration: const Duration(milliseconds: 170),
          curve: Curves.easeOutBack,
          scale: _hovering ? 1.025 : 1,
          child: InkWell(
            onTap: widget.onTap,
            borderRadius: BorderRadius.circular(24),
            child: Ink(
              decoration: BoxDecoration(
                gradient: empty
                    ? LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: _emptyColours,
                      )
                    : null,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: empty
                      ? const Color(0xffddc8c5)
                      : const Color(0xffe5d7d1),
                ),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x182c1513),
                    blurRadius: 16,
                    offset: Offset(0, 8),
                  ),
                ],
              ),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (asset != null)
                    FutureBuilder<Uint8List?>(
                      future: asset.thumbnailDataWithSize(
                        const ThumbnailSize(640, 520),
                      ),
                      builder: (context, image) => image.data == null
                          ? const SizedBox()
                          : ClipRRect(
                              borderRadius: BorderRadius.circular(23),
                              child: Image.memory(
                                image.data!,
                                fit: BoxFit.cover,
                              ),
                            ),
                    ),
                  if (empty) _EmptyAlbumPreview(icon: _emptyIcon),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(23),
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: empty
                            ? const [Color(0x00ffffff), Color(0x220b0605)]
                            : const [Color(0x00000000), Color(0xd52d1715)],
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: empty
                                ? const Color(0x99fffdf9)
                                : const Color(0xcfffffff),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            empty
                                ? Icons.folder_open_rounded
                                : Icons.auto_awesome_mosaic_rounded,
                            size: 18,
                            color: const Color(0xff805550),
                          ),
                        ),
                        const Spacer(),
                        Text(
                          widget.album.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(
                                color: empty
                                    ? const Color(0xff3d302d)
                                    : Colors.white,
                              ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          '${snapshot.data?.$1 ?? 0} ${snapshot.data?.$1 == 1 ? 'item' : 'items'}',
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                color: empty
                                    ? const Color(0xff735e59)
                                    : Colors.white70,
                              ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    },
  );
}

class _EmptyAlbumPreview extends StatelessWidget {
  const _EmptyAlbumPreview({required this.icon});
  final IconData icon;

  @override
  Widget build(BuildContext context) => Center(
    child: Stack(
      alignment: Alignment.center,
      children: [
        Transform.rotate(
          angle: -.12,
          child: Container(
            width: 90,
            height: 106,
            decoration: BoxDecoration(
              color: const Color(0x99fffdfa),
              border: Border.all(color: const Color(0xffead8d1)),
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),
        Transform.rotate(
          angle: .08,
          child: Container(
            width: 92,
            height: 108,
            decoration: BoxDecoration(
              color: const Color(0xfffdf9f5),
              border: Border.all(color: const Color(0xffead8d1)),
              borderRadius: BorderRadius.circular(8),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x18513934),
                  blurRadius: 10,
                  offset: Offset(0, 5),
                ),
              ],
            ),
            child: Icon(icon, color: const Color(0xff97645e), size: 34),
          ),
        ),
      ],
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
                    backgroundColor: const Color(0xfffffbff),
                    foregroundColor: const Color(0xffa3485c),
                    side: const BorderSide(
                      color: Color(0xffe4b8c2),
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
                    backgroundColor: const Color(0xff8a514d),
                    foregroundColor: Colors.white,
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
      color: const Color(0xff251c38),
      borderRadius: BorderRadius.circular(28),
      border: Border.all(color: const Color(0xffffffff), width: 3),
      boxShadow: const [
        BoxShadow(
          color: Color(0x332c1513),
          blurRadius: 28,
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
              color: const Color(0xd1221830),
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
      color: const Color(0xd1221830),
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
      color: keep ? const Color(0xff8a514d) : const Color(0xffc34e68),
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
      color: const Color(0xffffffff),
      border: Border.all(color: const Color(0xffe8cfc8)),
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
