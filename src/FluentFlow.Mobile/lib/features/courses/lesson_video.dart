import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:video_player/video_player.dart';

import '../../core/services/audio_prefs.dart';
import '../../l10n/app_localizations.dart';
import '../podcasts/podcast_provider.dart' show formatPodcastTime;
import 'course_ui.dart';

/// Vídeo da aula: retoma a posição, avisa do progresso e renova o link se ele expirar.
class LessonVideo extends StatefulWidget {
  /// Link da API ou ficheiro já descarregado.
  final Uri source;
  final int startMs;
  final double rate;
  final ValueChanged<double> onRateChanged;
  final ValueChanged<int> onProgress;
  final VoidCallback onPlay;
  final VoidCallback onEnded;

  /// Pede um link novo. Null se não for possível.
  final Future<Uri?> Function() onRenew;

  const LessonVideo({
    super.key,
    required this.source,
    required this.startMs,
    required this.rate,
    required this.onRateChanged,
    required this.onProgress,
    required this.onPlay,
    required this.onEnded,
    required this.onRenew,
  });

  @override
  State<LessonVideo> createState() => LessonVideoState();
}

class LessonVideoState extends State<LessonVideo> {
  static const _reportEveryMs = 10000;

  VideoPlayerController? _controller;
  bool _failed = false;
  bool _wasPlaying = false;
  bool _ended = false;
  late int _lastMs; // última posição boa: depois de um erro o leitor devolve 0
  late int _reportedMs;

  /// Posição a gravar ao sair da aula; null se nada mudou desde o último aviso.
  int? get unsavedMs => _ended || _lastMs == _reportedMs ? null : _lastMs;

  @override
  void initState() {
    super.initState();
    _lastMs = _reportedMs = widget.startMs;
    _open(widget.source);
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  Future<void> pause() async => _controller?.pause();

  Future<void> _open(Uri source, {bool play = false}) async {
    final old = _controller;
    final controller = source.isScheme('file')
        ? VideoPlayerController.file(File.fromUri(source))
        : VideoPlayerController.networkUrl(source);
    setState(() {
      _controller = controller;
      _failed = false;
    });
    await old?.dispose();

    try {
      await controller.initialize();
      if (!mounted || _controller != controller) return;
      final durationMs = controller.value.duration.inMilliseconds;
      // Parado mesmo no fim: recomeçar
      final start = durationMs > 0 && _lastMs > durationMs - 2000 ? 0 : _lastMs;
      if (start > 0) await controller.seekTo(Duration(milliseconds: start));
      await controller.setPlaybackSpeed(widget.rate);
      if (!mounted || _controller != controller) return;
      controller.addListener(_onChanged);
      setState(() {});
      if (play) await controller.play();
    } catch (_) {
      if (mounted && _controller == controller) setState(() => _failed = true);
    }
  }

  Future<void> _retry() async {
    setState(() => _failed = false);
    final source = await widget.onRenew();
    if (!mounted) return;
    if (source == null) {
      setState(() => _failed = true);
    } else {
      await _open(source, play: true);
    }
  }

  void _onChanged() {
    final controller = _controller;
    if (controller == null || !mounted) return;
    final value = controller.value;

    if (value.hasError) {
      controller.removeListener(_onChanged);
      setState(() => _failed = true);
      return;
    }

    final ms = value.position.inMilliseconds;
    if (ms > 0) _lastMs = ms;

    if (value.isCompleted) {
      if (!_ended) {
        _ended = true;
        _wasPlaying = false;
        widget.onEnded();
      }
      return;
    }
    if (value.isPlaying) _ended = false;

    if (value.isPlaying && !_wasPlaying) widget.onPlay();
    final paused = !value.isPlaying && _wasPlaying && !value.isBuffering;
    _wasPlaying = value.isPlaying || (_wasPlaying && value.isBuffering);

    if ((paused && _lastMs != _reportedMs) || (_lastMs - _reportedMs).abs() >= _reportEveryMs) {
      _reportedMs = _lastMs;
      widget.onProgress(_lastMs);
    }
  }

  Future<void> _setRate(double rate) async {
    widget.onRateChanged(rate);
    await _controller?.setPlaybackSpeed(rate);
  }

  Future<void> _openFullscreen() async {
    final controller = _controller;
    if (controller == null) return;

    // A app está fixa na vertical: só aqui se roda
    await SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
    await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    if (mounted) {
      await Navigator.of(context, rootNavigator: true).push(
        MaterialPageRoute<void>(
          fullscreenDialog: true,
          builder: (context) => Scaffold(
            backgroundColor: Colors.black,
            body: _VideoSurface(
              controller: controller,
              rate: widget.rate,
              onRateChanged: _setRate,
              isFullscreen: true,
              onToggleFullscreen: () => Navigator.of(context).pop(),
            ),
          ),
        ),
      );
    }
    await SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
    await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final controller = _controller;

    return AspectRatio(
      aspectRatio: 16 / 9,
      child: ColoredBox(
        color: Colors.black,
        child: _failed
            ? Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Text(
                      l10n.courseVideoError,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                  TextButton(
                    style: TextButton.styleFrom(foregroundColor: Colors.white),
                    onPressed: _retry,
                    child: Text(l10n.commonRetry),
                  ),
                ],
              )
            : controller == null || !controller.value.isInitialized
            ? const Center(child: CircularProgressIndicator(color: Colors.white))
            : _VideoSurface(
                key: ValueKey(controller),
                controller: controller,
                rate: widget.rate,
                onRateChanged: _setRate,
                isFullscreen: false,
                onToggleFullscreen: _openFullscreen,
              ),
      ),
    );
  }
}

/// Imagem e comandos do vídeo, na página ou em ecrã inteiro.
class _VideoSurface extends StatefulWidget {
  final VideoPlayerController controller;
  final double rate;
  final ValueChanged<double> onRateChanged;
  final bool isFullscreen;
  final VoidCallback onToggleFullscreen;

  const _VideoSurface({
    super.key,
    required this.controller,
    required this.rate,
    required this.onRateChanged,
    required this.isFullscreen,
    required this.onToggleFullscreen,
  });

  @override
  State<_VideoSurface> createState() => _VideoSurfaceState();
}

class _VideoSurfaceState extends State<_VideoSurface> {
  static const _seekStep = Duration(seconds: 5);

  late double _rate = widget.rate;
  bool _visible = true;
  double? _dragMs;
  Timer? _hideTimer;

  VideoPlayerController get _c => widget.controller;

  @override
  void didUpdateWidget(_VideoSurface old) {
    super.didUpdateWidget(old);
    _rate = widget.rate;
  }

  @override
  void dispose() {
    _hideTimer?.cancel();
    super.dispose();
  }

  void _show() {
    setState(() => _visible = true);
    _hideTimer?.cancel();
    _hideTimer = Timer(const Duration(seconds: 3), () {
      if (mounted && _c.value.isPlaying && _dragMs == null) setState(() => _visible = false);
    });
  }

  void _toggleControls() {
    if (!_visible) {
      _show();
    } else if (_c.value.isPlaying) {
      _hideTimer?.cancel();
      setState(() => _visible = false);
    }
  }

  Future<void> _togglePlay() async {
    if (_c.value.isPlaying) {
      await _c.pause();
    } else {
      await _c.play();
    }
    if (mounted) _show();
  }

  Future<void> _seekBy(Duration step) async {
    final target = _c.value.position + step;
    final duration = _c.value.duration;
    await _c.seekTo(target < Duration.zero ? Duration.zero : (target > duration ? duration : target));
    if (mounted) _show();
  }

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<VideoPlayerValue>(
    valueListenable: _c,
    builder: (context, value, _) => GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _toggleControls,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Center(
            child: AspectRatio(
              aspectRatio: value.aspectRatio,
              child: VideoPlayer(_c),
            ),
          ),
          if (_visible || !value.isPlaying) _controls(context, value),
          if (value.isBuffering && value.isPlaying)
            const IgnorePointer(child: CircularProgressIndicator(color: Colors.white)),
        ],
      ),
    ),
  );

  Widget _controls(BuildContext context, VideoPlayerValue value) {
    final l10n = AppLocalizations.of(context)!;
    final durationMs = value.duration.inMilliseconds;
    final positionMs = _dragMs ?? value.position.inMilliseconds.toDouble();

    return Positioned.fill(
      child: ColoredBox(
        color: Colors.black38,
        child: IconTheme(
          data: const IconThemeData(color: Colors.white),
          child: SafeArea(
            top: widget.isFullscreen,
            bottom: widget.isFullscreen,
            left: widget.isFullscreen,
            right: widget.isFullscreen,
            child: Column(
              children: [
                const Spacer(),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton(
                      tooltip: '-5 s',
                      color: Colors.white,
                      iconSize: 32,
                      icon: const Icon(Icons.replay_5),
                      onPressed: () => _seekBy(-_seekStep),
                    ),
                    const SizedBox(width: 20),
                    IconButton(
                      tooltip: value.isPlaying ? l10n.coursePause : l10n.commonPlay,
                      color: Colors.white,
                      iconSize: 56,
                      icon: Icon(value.isPlaying ? Icons.pause_circle_filled : Icons.play_circle_filled),
                      onPressed: _togglePlay,
                    ),
                    const SizedBox(width: 20),
                    IconButton(
                      tooltip: '+5 s',
                      color: Colors.white,
                      iconSize: 32,
                      icon: const Icon(Icons.forward_5),
                      onPressed: () => _seekBy(_seekStep),
                    ),
                  ],
                ),
                const Spacer(),
                SizedBox(
                  height: 44,
                  child: Row(
                    children: [
                      const SizedBox(width: 12),
                      Text(formatPodcastTime(positionMs.round()), style: _timeStyle),
                      Expanded(
                        child: Slider(
                          value: positionMs.clamp(0, durationMs > 0 ? durationMs : 1).toDouble(),
                          max: durationMs > 0 ? durationMs.toDouble() : 1,
                          activeColor: Colors.white,
                          inactiveColor: Colors.white38,
                          onChanged: (v) => setState(() => _dragMs = v),
                          onChangeEnd: (v) async {
                            await _c.seekTo(Duration(milliseconds: v.round()));
                            if (!mounted) return;
                            _dragMs = null;
                            _show();
                          },
                        ),
                      ),
                      Text(formatPodcastTime(durationMs), style: _timeStyle),
                      PopupMenuButton<double>(
                        tooltip: l10n.podcastsSpeed,
                        initialValue: _rate,
                        onSelected: (rate) {
                          setState(() => _rate = rate);
                          widget.onRateChanged(rate);
                        },
                        itemBuilder: (_) => [
                          for (final rate in CoursePrefs.rates)
                            PopupMenuItem(value: rate, child: Text(AudioPrefs.formatRate(rate))),
                        ],
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
                          child: Text(AudioPrefs.formatRate(_rate), style: _timeStyle),
                        ),
                      ),
                      IconButton(
                        tooltip: l10n.courseFullscreen,
                        color: Colors.white,
                        icon: Icon(widget.isFullscreen ? Icons.fullscreen_exit : Icons.fullscreen),
                        onPressed: widget.onToggleFullscreen,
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
  }

  static const _timeStyle = TextStyle(color: Colors.white, fontSize: 13);
}
