import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';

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
  String? _error;
  bool get _isDirectAudio {
    final url = Uri.tryParse(widget.url);
    return url != null &&
        (url.path.toLowerCase().endsWith('.mp3') ||
            url.path.toLowerCase().endsWith('.m4a') ||
            url.path.toLowerCase().endsWith('.wav') ||
            url.path.toLowerCase().endsWith('.aac'));
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  Future<void> _toggle() async {
    if (!_isDirectAudio) {
      setState(
        () => _error =
            'Use a direct .mp3, .m4a, .wav, or .aac audio link for in-app playback. Spotify and Apple Music share links cannot be streamed here.',
      );
      return;
    }
    if (_player.playing) {
      await _player.pause();
      if (mounted) setState(() {});
      return;
    }
    try {
      setState(() {
        _loading = true;
        _error = null;
      });
      await _player.setUrl(widget.url);
      await _player.play();
      if (mounted) setState(() => _loading = false);
    } catch (_) {
      if (mounted) {
        setState(() {
          _loading = false;
          _error = 'This audio link could not be played in the app.';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) => Container(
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
        if (_error != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              _error!,
              style: const TextStyle(fontSize: 12, color: Color(0xff884633)),
            ),
          ),
      ],
    ),
  );
}
