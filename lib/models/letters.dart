import 'dart:math';

import 'story.dart' show ContentFormatException;
import 'strokes.dart';

/// A word on a letter island. Syllables are separated by "-" ("U-li"),
/// shown in alternating colours (Silbenmethode).
class LetterWord {
  const LetterWord(this.syllableText, {this.emoji});

  factory LetterWord.fromJson(Object? json) {
    if (json is! Map || json['word'] is! String) {
      throw ContentFormatException('letter words need a "word"');
    }
    final word = (json['word'] as String).trim();
    if (word.isEmpty || word.length > 30) {
      throw ContentFormatException('letter word "$word" is empty or too long');
    }
    return LetterWord(word, emoji: json['emoji'] is String ? json['emoji'] as String : null);
  }

  /// The word with "-" between syllables.
  final String syllableText;
  final String? emoji;

  String get text => syllableText.replaceAll('-', '');
  List<String> get syllables => syllableText.split('-');

  Map<String, Object?> toJson() => {'word': syllableText, if (emoji != null) 'emoji': emoji};
}

/// Where a sound is heard in a word (Hör-Detektiv).
enum SoundPosition { start, middle, end }

class DetectiveWord {
  const DetectiveWord(this.word, this.emoji, this.position);

  factory DetectiveWord.fromJson(Object? json) {
    if (json is! Map || json['word'] is! String || json['emoji'] is! String) {
      throw ContentFormatException('detective words need "word" and "emoji"');
    }
    final pos = SoundPosition.values.where((p) => p.name == json['pos']).firstOrNull;
    if (pos == null) throw ContentFormatException('"pos" must be start, middle or end');
    return DetectiveWord(json['word'] as String, json['emoji'] as String, pos);
  }

  final String word;
  final String emoji;
  final SoundPosition position;
}

/// The steps of a letter island.
enum LetterStation {
  meet('👋'),
  listen('👂'),
  find('🫧'),
  trace('✍️'),
  syllables('🎠'),
  read('📖'),
  practice('📚');

  const LetterStation(this.emoji);
  final String emoji;

  String progressId(LetterUnit unit) => '${unit.id}:$name';
}

/// One letter (or sound like "Ei", "Sch") with its anchor picture
/// (Anlautbild), a few facts to get to know it, and practice words.
class LetterUnit {
  const LetterUnit({
    required this.id,
    required this.upper,
    required this.lower,
    required this.anchor,
    required this.facts,
    required this.moreWords,
    required this.detective,
    required this.syllables,
    required this.words,
    this.say,
  });

  factory LetterUnit.fromJson(Map<String, Object?> json) {
    final id = json['id'];
    if (id is! String || !RegExp(r'^[a-z0-9-]{1,20}$').hasMatch(id)) {
      throw ContentFormatException('letter id "$id" may only use a-z, 0-9 and -');
    }
    List<T> list<T>(String field, T Function(Object?) parse) {
      final v = json[field];
      if (v == null) return const [];
      if (v is! List || v.length > 20) {
        throw ContentFormatException('"$field" of $id must be a list (max. 20)');
      }
      return [for (final e in v) parse(e)];
    }

    String str(Object? v) {
      if (v is! String || v.trim().isEmpty || v.length > 300) {
        throw ContentFormatException('letter $id: texts must be short strings');
      }
      return v.trim();
    }

    final unit = LetterUnit(
      id: id,
      upper: str(json['upper']),
      lower: str(json['lower']),
      anchor: LetterWord.fromJson(json['anchor']),
      facts: list('facts', str),
      moreWords: list('moreWords', LetterWord.fromJson),
      detective: list('detective', DetectiveWord.fromJson),
      syllables: list('syllables', str),
      words: list('words', LetterWord.fromJson),
      say: json['say'] is String ? json['say'] as String : null,
    );
    if (unit.anchor.emoji == null) {
      throw ContentFormatException('letter $id: the anchor word needs an emoji (picture)');
    }
    return unit;
  }

  final String id;
  final String upper;
  final String lower;

  /// The Anlautbild, e.g. "Uhu" 🦉 for U.
  final LetterWord anchor;

  /// Short sentences to get to know the anchor (the animal or thing).
  final List<String> facts;
  final List<LetterWord> moreWords;
  final List<DetectiveWord> detective;
  final List<String> syllables;

  /// Words to read – only with letters learned up to here.
  final List<LetterWord> words;

  /// How the speech output should say the sound, where the letters alone
  /// would be spelled out (e.g. "langes I" for ie). Defaults to [upper].
  final String? say;

  String get spoken => say ?? upper;

  /// "M m" on cards and titles; "ß" only once (it has no capital form here).
  String get label => upper == lower ? upper : '$upper $lower';

  /// Stations that have content (the first letters have no words yet).
  /// Stations from this island's own content; [LetterCourse.stationsOf]
  /// adds the practice list from the word bank.
  List<LetterStation> get stations => [
    LetterStation.meet,
    if (detective.length >= 3) LetterStation.listen,
    LetterStation.find,
    if (TraceLayout.supports(upper) && TraceLayout.supports(lower)) LetterStation.trace,
    if (syllables.isNotEmpty) LetterStation.syllables,
    if (words.isNotEmpty) LetterStation.read,
  ];
}

/// The letters of a school year in the order they are introduced.
class LetterCourse {
  const LetterCourse({
    required this.id,
    required this.title,
    required this.letters,
    this.wordBank = const [],
  });

  factory LetterCourse.fromJson(Map<String, Object?> json) {
    final letters = json['letters'];
    if (letters is! List || letters.isEmpty) {
      throw ContentFormatException('"letters" must be a non-empty list');
    }
    final units = [for (final l in letters) LetterUnit.fromJson((l as Map).cast())];
    final ids = <String>{};
    for (final u in units) {
      if (!ids.add(u.id)) throw ContentFormatException('duplicate letter id "${u.id}"');
    }
    final bank = json['wordBank'];
    if (bank != null && (bank is! List || bank.length > 2000)) {
      throw ContentFormatException('"wordBank" must be a list (max. 2000)');
    }
    return LetterCourse(
      id: json['id'] as String? ?? 'letters',
      title: json['title'] as String? ?? 'Buchstabenreise',
      letters: units,
      wordBank: [for (final w in (bank as List?) ?? const []) LetterWord.fromJson(w)],
    );
  }

  final String id;
  final String title;
  final List<LetterUnit> letters;

  /// Many words for reading practice (also at home). Each island shows the
  /// ones that can be read with the letters learned so far.
  final List<LetterWord> wordBank;

  static const vowels = ['a', 'e', 'i', 'o', 'u', 'ei', 'au', 'eu', 'ie', 'ä', 'ö', 'ü', 'äu'];

  /// Whether [w] contains the sound of [unit] – not as part of a longer
  /// group ("ch" in "Schule" is "sch", "e" in "Eis" is "ei").
  bool _has(LetterWord w, LetterUnit unit) {
    // St and Sp sound "scht", "schp" only at the start of a syllable
    // (Stern, ge-stern) – not in "Nest" or "Wespe".
    if (syllableStarts.contains(unit.lower)) {
      return w.syllableText
          .toLowerCase()
          .split(RegExp(r'[-\s]+'))
          .any((s) => s.replaceAll(RegExp(r'[^a-zäöüß]'), '').startsWith(unit.lower));
    }
    var t = w.text.toLowerCase();
    for (final g in groups) {
      if (g != unit.lower && g.contains(unit.lower)) t = t.replaceAll(g, '#');
    }
    return t.contains(unit.lower);
  }

  /// Reading practice: words with the new letter first, then all other
  /// readable words to repeat. Duplicates are removed.
  ({List<LetterWord> fresh, List<LetterWord> repeat}) practiceWords(LetterUnit unit) {
    final seen = <String>{};
    final all = [
      for (final w in [...unit.words, ...wordBank])
        if (readable(w.syllableText, unit) && seen.add(w.text)) w,
    ];
    return (
      fresh: [
        for (final w in all)
          if (_has(w, unit)) w,
      ],
      repeat: [
        for (final w in all)
          if (!_has(w, unit)) w,
      ],
    );
  }

  /// The Silbenteppich: the new letter with every known vowel (Ma, Me, Mi,
  /// Mo, Mu, am, em, …), or a new vowel with every known consonant.
  List<String> syllableCarpet(LetterUnit unit) {
    final known = knownUpTo(unit);
    String cap(String s) => s[0].toUpperCase() + s.substring(1);
    final g = unit.lower;
    if (vowels.contains(g)) {
      return [
        for (final c in known)
          if (!vowels.contains(c)) cap(c + g),
      ];
    }
    final basic = [
      for (final v in known)
        if (vowels.contains(v)) v,
    ];
    // Sounds that never start a German syllable (ach, ich – not "Cha").
    const noOnset = {'ch', 'ck', 'ng', 'ß', 'x', 'y'};
    const noCoda = {'h', 'st', 'sp', 'qu', 'j', 'v', 'y', 'c'};
    return [
      if (!noOnset.contains(g))
        for (final v in basic) cap(g + v),
      // "ah" would be a silent h, "ast" is no "scht": no closed syllables.
      if (!noCoda.contains(g))
        for (final v in basic)
          if (v.length == 1) v + g,
    ];
  }

  /// Words for the "Lesen & Hören" station: the island's own words, then
  /// picture words with the new letter from the word bank (max. 10).
  List<LetterWord> readWords(LetterUnit unit) {
    final seen = <String>{};
    return [
      for (final w in [
        ...unit.words,
        for (final w in wordBank)
          if (w.emoji != null && _has(w, unit)) w,
      ])
        if (readable(w.syllableText, unit) && seen.add(w.text)) w,
    ].take(10).toList();
  }

  List<LetterStation> stationsOf(LetterUnit unit) => [
    for (final s in unit.stations)
      if (s != LetterStation.read || readWords(unit).isNotEmpty) s,
    if (!unit.stations.contains(LetterStation.read) && readWords(unit).isNotEmpty)
      LetterStation.read,
    if (syllableCarpet(unit).isNotEmpty || practiceWords(unit).fresh.isNotEmpty)
      LetterStation.practice,
  ];

  /// Lower-case graphemes known after [unit] (including it).
  Set<String> knownUpTo(LetterUnit unit) {
    final i = letters.indexOf(unit);
    return {for (final u in letters.take(i + 1)) u.lower.toLowerCase()};
  }

  /// Letter groups read as one sound. Before their island they make a
  /// word unreadable, even if the single letters are known ("Eis" needs
  /// "ei", not "e" + "i").
  static const groups = ['sch', 'ch', 'ei', 'au', 'eu', 'äu', 'ie', 'pf', 'qu'];

  /// "St" and "Sp" at the start of a syllable sound like "scht", "schp".
  static const syllableStarts = ['st', 'sp'];

  /// Whether [word] can be read with the letters known after [unit].
  /// Syllables are separated by "-" ("Mu-se-um": e and u are not "eu").
  bool readable(String word, LetterUnit unit) {
    final known = knownUpTo(unit).toList()..sort((a, b) => b.length.compareTo(a.length));
    for (final syllable in word.toLowerCase().split(RegExp(r'[-\s]+'))) {
      var rest = syllable.replaceAll(RegExp(r'[^a-zäöüß]'), '');
      for (final s in syllableStarts) {
        if (rest.startsWith(s) && !known.contains(s)) return false;
      }
      while (rest.isNotEmpty) {
        final group = groups.where(rest.startsWith).firstOrNull;
        if (group != null && !known.contains(group)) return false;
        final g = known.where(rest.startsWith).firstOrNull;
        if (g == null) return false;
        rest = rest.substring(g.length);
      }
    }
    return true;
  }
}

/// Builds the "catch the letter" board: targets (upper and lower case)
/// among distractors that do not look like the target.
class LetterBoard {
  LetterBoard._();

  static const size = 12;
  static const targets = 5;
  static const _pool = ['M', 'A', 'I', 'O', 'L', 'U', 'S', 'E', 'N', 'R', 'T', 'F', 'H', 'K'];

  /// Capital I and small l look the same in a plain font: never use them
  /// as wrong answers. Other case forms of the target are not wrong either.
  static bool _alike(String a, String b) =>
      a == 'I' || a == 'l' || a.toLowerCase() == b.toLowerCase();

  static List<String> build(LetterUnit unit, Random random) {
    final up = unit.upper;
    final low = unit.lower;
    final hits = [for (var i = 0; i < targets; i++) i.isEven ? up : low];
    final others = <String>[
      for (final p in _pool)
        for (final s in [p, p.toLowerCase()])
          if (!_alike(s, up) && !_alike(s, low)) s,
    ]..shuffle(random);
    // The classic mix-ups come first: ei/ie, b/d/p, sch/ch, m/n …
    final mixups = ([...?_mixups[low]]..shuffle(random)).take(4).toList();
    final rest = others.where((s) => !mixups.contains(s)).take(size - targets - mixups.length);
    return [...hits, ...mixups, ...rest]..shuffle(random);
  }

  static const _mixups = {
    'ei': ['ie', 'Ie', 'eu', 'Eu', 'au', 'Au'],
    'ie': ['ei', 'Ei', 'eu', 'Eu'],
    'au': ['eu', 'Eu', 'ei', 'Ei', 'ie', 'Ie'],
    'b': ['d', 'p', 'q', 'D', 'P'],
    'd': ['b', 'p', 'q'],
    'p': ['q', 'b', 'd'],
    'm': ['n', 'w'],
    'n': ['m', 'u'],
    'u': ['n', 'v'],
    'sch': ['ch', 'Ch', 's', 'S'],
    'ch': ['sch', 'Sch', 'ck', 'c'],
    'g': ['q', 'p', 'j'],
    'q': ['p', 'g', 'd'],
    'qu': ['g', 'q', 'p', 'P'],
    'eu': ['au', 'Au', 'ei', 'Ei', 'ie'],
    'j': ['i', 'g', 'y'],
    'ä': ['a', 'ö', 'ü', 'A'],
    'ö': ['o', 'ä', 'ü', 'O'],
    'ü': ['u', 'ö', 'ä', 'U'],
    'st': ['sp', 'Sp', 's', 't'],
    'sp': ['st', 'St', 's', 'p'],
    'pf': ['p', 'f', 'P', 'F'],
    'v': ['w', 'u', 'y', 'W'],
    'ß': ['B', 'b', 's'],
    'x': ['k', 'y', 'z', 'K'],
    'y': ['v', 'j', 'x', 'V'],
    'c': ['e', 'o', 'G'],
  };

  static bool isTarget(LetterUnit unit, String s) => s == unit.upper || s == unit.lower;
}
