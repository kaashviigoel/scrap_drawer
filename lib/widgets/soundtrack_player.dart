import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'package:webview_flutter/webview_flutter.dart';

class SoundtrackPlayer extends StatefulWidget {
  const SoundtrackPlayer({super.key, required this.title, required this.url});
  final String title;
  final String url;
  @override
  State<SoundtrackPlayer> createState() => _SoundtrackPlayerState();
}

class _SoundtrackPlayerState extends State<SoundtrackPlayer> {
  final _player = AudioPlayer();
  var _loading = false;
  bool get _isRemoteUrl {
    final uri = Uri.tryParse(widget.url);
    return uri != null && (uri.scheme == 'http' || uri.scheme == 'https');
  }

  String? get _spotifyTrackId {
    final uri = Uri.tryParse(widget.url);
    if (uri == null) return null;
    if (uri.scheme == 'spotify' &&
        uri.pathSegments.length >= 2 &&
        uri.pathSegments.first == 'track') {
      return uri.pathSegments[1];
    }
    if (!uri.host.contains('spotify.com')) return null;
    final segments = uri.pathSegments;
    final trackIndex = segments.indexOf('track');
    return trackIndex >= 0 && segments.length > trackIndex + 1
        ? segments[trackIndex + 1]
        : null;
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  Future<void> _toggle() async {
    if (_player.playing) {
      await _player.pause();
      if (mounted) setState(() {});
      return;
    }
    try {
      setState(() {
        _loading = true;
      });
      if (!_isRemoteUrl) {
        await _player.setFilePath(widget.url);
      } else {
        await _player.setUrl(widget.url);
      }
      await _player.play();
      if (mounted) setState(() => _loading = false);
    } catch (_) {
      if (mounted) {
        setState(() => _loading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('This audio file could not be played.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final spotifyTrackId = _spotifyTrackId;
    if (spotifyTrackId != null) {
      return _SpotifyTrackCard(
        title: widget.title == 'Song link'
            ? 'A song for this memory'
            : widget.title,
        trackId: spotifyTrackId,
      );
    }
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xffebe6df),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              IconButton(
                onPressed: _loading ? null : _toggle,
                iconSize: 34,
                icon: Icon(
                  _player.playing
                      ? Icons.pause_circle_filled
                      : Icons.play_circle_fill,
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const Text(
                      'soundtrack',
                      style: TextStyle(fontSize: 12, color: Color(0xff665b54)),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SpotifyTrackCard extends StatefulWidget {
  const _SpotifyTrackCard({required this.title, required this.trackId});
  final String title;
  final String trackId;

  @override
  State<_SpotifyTrackCard> createState() => _SpotifyTrackCardState();
}

class _SpotifyTrackCardState extends State<_SpotifyTrackCard> {
  var _playerVisible = false;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => setState(() => _playerVisible = !_playerVisible),
          borderRadius: BorderRadius.circular(18),
          child: Ink(
            height: 82,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              color: const Color(0xfff7f1ef),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: const Color(0xffdfc8c9)),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x145a3b45),
                  blurRadius: 12,
                  offset: Offset(0, 5),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: const BoxDecoration(
                    color: Color(0xff704957),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.music_note_rounded,
                    color: Color(0xfffff9f5),
                    size: 25,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      const SizedBox(height: 3),
                      const Text(
                        'Spotify preview · play here',
                        style: TextStyle(
                          fontSize: 12,
                          color: Color(0xff756b68),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Icon(
                  _playerVisible
                      ? Icons.keyboard_arrow_up_rounded
                      : Icons.play_circle_fill_rounded,
                  color: Color(0xff704957),
                  size: _playerVisible ? 30 : 38,
                ),
              ],
            ),
          ),
        ),
      ),
      AnimatedSize(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        child: _playerVisible
            ? Padding(
                padding: const EdgeInsets.only(top: 10),
                child: SizedBox(
                  // Spotify's compact embed has a 152px player surface. A
                  // taller WebView leaves an empty white strip underneath.
                  height: 154,
                  child: _SpotifyEmbed(trackId: widget.trackId),
                ),
              )
            : const SizedBox.shrink(),
      ),
    ],
  );
}

class _SpotifyEmbed extends StatefulWidget {
  const _SpotifyEmbed({required this.trackId});
  final String trackId;

  @override
  State<_SpotifyEmbed> createState() => _SpotifyEmbedState();
}

class _SpotifyEmbedState extends State<_SpotifyEmbed> {
  late final WebViewController _controller = WebViewController()
    ..setJavaScriptMode(JavaScriptMode.unrestricted)
    ..loadRequest(
      Uri.parse(
        'https://open.spotify.com/embed/track/${widget.trackId}?utm_source=scrap_drawer',
      ),
    );

  @override
  Widget build(BuildContext context) => Container(
    clipBehavior: Clip.antiAlias,
    decoration: BoxDecoration(
      color: const Color(0xffe9e2df),
      borderRadius: BorderRadius.circular(14),
    ),
    child: WebViewWidget(controller: _controller),
  );
}
