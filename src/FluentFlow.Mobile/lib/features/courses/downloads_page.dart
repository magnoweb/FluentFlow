import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/downloads/course_downloader.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/theme/app_theme.dart';
import '../../shared/widgets/ff_app_bar.dart';
import '../../shared/widgets/ff_loading.dart';
import 'course_downloads.dart';
import 'course_ui.dart';

final _downloadedProvider = FutureProvider.autoDispose<(List<DownloadedUnit>, int)>((ref) async {
  // Recalcular quando um download começa, acaba ou falha
  ref.watch(courseDownloadsProvider.select((s) => [for (final e in s.entries) '${e.key}${e.value.failed}'].join()));
  final downloader = ref.read(courseDownloaderProvider);
  final active = ref.read(courseDownloadsProvider);
  return (
    await downloader.downloaded(include: active.keys.toSet()),
    // Com um download em curso, o ficheiro a meio é o dele
    active.values.any((d) => !d.failed) ? 0 : await downloader.unfinishedBytes(),
  );
});

/// Tudo o que está guardado no telemóvel, por unidade.
class DownloadsPage extends ConsumerStatefulWidget {
  const DownloadsPage({super.key});

  @override
  ConsumerState<DownloadsPage> createState() => _DownloadsPageState();
}

class _DownloadsPageState extends ConsumerState<DownloadsPage> {
  /// Na selecção, representa os downloads a meio.
  static const _unfinishedKey = '';

  final Set<String> _selected = {}; // caminhos dos ficheiros
  bool _deleting = false;

  void _select(Iterable<String> keys, bool selected) =>
      setState(() => selected ? _selected.addAll(keys) : _selected.removeAll(keys));

  /// true: tudo; null: uma parte; false: nada.
  bool? _stateOf(Iterable<String> keys) {
    final count = keys.where(_selected.contains).length;
    if (count == 0) return false;
    return count == keys.length ? true : null;
  }

  Future<void> _deleteSelected(Set<String> keys, String size) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await confirmDialog(
      context,
      title: l10n.downloadsDeleteTitle(size),
      text: l10n.downloadsDeleteText,
      action: l10n.commonDelete,
    );
    if (!confirmed || !mounted) return;
    setState(() => _deleting = true);
    final downloader = ref.read(courseDownloaderProvider);
    try {
      if (keys.contains(_unfinishedKey)) await downloader.removeUnfinished();
      await downloader.removeFiles(keys.where((k) => k != _unfinishedKey));
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.commonError)));
      }
    } finally {
      if (mounted) {
        setState(() {
          _deleting = false;
          _selected.clear();
        });
        ref.invalidate(_downloadedProvider);
        ref.invalidate(courseStorageProvider);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final downloaded = ref.watch(_downloadedProvider);

    return Scaffold(
      appBar: FFAppBar(title: l10n.navDownloads),
      body: SafeArea(
        child: downloaded.when(
          skipLoadingOnReload: true,
          loading: () => const FFLoading(),
          error: (e, _) => CourseError(error: e, onRetry: () => ref.invalidate(_downloadedProvider)),
          data: (data) {
            final (units, unfinished) = data;
            return units.isEmpty && unfinished == 0 ? _empty(l10n) : _content(l10n, units, unfinished);
          },
        ),
      ),
    );
  }

  Widget _empty(AppLocalizations l10n) => Center(
    child: Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.download_outlined, size: 48, color: Colors.grey.shade600),
          const SizedBox(height: 12),
          Text(l10n.downloadsEmpty, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          Text(l10n.downloadsEmptyHint, textAlign: TextAlign.center),
        ],
      ),
    ),
  );

  Widget _content(AppLocalizations l10n, List<DownloadedUnit> units, int unfinished) {
    // Em curso ou falhados: têm os seus próprios botões e não se seleccionam
    final active = ref.watch(courseDownloadsProvider.select((s) => s.keys.join(','))).split(',').toSet();

    // Tamanho de cada linha que se pode seleccionar, pelo primeiro ficheiro
    final sizes = {
      for (final unit in units)
        if (!active.contains(unit.unit.id))
          for (final item in unit.items) item.paths.first: item.bytes,
      if (unfinished > 0) _unfinishedKey: unfinished,
    };
    final selectable = {
      for (final unit in units)
        if (!active.contains(unit.unit.id)) ..._pathsOf(unit),
      if (unfinished > 0) _unfinishedKey,
    };
    final selected = _selected.intersection(selectable);
    final total = units.fold(unfinished, (sum, u) => sum + u.bytes);
    final selectedSize = _size(l10n, selected.fold(0, (sum, key) => sum + (sizes[key] ?? 0)));

    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                l10n.downloadsTotal(_size(l10n, total)),
                style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
              ),
              if (selectable.isNotEmpty)
                CheckboxListTile(
                  controlAffinity: ListTileControlAffinity.leading,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 8),
                  title: Text(l10n.downloadsSelectAll),
                  tristate: true,
                  value: _stateOf(selectable),
                  onChanged: _deleting ? null : (_) => _select(selectable, _stateOf(selectable) != true),
                ),
              const SizedBox(height: 4),
              for (final unit in units) _unit(l10n, unit, isActive: active.contains(unit.unit.id)),
              if (unfinished > 0)
                Card(
                  child: CheckboxListTile(
                    controlAffinity: ListTileControlAffinity.leading,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 8),
                    title: Text(l10n.downloadsUnfinished),
                    subtitle: Text(_size(l10n, unfinished)),
                    value: _selected.contains(_unfinishedKey),
                    onChanged: _deleting ? null : (value) => _select([_unfinishedKey], value ?? false),
                  ),
                ),
            ],
          ),
        ),
        if (selected.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                style: FilledButton.styleFrom(backgroundColor: Colors.red.shade700),
                icon: _deleting
                    ? const SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(Icons.delete_outline),
                label: Text(l10n.downloadsDeleteSelected(selectedSize)),
                onPressed: _deleting ? null : () => _deleteSelected(selected, selectedSize),
              ),
            ),
          ),
      ],
    );
  }

  static List<String> _pathsOf(DownloadedUnit unit) => [for (final item in unit.items) ...item.paths];

  Widget _unit(AppLocalizations l10n, DownloadedUnit downloaded, {required bool isActive}) {
    final unit = downloaded.unit;
    final title = unit.title.isEmpty
        ? l10n.downloadsOldUnit
        : '${l10n.courseUnit(unit.number)} · ${unit.title}';
    const titleStyle = TextStyle(fontWeight: FontWeight.w600);

    if (isActive) {
      return Card(
        margin: const EdgeInsets.only(bottom: 10),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Text(title, style: titleStyle),
              ),
              UnitDownloadTile(courseId: downloaded.courseId, unit: unit),
            ],
          ),
        ),
      );
    }

    final paths = _pathsOf(downloaded);
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      clipBehavior: Clip.antiAlias,
      child: ExpansionTile(
        key: PageStorageKey(unit.id),
        shape: const Border(), // sem as linhas por cima e por baixo
        tilePadding: const EdgeInsets.only(left: 8, right: 16),
        leading: Checkbox(
          semanticLabel: title,
          tristate: true,
          value: _stateOf(paths),
          onChanged: _deleting ? null : (_) => _select(paths, _stateOf(paths) != true),
        ),
        title: Text(title, style: titleStyle),
        subtitle: Text(_size(l10n, downloaded.bytes)),
        children: [for (final item in downloaded.items) _item(l10n, item)],
      ),
    );
  }

  Widget _item(AppLocalizations l10n, DownloadedItem item) {
    final (icon, label) = switch (item.kind) {
      'Video' => (Icons.movie_outlined, l10n.downloadsVideo),
      'Pdf' => (Icons.picture_as_pdf_outlined, 'PDF'),
      DownloadedItem.phrases => (Icons.format_quote, l10n.downloadsPhrases(item.paths.length)),
      DownloadedItem.other => (Icons.insert_drive_file_outlined, l10n.downloadsOther(item.paths.length)),
      _ => (Icons.headphones_outlined, audioLabel(l10n, item.kind)),
    };
    final isOther = item.kind == DownloadedItem.other;

    return CheckboxListTile(
      dense: true,
      controlAffinity: ListTileControlAffinity.leading,
      contentPadding: const EdgeInsets.only(left: 28, right: 16),
      title: Text(isOther ? label : item.lessonTitle),
      subtitle: Text(isOther ? _size(l10n, item.bytes) : '$label · ${_size(l10n, item.bytes)}'),
      secondary: Icon(icon, color: AppTheme.primary),
      value: _stateOf(item.paths) == true,
      onChanged: _deleting ? null : (value) => _select(item.paths, value ?? false),
    );
  }

  String _size(AppLocalizations l10n, int bytes) => formatBytes(bytes, l10n.localeName);
}
