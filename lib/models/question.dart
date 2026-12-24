/// A single multiple-choice question, already resolved for the current UI
/// language. Questions are generated per round by the `QuestionBank`.
class Question {
  const Question({
    required this.prompt,
    required this.options,
    required this.correctIndex,
    this.visual,
    this.optionsAreVisual = false,
    this.explanation,
    this.speakText,
    this.speakLanguage,
    this.visualSyllables,
    this.optionSyllables,
  }) : assert(correctIndex >= 0);

  /// Instruction shown above the question, e.g. "What is the answer?".
  final String prompt;

  /// Large content shown in the centre: an emoji, a sum like "3 + 4 = ?",
  /// a word, or a short story for values questions.
  final String? visual;

  /// Answer options. When [optionsAreVisual] is true they are emoji and are
  /// rendered large in a grid.
  final List<String> options;
  final bool optionsAreVisual;
  final int correctIndex;

  /// Optional text shown after answering (translation or moral lesson).
  final String? explanation;

  /// Text read aloud by text-to-speech after answering, e.g. the German word.
  final String? speakText;

  /// BCP-47 language for [speakText], e.g. "de-DE".
  final String? speakLanguage;

  /// [visual] with syllable marks ("die Ba-na-ne"), shown in syllable colours.
  final String? visualSyllables;

  /// [options] with syllable marks, shown in syllable colours.
  final List<String>? optionSyllables;

  /// A vocabulary question: the word(s) can be tapped and listened to.
  bool get isWordQuestion => speakText != null && speakLanguage != null;

  String get correctAnswer => options[correctIndex];

  bool isCorrect(int index) => index == correctIndex;
}
