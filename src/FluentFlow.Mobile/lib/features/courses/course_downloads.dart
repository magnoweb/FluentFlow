import 'dart:io';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../data/downloads/course_downloader.dart';
import '../../data/dto/course_dto.dart';
import '../../data/local/database.dart';
import '../../domain/sync/sync_service.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/theme/app_theme.dart';
import 'course_ui.dart';

final courseDownloaderProvider = Provider<CourseDownloader>(
  (ref) => CourseDownloader(
    ref.read(courseRepositoryProvider),
    ref.read(databaseProvider).courseDao,
    () async => Directory(p.join((await getApplicationSupportDirectory()).path, 'courses')),
  ),
);

/// Downloads em curso, por unidade. Continuam ao mudar de página.
final courseDownloadsProvider = StateNotifierProvider<CourseDownloads, Map<String, UnitDownload>>(
  (ref) => CourseDownloads(ref.read(courseDownloaderProvider)),
);

/// O que já está no telemóvel, por unidade.
final courseStorageProvider = FutureProvider.autoDispose.family<Map<String, UnitStorage>, String>((ref, courseId) async {
  // Recalcular quando um download começa, acaba ou falha, mas não a cada percentagem
  ref.watch(courseDownloadsProvider.select((s) => [for (final e in s.entries) '${e.key}${e.value.failed}'].join()));
  final downloader = ref.read(courseDownloaderProvider);
  final map = await ref.watch(courseMapProvider(courseId).future);
  return {for (final unit in map.units) unit.id: await downloader.storage(unit)};
});

class UnitDownload {
  final int received;
  final int total;
  final bool waiting;
  final bool failed;

  const UnitDownload({required this.received, required this.total, this.waiting = false, this.failed = false});
}

class CourseDownloads extends StateNotifier<Map<String, UnitDownload>> {
  final CourseDownloader _downloader;
  final Map<String, CancelToken> _tokens = {};
  Future<void> _queue = Future.value(); // uma unidade de cada vez

  CourseDownloads(this._downloader) : super(const {});

  void start(UnitPlan plan) {
    final id = plan.unitId;
    if (_tokens.containsKey(id)) return;
    final token = _tokens[id] = CancelToken();
    _set(id, UnitDownload(received: plan.savedBytes, total: plan.totalBytes, waiting: true));
    _queue = _queue.then((_) => _run(plan, token));
  }

  void cancel(String unitId) {
    _tokens.remove(unitId)?.cancel();
    _remove(unitId);
  }

  Future<void> _run(UnitPlan plan, CancelToken token) async {
    if (token.isCancelled) return;
    final id = plan.unitId;
    final sinceUpdate = Stopwatch()..start();
    var received = plan.savedBytes;
    _set(id, UnitDownload(received: received, total: plan.totalBytes));
    try {
      await _downloader.download(
        plan,
        cancel: token,
        onProgress: (bytes) {
          received = bytes;
          if (token.isCancelled || sinceUpdate.elapsedMilliseconds < 300) return;
          sinceUpdate.reset();
          _set(id, UnitDownload(received: bytes, total: plan.totalBytes));
        },
      );
      if (token.isCancelled) return;
      _tokens.remove(id);
      _remove(id);
    } catch (e) {
      if (token.isCancelled) return;
      debugPrint('Download da unidade falhou: ${e is DioException ? e.type : e}'); // sem o link, que é assinado
      _tokens.remove(id);
      _set(id, UnitDownload(received: received, total: plan.totalBytes, failed: true));
    }
  }

  void _set(String id, UnitDownload value) => state = {...state, id: value};
  void _remove(String id) => state = {...state}..remove(id);
}

/// 1288490188 → "1,2 GB"
String formatBytes(int bytes, String locale) {
  final number = NumberFormat('#,##0.#', locale);
  const mb = 1024 * 1024;
  return bytes >= 1024 * mb ? '${number.format(bytes / (1024 * mb))} GB' : '${(bytes / mb).ceil()} MB';
}

Future<bool> confirmDialog(
  BuildContext context, {
  required String title,
  required String text,
  required String action,
}) async =>
    await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(text),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(AppLocalizations.of(context)!.commonCancel),
          ),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: Text(action)),
        ],
      ),
    ) ??
    false;

/// Descarregar, acompanhar ou apagar os ficheiros de uma unidade.
class UnitDownloadTile extends ConsumerStatefulWidget {
  final String courseId;
  final CourseUnitDto unit;

  const UnitDownloadTile({super.key, required this.courseId, required this.unit});

  @override
  ConsumerState<UnitDownloadTile> createState() => _UnitDownloadTileState();
}

class _UnitDownloadTileState extends ConsumerState<UnitDownloadTile> {
  bool _preparing = false;

  Future<void> _start() async {
    final l10n = AppLocalizations.of(context)!;
    setState(() => _preparing = true);
    try {
      final plan = await ref.read(courseDownloaderProvider).plan(widget.unit);
      final onMobileData = (await Connectivity().checkConnectivity()).contains(ConnectivityResult.mobile);
      if (!mounted) return;
      if (plan.missing.isEmpty) {
        ref.invalidate(courseStorageProvider(widget.courseId));
        return;
      }
      final confirmed = await confirmDialog(
        context,
        title: l10n.courseDownloadTitle(formatBytes(plan.missingBytes, l10n.localeName)),
        text: onMobileData ? l10n.courseDownloadMobileData : l10n.courseDownloadKeepOpen,
        action: l10n.courseDownload,
      );
      if (confirmed && mounted) ref.read(courseDownloadsProvider.notifier).start(plan);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.courseDownloadError)));
      }
    } finally {
      if (mounted) setState(() => _preparing = false);
    }
  }

  Future<void> _delete() async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await confirmDialog(
      context,
      title: l10n.courseDownloadDelete,
      text: l10n.courseDownloadDeleteText,
      action: l10n.commonDelete,
    );
    if (!confirmed || !mounted) return;
    ref.read(courseDownloadsProvider.notifier).cancel(widget.unit.id);
    await ref.read(courseDownloaderProvider).remove(widget.unit);
    if (mounted) ref.invalidate(courseStorageProvider(widget.courseId));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    String size(int bytes) => formatBytes(bytes, l10n.localeName);

    final download = ref.watch(courseDownloadsProvider.select((s) => s[widget.unit.id]));
    if (download != null && !download.failed) {
      return ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 4),
        title: LinearProgressIndicator(
          value: download.waiting || download.total == 0 ? null : download.received / download.total,
          minHeight: 5,
          borderRadius: BorderRadius.circular(3),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Text(
            download.waiting
                ? l10n.courseDownloadWaiting
                : l10n.courseDownloadProgress(size(download.received), size(download.total)),
          ),
        ),
        trailing: IconButton(
          tooltip: l10n.courseDownloadStop,
          icon: const Icon(Icons.close),
          onPressed: () => ref.read(courseDownloadsProvider.notifier).cancel(widget.unit.id),
        ),
      );
    }

    final storage = ref.watch(courseStorageProvider(widget.courseId)).valueOrNull?[widget.unit.id];
    if (storage == null) return const SizedBox(height: 64); // a ler: guardar o lugar

    if (storage.isComplete) {
      return ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 4),
        leading: const Icon(Icons.download_done, color: Colors.green),
        title: Text(l10n.courseDownloaded),
        subtitle: Text(size(storage.bytes)),
        trailing: IconButton(
          tooltip: l10n.courseDownloadDelete,
          icon: const Icon(Icons.delete_outline),
          onPressed: _delete,
        ),
      );
    }

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 4),
      leading: _preparing
          ? const SizedBox.square(dimension: 24, child: CircularProgressIndicator(strokeWidth: 2))
          : const Icon(Icons.download_outlined, color: AppTheme.primary),
      title: Text(storage.isEmpty ? l10n.courseDownloadUnit : l10n.courseDownloadContinue),
      subtitle: Text(
        download != null
            ? l10n.courseDownloadError
            : storage.isEmpty
            ? l10n.courseDownloadHint
            : l10n.courseDownloadPartial(size(storage.bytes)),
      ),
      trailing: storage.isEmpty
          ? null
          : IconButton(
              tooltip: l10n.courseDownloadDelete,
              icon: const Icon(Icons.delete_outline),
              onPressed: _preparing ? null : _delete,
            ),
      onTap: _preparing ? null : _start,
    );
  }
}
