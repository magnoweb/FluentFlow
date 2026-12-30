import 'dart:async';
import 'dart:io';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:open_filex/open_filex.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../data/downloads/course_downloader.dart';
import '../../data/dto/course_dto.dart';
import '../../data/repositories/course_repository.dart';
import '../../domain/sync/sync_service.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/theme/app_theme.dart';
import '../../shared/widgets/ff_app_bar.dart';
import '../../shared/widgets/ff_loading.dart';
import '../podcasts/podcast_provider.dart' show formatPodcastTime;
import '../shell/app_shell.dart';
import 'course_downloads.dart';
import 'course_ui.dart';
import 'lesson_video.dart';

/// Uma aula: vídeo, frases, áudios, PDF e notas.
class LessonPage extends ConsumerStatefulWidget {
  final String lessonId;
  const LessonPage({super.key, required this.lessonId});

  @override
  ConsumerState<LessonPage> createState() => _LessonPageState();
}

class _LessonPageState extends ConsumerState<LessonPage> {
  final _video = GlobalKey<LessonVideoState>();
  final _notes = TextEditingController();
  Timer? _notesTimer;

  late final CourseRepository _repo;
  late final CourseDownloader _downloader;
  ProviderContainer? _container;

  LessonDetailDto? _lesson;
  Uri? _videoSource;
  Object? _error;
  CoursePrefs _prefs = const CoursePrefs();
  bool _completed = false;
  bool _addingToDeck = false;
  final Set<String> _added = {}; // levadas para o deck nesta visita
  final Set<String> _revealed = {}; // traduções abertas com um toque

  // Um só leitor para frases e áudios: toca uma coisa de cada vez
  final AudioPlayer _audio = AudioPlayer();
  final List<StreamSubscription<Object?>> _subs = [];
  String? _playing; // id da frase, ou tipo do áudio
  bool _paused = false;
  Duration _position = Duration.zero;
  Duration _duration = Duration.zero;
  List<String> _queue = [];
  int _playId = 0; // muda a cada pedido: um que ficou para trás já não mexe no ecrã

  @override
  void initState() {
    super.initState();
    _repo = ref.read(courseRepositoryProvider);
    _downloader = ref.read(courseDownloaderProvider);
    _subs.addAll([
      _audio.onPlayerComplete.listen((_) => _onAudioEnded()),
      _audio.onPositionChanged.listen((p) {
        if (mounted) setState(() => _position = p);
      }),
      _audio.onDurationChanged.listen((d) {
        if (mounted) setState(() => _duration = d);
      }),
    ]);
    _load();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _container ??= ProviderScope.containerOf(context, listen: false);
  }

  @override
  void deactivate() {
    // Aqui e não no dispose: o vídeo, que é filho, ainda existe
    _saveOnLeave();
    super.deactivate();
  }

  @override
  void dispose() {
    _notesTimer?.cancel();
    for (final sub in _subs) {
      sub.cancel();
    }
    _audio.dispose();
    _notes.dispose();
    super.dispose();
  }

  void _saveOnLeave() {
    final lesson = _lesson;
    if (lesson == null) return;
    final notes = _notesTimer?.isActive ?? false ? _notes.text : null;
    final positionMs = _video.currentState?.unsavedMs;
    _notesTimer?.cancel();

    final container = _container;
    void refresh() => container?.invalidate(courseMapProvider(lesson.courseId));
    if (notes == null && positionMs == null) {
      Future.microtask(refresh);
    } else {
      _repo.saveProgress(lesson.id, positionMs: positionMs, notes: notes).whenComplete(refresh);
    }
  }

  // ── Carregar ───────────────────────────────────────────────────────────────
  Future<void> _load() async {
    setState(() => _error = null);
    try {
      final prefs = await CoursePrefs.load();
      final lesson = await _repo.getLesson(widget.lessonId);
      final videoSource = await _videoOf(lesson);
      if (!mounted) return;
      setState(() {
        _prefs = prefs;
        _lesson = lesson;
        _videoSource = videoSource;
        _completed = lesson.progress.isCompleted;
        _notes.text = lesson.progress.notes ?? '';
      });
    } catch (e) {
      if (mounted) setState(() => _error = e);
    }
  }

  /// Os links duram algumas horas: pedir a aula de novo renova-os.
  Future<bool> _renewLinks() async {
    try {
      final lesson = await _repo.getLesson(widget.lessonId);
      if (!mounted) return false;
      setState(() => _lesson = lesson);
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<Uri?> _videoOf(LessonDetailDto lesson) async {
    final video = lesson.assets.where((a) => a.kind == 'Video').firstOrNull;
    if (video == null) return null;
    final file = await _downloader.find(video.url);
    return file?.uri ?? Uri.parse(_repo.mediaUrl(video.url));
  }

  LessonAssetDto? _asset(String kind) => _lesson?.assets.where((a) => a.kind == kind).firstOrNull;

  void _setPrefs(CoursePrefs prefs) {
    setState(() => _prefs = prefs);
    prefs.save();
  }

  void _snack(String text, {SnackBarAction? action}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text), action: action));
  }

  // ── Áudio ──────────────────────────────────────────────────────────────────
  String? _audioUrl(String key) =>
      _asset(key)?.url ?? _lesson?.phrases.where((p) => p.id == key).firstOrNull?.audioUrl;

  Future<void> _play(String key, {List<String> queue = const [], bool renewed = false}) async {
    final id = ++_playId;
    final url = _audioUrl(key);
    if (url == null) return;
    setState(() {
      _playing = key;
      _paused = false;
      _queue = queue;
      _position = _duration = Duration.zero;
    });
    await _video.currentState?.pause();
    try {
      await _audio.stop();
      if (id != _playId) return;
      final File? file = await _downloader.find(url);
      if (id != _playId) return;
      await _audio.play(file != null ? DeviceFileSource(file.path) : UrlSource(_repo.mediaUrl(url)));
    } catch (_) {
      if (!mounted || id != _playId) return;
      if (!renewed && await _renewLinks()) {
        if (id == _playId) await _play(key, queue: queue, renewed: true);
        return;
      }
      if (!mounted) return;
      await _stopAudio();
      if (mounted) _snack(AppLocalizations.of(context)!.podcastsAudioError);
    }
  }

  Future<void> _stopAudio() async {
    _playId++;
    if (mounted) {
      setState(() {
        _playing = null;
        _queue = [];
      });
    }
    await _audio.stop();
  }

  Future<void> _togglePause() async {
    final pause = !_paused;
    setState(() => _paused = pause);
    if (pause) {
      await _audio.pause();
    } else {
      await _video.currentState?.pause();
      await _audio.resume();
    }
  }

  /// Ao mudar de aba a aula continua aberta, mas não a tocar.
  void _pauseAll() {
    _video.currentState?.pause();
    final playing = _playing;
    if (playing == null || _paused) return;
    _asset(playing) != null ? _togglePause() : _stopAudio();
  }

  void _onAudioEnded() {
    if (!mounted) return;
    if (_queue.isEmpty) {
      setState(() => _playing = null);
    } else {
      _play(_queue.first, queue: _queue.sublist(1));
    }
  }

  void _playAll() {
    final ids = [
      for (final p in _lesson!.phrases)
        if (p.audioUrl != null) p.id,
    ];
    if (ids.isNotEmpty) _play(ids.first, queue: ids.sublist(1));
  }

  // ── Progresso ──────────────────────────────────────────────────────────────
  void _setCompleted(bool value) {
    setState(() => _completed = value);
    _repo.saveProgress(widget.lessonId, isCompleted: value);
  }

  void _onVideoEnded() {
    setState(() => _completed = true);
    _repo.saveProgress(widget.lessonId, positionMs: 0, isCompleted: true);
    _snack(AppLocalizations.of(context)!.courseLessonFinished);
  }

  void _onNotesChanged(String _) {
    _notesTimer?.cancel();
    _notesTimer = Timer(const Duration(seconds: 1), () => _repo.saveProgress(widget.lessonId, notes: _notes.text));
  }

  // ── Deck ───────────────────────────────────────────────────────────────────
  Future<void> _addToDeck(List<LessonPhraseDto> phrases) async {
    final l10n = AppLocalizations.of(context)!;
    setState(() => _addingToDeck = true);
    try {
      final result = await _repo.addToDeck(_lesson!.courseId, [for (final p in phrases) p.id]);
      if (!mounted) return;
      setState(() => _added.addAll(phrases.map((p) => p.id)));
      final deckId = result.deckId;
      _snack(
        result.added == 0 ? l10n.courseDeckAlreadyThere : l10n.courseDeckAdded(result.added),
        action: deckId == null
            ? null
            : SnackBarAction(label: l10n.courseOpenDeckShort, onPressed: () => context.go('/decks/$deckId')),
      );
    } catch (_) {
      _snack(l10n.courseSaveError);
    } finally {
      if (mounted) setState(() => _addingToDeck = false);
    }
  }

  Future<void> _openPdf(LessonAssetDto pdf) async {
    var opened = false;
    try {
      final file = await _downloader.find(pdf.url);
      opened = file != null
          ? (await OpenFilex.open(file.path)).type == ResultType.done
          : await launchUrl(Uri.parse(_repo.mediaUrl(pdf.url)), mode: LaunchMode.externalApplication);
    } catch (_) {
      // sem app para abrir
    }
    if (!opened && mounted) _snack(AppLocalizations.of(context)!.coursePdfError);
  }

  // ── UI ─────────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    ref.listen(currentTabProvider, (_, tab) {
      if (tab != AppTab.courses) _pauseAll();
    });

    final l10n = AppLocalizations.of(context)!;
    final lesson = _lesson;
    if (lesson == null) {
      return Scaffold(
        appBar: FFAppBar(title: l10n.navCourses),
        body: _error == null ? const FFLoading() : CourseError(error: _error!, onRetry: _load),
      );
    }

    final videoSource = _videoSource;
    final audios = [for (final a in lesson.assets) if (a.kind != 'Video' && a.kind != 'Pdf') a];
    final pdfs = [for (final a in lesson.assets) if (a.kind == 'Pdf') a];
    final tabs = <(String, Widget)>[
      if (lesson.phrases.isNotEmpty) (l10n.courseTabPhrases, _phrasesTab(l10n, lesson)),
      if (audios.isNotEmpty) (l10n.courseTabAudio, _audioTab(l10n, audios)),
      if (pdfs.isNotEmpty) (l10n.courseTabMaterial, _materialTab(l10n, pdfs)),
      (l10n.courseTabNotes, _notesTab(l10n)),
    ];
    // Com o teclado aberto não cabe tudo: as notas têm prioridade
    final typing = MediaQuery.viewInsetsOf(context).bottom > 0;

    return Scaffold(
      appBar: FFAppBar(
        title: lesson.title,
        actions: [
          if (_completed)
            PopupMenuButton<void>(
              itemBuilder: (_) => [
                PopupMenuItem(onTap: () => _setCompleted(false), child: Text(l10n.courseLessonUndo)),
              ],
            ),
        ],
      ),
      body: SafeArea(
        child: DefaultTabController(
          length: tabs.length,
          child: Column(
            children: [
              if (videoSource != null)
                LessonVideo(
                  key: _video,
                  source: videoSource,
                  // Aula concluída: quem volta quer rever desde o início
                  startMs: lesson.progress.isCompleted ? 0 : lesson.progress.positionMs,
                  rate: _prefs.rate,
                  onRateChanged: (rate) => _setPrefs(_prefs.copyWith(rate: rate)),
                  onProgress: (ms) => _repo.saveProgress(widget.lessonId, positionMs: ms),
                  onPlay: () {
                    if (_playing != null) _stopAudio();
                  },
                  onEnded: _onVideoEnded,
                  onRenew: () async {
                    if (!await _renewLinks()) return null;
                    return _videoOf(_lesson!);
                  },
                ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    '${l10n.courseUnitDay(lesson.unitNumber, lesson.day)} · ${lessonTypeLabel(l10n, lesson.type)}',
                    style: TextStyle(color: Colors.grey.shade700),
                  ),
                ),
              ),
              TabBar(tabs: [for (final (label, _) in tabs) Tab(text: label)]),
              Expanded(child: TabBarView(children: [for (final (_, view) in tabs) view])),
              if (!typing) _bottomBar(l10n, lesson),
            ],
          ),
        ),
      ),
    );
  }

  Widget _bottomBar(AppLocalizations l10n, LessonDetailDto lesson) {
    final next = lesson.nextLessonId;
    return Material(
      elevation: 6,
      color: Theme.of(context).colorScheme.surface,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
        child: SizedBox(
          width: double.infinity,
          child: !_completed
              ? FilledButton.icon(
                  icon: const Icon(Icons.check),
                  label: Text(l10n.courseLessonMarkDone),
                  onPressed: () => _setCompleted(true),
                )
              : next != null
              ? FilledButton.icon(
                  icon: const Icon(Icons.arrow_forward),
                  label: Text(
                    l10n.courseNextIs(lesson.nextLessonTitle ?? ''),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  onPressed: () => context.pushReplacement('/courses/lessons/$next'),
                )
              : OutlinedButton.icon(
                  icon: const Icon(Icons.check_circle, color: Colors.green),
                  label: Text(l10n.courseLessonDone),
                  onPressed: () => context.canPop() ? context.pop() : context.go('/courses'),
                ),
        ),
      ),
    );
  }

  Widget _phrasesTab(AppLocalizations l10n, LessonDetailDto lesson) {
    final toAdd = phrasesToAdd(lesson.phrases, _added);
    final playingPhrase = lesson.phrases.any((p) => p.id == _playing);

    return ListView.builder(
      key: const PageStorageKey('phrases'),
      padding: const EdgeInsets.only(bottom: 16),
      itemCount: lesson.phrases.length + 1,
      itemBuilder: (context, index) {
        if (index > 0) return _phrase(l10n, lesson.phrases[index - 1]);
        return Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  OutlinedButton.icon(
                    icon: Icon(playingPhrase ? Icons.stop : Icons.playlist_play),
                    label: Text(playingPhrase ? l10n.courseStop : l10n.coursePlayAll),
                    onPressed: playingPhrase ? _stopAudio : _playAll,
                  ),
                  if (toAdd.isNotEmpty)
                    OutlinedButton.icon(
                      icon: const Icon(Icons.playlist_add),
                      label: Text(l10n.courseDeckAddMany(toAdd.length)),
                      onPressed: _addingToDeck ? null : () => _addToDeck(toAdd),
                    ),
                ],
              ),
              SwitchListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 4),
                dense: true,
                title: Text(l10n.podcastsShowTranslation),
                value: _prefs.showTranslation,
                onChanged: (value) => _setPrefs(_prefs.copyWith(showTranslation: value)),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _phrase(AppLocalizations l10n, LessonPhraseDto phrase) {
    final playing = phrase.id == _playing;
    final inDeck = phrase.inDeck || _added.contains(phrase.id);
    final translation = phrase.translation;
    final hidden = !_prefs.showTranslation && !_revealed.contains(phrase.id);

    return Material(
      color: playing ? AppTheme.primary.withValues(alpha: 0.08) : Colors.transparent,
      child: ListTile(
        leading: IconButton(
          tooltip: '${l10n.commonPlay}: ${phrase.text}',
          color: AppTheme.primary,
          icon: Icon(playing ? Icons.stop : Icons.volume_up),
          onPressed: phrase.audioUrl == null ? null : () => playing ? _stopAudio() : _play(phrase.id),
        ),
        title: Text(phrase.text),
        subtitle: translation == null
            ? null
            : Text(
                hidden ? l10n.courseReveal : translation,
                style: hidden ? const TextStyle(decoration: TextDecoration.underline) : null,
              ),
        onTap: hidden ? () => setState(() => _revealed.add(phrase.id)) : null,
        trailing: inDeck
            ? Padding(
                padding: const EdgeInsets.all(12),
                child: Icon(Icons.playlist_add_check, color: Colors.green, semanticLabel: l10n.courseDeckInDeck),
              )
            : IconButton(
                tooltip: canAddToDeck(phrase) ? l10n.courseDeckAdd : l10n.courseDeckReviewFirst,
                icon: const Icon(Icons.playlist_add),
                onPressed: _addingToDeck || !canAddToDeck(phrase) ? null : () => _addToDeck([phrase]),
              ),
      ),
    );
  }

  Widget _audioTab(AppLocalizations l10n, List<LessonAssetDto> audios) => ListView(
    children: [
      for (final audio in audios)
        Builder(
          builder: (context) {
            final active = audio.kind == _playing;
            final durationMs = active && _duration > Duration.zero ? _duration.inMilliseconds : audio.durationMs;
            return Column(
              children: [
                ListTile(
                  leading: IconButton(
                    tooltip: active && !_paused ? l10n.coursePause : l10n.commonPlay,
                    color: AppTheme.primary,
                    iconSize: 36,
                    icon: Icon(active && !_paused ? Icons.pause_circle : Icons.play_circle),
                    onPressed: () => active ? _togglePause() : _play(audio.kind),
                  ),
                  title: Text(audioLabel(l10n, audio.kind)),
                  subtitle: Text(
                    active
                        ? '${formatPodcastTime(_position.inMilliseconds)} / ${formatPodcastTime(durationMs)}'
                        : formatPodcastTime(durationMs),
                  ),
                ),
                if (active && durationMs > 0)
                  Slider(
                    value: _position.inMilliseconds.clamp(0, durationMs).toDouble(),
                    max: durationMs.toDouble(),
                    onChanged: (v) => setState(() => _position = Duration(milliseconds: v.round())),
                    onChangeEnd: (v) => _audio.seek(Duration(milliseconds: v.round())),
                  ),
              ],
            );
          },
        ),
    ],
  );

  Widget _materialTab(AppLocalizations l10n, List<LessonAssetDto> pdfs) => ListView(
    children: [
      for (final (i, pdf) in pdfs.indexed)
        ListTile(
          leading: const Icon(Icons.picture_as_pdf_outlined, color: AppTheme.primary),
          title: Text(pdfs.length == 1 ? l10n.courseOpenPdf : '${l10n.courseOpenPdf} ${i + 1}'),
          trailing: const Icon(Icons.open_in_new),
          onTap: () => _openPdf(pdf),
        ),
    ],
  );

  Widget _notesTab(AppLocalizations l10n) => Padding(
    padding: const EdgeInsets.all(16),
    child: TextField(
      controller: _notes,
      onChanged: _onNotesChanged,
      expands: true,
      maxLines: null,
      maxLength: 4000,
      textAlignVertical: TextAlignVertical.top,
      textCapitalization: TextCapitalization.sentences,
      decoration: InputDecoration(
        hintText: l10n.courseNotesLabel,
        helperText: l10n.courseNotesHint,
        counterText: '',
      ),
    ),
  );
}
