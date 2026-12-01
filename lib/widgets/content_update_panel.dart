import 'package:material_ui/material_ui.dart';

import '../core/app_scope.dart';
import '../l10n/app_localizations.dart';
import '../services/content_sync.dart';

/// Parent dashboard panel: last check, result of the latest check and a
/// button to look for new stories and word packs right now.
class ContentUpdatePanel extends StatefulWidget {
  const ContentUpdatePanel({super.key});

  @override
  State<ContentUpdatePanel> createState() => _ContentUpdatePanelState();
}

class _ContentUpdatePanelState extends State<ContentUpdatePanel> {
  Future<DateTime?>? _lastSync;

  ContentSyncService get _sync => AppScope.servicesOf(context).contentSync;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _lastSync ??= _sync.lastSuccessfulSync();
  }

  Future<void> _check() async {
    await _sync.sync();
    if (mounted) {
      setState(() {
        _lastSync = _sync.lastSuccessfulSync();
      });
    }
  }

  String _message(AppLocalizations l, SyncResult result) => switch (result.outcome) {
    SyncOutcome.updated => l.contentUpdated(
      result.storiesAdded,
      result.packsAdded,
      result.weeksAdded,
    ),
    SyncOutcome.upToDate => l.contentUpToDate,
    SyncOutcome.offline => l.contentOffline,
    SyncOutcome.failed => l.contentFailed,
    SyncOutcome.needsAppUpdate => l.contentNeedsAppUpdate,
  };

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final material = MaterialLocalizations.of(context);
    return ListenableBuilder(
      listenable: _sync,
      builder: (context, _) {
        final result = _sync.lastResult;
        final ok =
            result != null &&
            (result.outcome == SyncOutcome.updated || result.outcome == SyncOutcome.upToDate);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FutureBuilder<DateTime?>(
              future: _lastSync,
              builder: (context, snapshot) {
                final at = snapshot.data;
                return Text(
                  at == null
                      ? l.contentNeverChecked
                      : l.contentLastChecked(
                          '${material.formatShortDate(at)} '
                          '${material.formatTimeOfDay(TimeOfDay.fromDateTime(at))}',
                        ),
                  style: text.bodyLarge,
                );
              },
            ),
            if (_sync.isRunning || result != null) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  if (_sync.isRunning)
                    const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 3),
                    )
                  else
                    Icon(
                      ok ? Icons.check_circle_rounded : Icons.info_rounded,
                      color: ok
                          ? Theme.of(context).colorScheme.primary
                          : Theme.of(context).colorScheme.error,
                    ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _sync.isRunning ? l.contentChecking : _message(l, result!),
                      key: const Key('contentSyncMessage'),
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 12),
            OutlinedButton.icon(
              key: const Key('contentUpdateButton'),
              icon: const Icon(Icons.cloud_download_rounded),
              label: Text(l.contentUpdateButton),
              onPressed: _sync.isRunning ? null : _check,
            ),
            const SizedBox(height: 8),
            Text(l.contentAutoNote, style: text.bodySmall),
          ],
        );
      },
    );
  }
}
