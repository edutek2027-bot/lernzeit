import 'package:material_ui/material_ui.dart';

import '../../core/app_scope.dart';
import '../../data/progress_repository.dart';
import '../../l10n/app_localizations.dart';
import '../../models/letters.dart';
import '../../models/lernstand.dart';
import '../../widgets/mascot.dart';
import '../../widgets/playful.dart';
import '../curriculum/worksheet_screen.dart' show shareOrCopy;

Future<Lernstand> _load(BuildContext context, LetterCourse course) async {
  final progress = AppScope.servicesOf(context).progress;
  final results = await progress.all(ProgressType.letterStation);
  final ratings = await progress.all(ProgressType.letterSelfCheck);
  return Lernstand(course, results, ratings);
}

/// "Ich kann …" sentence for a station of [letter].
String competenceText(AppLocalizations l, LetterStation s, String letter) => switch (s) {
  LetterStation.meet => l.canMeet(letter),
  LetterStation.listen => l.canListen(letter),
  LetterStation.find => l.canFind(letter),
  LetterStation.trace => l.canTrace(letter),
  LetterStation.syllables => l.canSyllables(letter),
  LetterStation.read => l.canRead(letter),
  LetterStation.practice => l.canPractice,
};

const _statusColors = {
  LetterStatus.notStarted: Color(0xFFE6E6EE),
  LetterStatus.practising: Color(0xFFFFE08A),
  LetterStatus.done: Color(0xFF8EE4AF),
};

// ===========================================================================
// Overview: all letters as tiles
// ===========================================================================

/// Lernstandsheft "Das kann ich schon": every letter as a coloured tile
/// (grey = not started, yellow = practising, green = done), with a summary
/// to share with parents and the teacher.
class LernstandScreen extends StatefulWidget {
  const LernstandScreen({super.key, required this.course});

  final LetterCourse course;

  @override
  State<LernstandScreen> createState() => _LernstandScreenState();
}

class _LernstandScreenState extends State<LernstandScreen> {
  Future<Lernstand>? _data;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _data ??= _load(context, widget.course);
  }

  Future<void> _open(LetterUnit unit) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => LernstandLetterScreen(course: widget.course, unit: unit),
      ),
    );
    if (!mounted) return;
    final next = _load(context, widget.course);
    setState(() {
      _data = next;
    });
  }

  void _share(Lernstand data) {
    final l = AppLocalizations.of(context);
    final name = AppScope.of(context).profile?.name ?? '';
    shareOrCopy(
      context,
      data.summary(
        title: '📒 ${l.lernstandTitle} – ${l.letterJourney}${name.isEmpty ? '' : ' ($name)'}',
        doneLabel: l.lernstandDone,
        practisingLabel: l.lernstandPractising,
        selfLabel: l.lernstandSelf,
      ),
      subject: l.lernstandTitle,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return FutureBuilder(
      future: _data,
      builder: (context, snapshot) {
        final data = snapshot.data;
        return Scaffold(
          appBar: AppBar(
            title: Text('📒  ${l.lernstandTitle}'),
            actions: [
              if (data != null)
                IconButton(
                  key: const Key('lernstandShare'),
                  tooltip: l.lernstandShare,
                  icon: const Icon(Icons.ios_share_rounded),
                  onPressed: () => _share(data),
                ),
            ],
          ),
          body: data == null
              ? const Center(child: CircularProgressIndicator())
              : SafeArea(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 640),
                      child: ListView(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                        children: [
                          Row(
                            children: [
                              Mascot(
                                size: 84,
                                mood: data.doneCount > 0 ? MascotMood.cheer : MascotMood.happy,
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: SpeechBubble(
                                  child: Text(
                                    l.lernstandCount(data.doneCount, widget.course.letters.length),
                                    key: const Key('lernstandCount'),
                                    style: text.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 14,
                            runSpacing: 4,
                            alignment: WrapAlignment.center,
                            children: [
                              for (final (s, label) in [
                                (LetterStatus.notStarted, l.lernstandNotStarted),
                                (LetterStatus.practising, l.lernstandPractising),
                                (LetterStatus.done, l.lernstandDone),
                              ])
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    CircleAvatar(radius: 7, backgroundColor: _statusColors[s]),
                                    const SizedBox(width: 4),
                                    Text(label, style: text.bodySmall),
                                  ],
                                ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          GridView.extent(
                            maxCrossAxisExtent: 92,
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            mainAxisSpacing: 10,
                            crossAxisSpacing: 10,
                            children: [for (final u in widget.course.letters) _tile(data, u)],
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

  Widget _tile(Lernstand data, LetterUnit u) {
    final status = data.status(u);
    final c = data.competences(u);
    final happy = c.isNotEmpty && c.every((x) => x.rating == SelfRating.canDo);
    return Squishy(
      key: Key('lernstand_${u.id}'),
      onTap: () => _open(u),
      child: Container(
        decoration: BoxDecoration(
          color: _statusColors[status],
          borderRadius: BorderRadius.circular(18),
        ),
        child: Stack(
          children: [
            Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Padding(
                  padding: const EdgeInsets.all(6),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(u.anchor.emoji ?? '', style: const TextStyle(fontSize: 22)),
                      Text(
                        u.label,
                        style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            if (status == LetterStatus.done) const Positioned(top: 4, right: 6, child: Text('✓')),
            if (happy) const Positioned(bottom: 2, right: 4, child: Text('😊')),
          ],
        ),
      ),
    );
  }
}

// ===========================================================================
// One letter: the "Ich kann …" sentences
// ===========================================================================

class LernstandLetterScreen extends StatefulWidget {
  const LernstandLetterScreen({super.key, required this.course, required this.unit});

  final LetterCourse course;
  final LetterUnit unit;

  @override
  State<LernstandLetterScreen> createState() => _LernstandLetterScreenState();
}

class _LernstandLetterScreenState extends State<LernstandLetterScreen> {
  Future<Lernstand>? _data;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _data ??= _load(context, widget.course);
  }

  Future<void> _rate(LetterStation s, SelfRating r) async {
    // First-graders cannot read: say what the smiley means.
    final l = AppLocalizations.of(context);
    _sayInUi(switch (r) {
      SelfRating.notYet => l.rateNotYet,
      SelfRating.almost => l.rateAlmost,
      SelfRating.canDo => l.rateCanDo,
    });
    final progress = AppScope.servicesOf(context).progress;
    await progress.recordRating(ProgressType.letterSelfCheck, s.progressId(widget.unit), r.value);
    if (!mounted) return;
    final next = _load(context, widget.course);
    setState(() {
      _data = next;
    });
  }

  void _sayInUi(String text) {
    const tts = {'de': 'de-DE', 'tr': 'tr-TR', 'en': 'en-US'};
    final lang = Localizations.localeOf(context).languageCode;
    AppScope.speechOf(context).speak(text, language: tts[lang] ?? 'de-DE');
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final u = widget.unit;
    return Scaffold(
      appBar: AppBar(title: Text('📒  ${u.label}')),
      body: FutureBuilder(
        future: _data,
        builder: (context, snapshot) {
          final data = snapshot.data;
          if (data == null) return const Center(child: CircularProgressIndicator());
          return SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 640),
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                  children: [
                    Row(
                      children: [
                        Text(u.anchor.emoji ?? '', style: const TextStyle(fontSize: 48)),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            l.lernstandHowWell,
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(fontWeight: FontWeight.w800),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    for (final c in data.competences(u)) _card(l, c),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _card(AppLocalizations l, Competence c) {
    final sentence = competenceText(l, c.station, widget.unit.upper);
    final scheme = Theme.of(context).colorScheme;
    return Card(
      key: Key('competence_${c.station.name}'),
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 10, 10, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // First-graders cannot read the sentences yet: tap to hear.
            InkWell(
              key: Key('competenceListen_${c.station.name}'),
              borderRadius: BorderRadius.circular(12),
              onTap: () => _sayInUi(sentence),
              child: Row(
                children: [
                  Text(c.station.emoji, style: const TextStyle(fontSize: 26)),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      sentence,
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                    ),
                  ),
                  Icon(Icons.volume_up_rounded, color: scheme.primary),
                ],
              ),
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                Expanded(
                  child: Text(
                    c.practised ? '${l.lernstandApp}: ${'⭐' * c.stars!}' : l.lernstandNotPractised,
                    style: TextStyle(color: scheme.onSurfaceVariant),
                  ),
                ),
                for (final r in SelfRating.values)
                  Padding(
                    padding: const EdgeInsets.only(left: 4),
                    child: Squishy(
                      key: Key('rate_${c.station.name}_${r.value}'),
                      onTap: () => _rate(c.station, r),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        width: 48,
                        height: 48,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: c.rating == r
                              ? scheme.primaryContainer
                              : scheme.surfaceContainerHighest.withValues(alpha: 0.5),
                          border: Border.all(
                            color: c.rating == r ? scheme.primary : Colors.transparent,
                            width: 3,
                          ),
                        ),
                        child: Opacity(
                          opacity: c.rating == null || c.rating == r ? 1 : 0.45,
                          child: Text(r.emoji, style: const TextStyle(fontSize: 26)),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
