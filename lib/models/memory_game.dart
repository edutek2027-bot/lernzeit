import 'dart:math';

import 'word_pack.dart';

/// Board sizes: rows × columns in portrait orientation.
enum MemoryGrid {
  small(4, 2),
  medium(4, 3),
  large(4, 4);

  const MemoryGrid(this.rows, this.columns);

  final int rows;
  final int columns;

  int get cardCount => rows * columns;
  int get pairs => cardCount ~/ 2;

  /// Label as written in the spec, e.g. "4×3".
  String get label => '$rows×$columns';
}

/// The two halves of a pair: the picture and the written word.
enum MemoryFace { picture, word }

class MemoryCard {
  MemoryCard({required this.word, required this.face});

  final WordCard word;
  final MemoryFace face;
  bool faceUp = false;
  bool matched = false;

  String get pairId => word.id;
}

/// What happened after a flip.
enum FlipResult {
  /// The flip was not allowed (already open, matched, or two cards waiting).
  ignored,

  /// First card of a turn is open.
  first,

  /// Second card matched the first one.
  match,

  /// Second card did not match; call [MemoryGame.hideMismatch] after a pause.
  mismatch,
}

/// Rules of the memory game, independent of the UI so they can be tested.
///
/// A pair is a picture card and the word card of the same [WordCard]. One
/// move is one turn of two cards.
class MemoryGame {
  MemoryGame({required List<WordCard> words, required this.grid, Random? random})
    : assert(words.length >= grid.pairs) {
    final rng = random ?? Random();
    final chosen = ([...words]..shuffle(rng)).take(grid.pairs);
    cards = [
      for (final w in chosen) ...[
        MemoryCard(word: w, face: MemoryFace.picture),
        MemoryCard(word: w, face: MemoryFace.word),
      ],
    ]..shuffle(rng);
  }

  final MemoryGrid grid;
  late final List<MemoryCard> cards;

  int moves = 0;
  int? _firstIndex;
  int? _secondIndex;

  int get matchedPairs => cards.where((c) => c.matched).length ~/ 2;
  bool get isComplete => matchedPairs == grid.pairs;

  /// Two non-matching cards are open and waiting to be hidden.
  bool get waitingToHide => _secondIndex != null;

  FlipResult flip(int index) {
    if (index < 0 || index >= cards.length) return FlipResult.ignored;
    final card = cards[index];
    if (card.faceUp || card.matched || waitingToHide) return FlipResult.ignored;

    card.faceUp = true;
    final first = _firstIndex;
    if (first == null) {
      _firstIndex = index;
      return FlipResult.first;
    }

    moves++;
    final other = cards[first];
    if (other.pairId == card.pairId) {
      other.matched = true;
      card.matched = true;
      _firstIndex = null;
      return FlipResult.match;
    }
    _secondIndex = index;
    return FlipResult.mismatch;
  }

  /// Turns the two non-matching cards face down again.
  void hideMismatch() {
    final first = _firstIndex, second = _secondIndex;
    if (first == null || second == null) return;
    cards[first].faceUp = false;
    cards[second].faceUp = false;
    _firstIndex = null;
    _secondIndex = null;
  }

  /// 3 stars for a near-perfect memory, 2 for a good one, 1 for finishing.
  int get stars {
    if (!isComplete) return 0;
    final pairs = grid.pairs;
    if (moves <= (pairs * 1.5).ceil()) return 3;
    if (moves <= pairs * 2 + 2) return 2;
    return 1;
  }
}
