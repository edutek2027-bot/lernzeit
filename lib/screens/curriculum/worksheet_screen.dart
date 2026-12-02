import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/app_scope.dart';
import '../../l10n/app_localizations.dart';
import '../../models/curriculum.dart';

/// Opens a research link after asking (children leave the app). Shows a
/// hint when the link cannot be opened. Returns whether it was opened.
Future<bool> openResearchLink(BuildContext context, String url) async {
  final l = AppLocalizations.of(context);
  final uri = Uri.tryParse(url);
  if (uri == null || uri.scheme != 'https') return false;
  final sharing = AppScope.servicesOf(context).sharing;
  final messenger = ScaffoldMessenger.of(context);
  final ok = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(l.openLinkTitle),
      content: Text(l.openLinkBody(uri.host)),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l.cancel)),
        FilledButton(
          key: const Key('openLinkOk'),
          onPressed: () => Navigator.pop(context, true),
          child: Text(l.openLinkOk),
        ),
      ],
    ),
  );
  if (ok != true) return false;
  final opened = await sharing.openLink(uri);
  if (!opened) messenger.showSnackBar(SnackBar(content: Text(l.linkFailed)));
  return opened;
}

/// Shares [text]; where no share sheet is available it is copied instead.
Future<void> shareOrCopy(BuildContext context, String text, {String? subject}) async {
  final l = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  final box = context.findRenderObject() as RenderBox?;
  final origin = box == null || !box.hasSize ? null : box.localToGlobal(Offset.zero) & box.size;
  final shared = await AppScope.servicesOf(context).sharing
      .shareText(text, subject: subject, origin: origin);
  if (!shared) {
    await Clipboard.setData(ClipboardData(text: text));
    messenger.showSnackBar(SnackBar(content: Text(l.shareCopied)));
  }
}

/// An Arbeitsblatt: numbered tasks, each with a field to write the answer.
/// Pops `true` when the child taps "Fertig".
class WorksheetScreen extends StatefulWidget {
  const WorksheetScreen({super.key, required this.week, required this.worksheet});

  final WeekTopic week;
  final Worksheet worksheet;

  @override
  State<WorksheetScreen> createState() => _WorksheetScreenState();
}

class _WorksheetScreenState extends State<WorksheetScreen> {
  late final List<TextEditingController> _answers = [
    for (final _ in widget.worksheet.tasks) TextEditingController(),
  ];

  @override
  void dispose() {
    for (final c in _answers) {
      c.dispose();
    }
    super.dispose();
  }

  String _text(String lang) {
    final w = widget.worksheet;
    final b = StringBuffer('${widget.week.emoji} ${w.title.resolve(lang)}\n');
    if (w.intro != null) b.writeln(w.intro!.resolve(lang));
    for (var i = 0; i < w.tasks.length; i++) {
      b
        ..writeln()
        ..writeln('${i + 1}. ${w.tasks[i].resolve(lang)}');
      final a = _answers[i].text.trim();
      if (a.isNotEmpty) b.writeln('→ $a');
    }
    return b.toString().trimRight();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final lang = AppScope.of(context).curriculumLanguage;
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final w = widget.worksheet;
    return Scaffold(
      appBar: AppBar(
        title: Text(l.kindWorksheet),
        actions: [
          Builder(
            builder: (context) => IconButton(
              key: const Key('worksheetShare'),
              tooltip: l.worksheetShare,
              icon: const Icon(Icons.share_rounded),
              onPressed: () => shareOrCopy(context, _text(lang), subject: w.title.resolve(lang)),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
              children: [
                Text(
                  w.title.resolve(lang),
                  key: const Key('worksheetTitle'),
                  style: text.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
                ),
                if (w.intro != null) ...[
                  const SizedBox(height: 8),
                  Text(w.intro!.resolve(lang), style: text.bodyLarge),
                ],
                if (w.pdfUrl != null) ...[
                  const SizedBox(height: 12),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: OutlinedButton.icon(
                      key: const Key('worksheetPdf'),
                      icon: const Icon(Icons.picture_as_pdf_rounded),
                      label: Text(l.worksheetPdf),
                      onPressed: () => openResearchLink(context, w.pdfUrl!),
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                for (var i = 0; i < w.tasks.length; i++)
                  Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              CircleAvatar(
                                radius: 14,
                                backgroundColor: scheme.primary,
                                child: Text(
                                  '${i + 1}',
                                  style: TextStyle(
                                    color: scheme.onPrimary,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  w.tasks[i].resolve(lang),
                                  key: Key('worksheetTask_$i'),
                                  style: text.bodyLarge?.copyWith(fontWeight: FontWeight.w600),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          TextField(
                            key: Key('worksheetAnswer_$i'),
                            controller: _answers[i],
                            minLines: 2,
                            maxLines: 6,
                            maxLength: 1000,
                            decoration: InputDecoration(
                              hintText: l.worksheetAnswer,
                              counterText: '',
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                const SizedBox(height: 8),
                FilledButton.icon(
                  key: const Key('worksheetDone'),
                  icon: const Icon(Icons.check_rounded),
                  label: Text(l.done),
                  onPressed: () => Navigator.pop(context, true),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
