import 'localized_text.dart';

/// What a badge counts.
enum BadgeRule {
  /// Stories listened to the end.
  storiesCompleted,

  /// Memory games finished (each pack × board size counts once).
  memoryGames,

  /// Memory games finished with three stars.
  memoryThreeStars,

  /// Different word packs finished at least once.
  packsCompleted,

  /// Quiz levels (math, vocabulary, values) with at least one star.
  quizLevels,

  /// All stars together.
  totalStars,
}

/// A badge the child can earn. Definitions ship with the app.
class BadgeDefinition {
  const BadgeDefinition({
    required this.id,
    required this.emoji,
    required this.title,
    required this.description,
    required this.rule,
    required this.threshold,
  });

  final String id;
  final String emoji;
  final LocalizedText title;
  final LocalizedText description;
  final BadgeRule rule;
  final int threshold;
}

/// All badges, in display order.
const badgeDefinitions = <BadgeDefinition>[
  BadgeDefinition(
    id: 'first-story',
    emoji: '📖',
    rule: BadgeRule.storiesCompleted,
    threshold: 1,
    title: LocalizedText(tr: 'İlk hikâye', de: 'Erste Geschichte', en: 'First story'),
    description: LocalizedText(
      tr: 'Bir hikâyeyi sonuna kadar dinle.',
      de: 'Hör eine Geschichte bis zum Ende.',
      en: 'Listen to a story until the end.',
    ),
  ),
  BadgeDefinition(
    id: 'story-fan',
    emoji: '🎧',
    rule: BadgeRule.storiesCompleted,
    threshold: 5,
    title: LocalizedText(tr: 'Hikâye sever', de: 'Geschichtenfan', en: 'Story fan'),
    description: LocalizedText(
      tr: '5 hikâye dinle.',
      de: 'Hör 5 Geschichten.',
      en: 'Listen to 5 stories.',
    ),
  ),
  BadgeDefinition(
    id: 'bookworm',
    emoji: '🐛',
    rule: BadgeRule.storiesCompleted,
    threshold: 10,
    title: LocalizedText(tr: 'Kitap kurdu', de: 'Bücherwurm', en: 'Bookworm'),
    description: LocalizedText(
      tr: '10 hikâye dinle.',
      de: 'Hör 10 Geschichten.',
      en: 'Listen to 10 stories.',
    ),
  ),
  BadgeDefinition(
    id: 'first-memory',
    emoji: '🧠',
    rule: BadgeRule.memoryGames,
    threshold: 1,
    title: LocalizedText(tr: 'İlk eşleştirme', de: 'Erstes Memory', en: 'First match'),
    description: LocalizedText(
      tr: 'Bir hafıza oyununu bitir.',
      de: 'Spiel ein Memory bis zum Ende.',
      en: 'Finish a memory game.',
    ),
  ),
  BadgeDefinition(
    id: 'memory-star',
    emoji: '🃏',
    rule: BadgeRule.memoryThreeStars,
    threshold: 3,
    title: LocalizedText(tr: 'Hafıza yıldızı', de: 'Memory-Star', en: 'Memory star'),
    description: LocalizedText(
      tr: '3 hafıza oyununu 3 yıldızla bitir.',
      de: 'Schaff 3 Memory-Spiele mit 3 Sternen.',
      en: 'Finish 3 memory games with 3 stars.',
    ),
  ),
  BadgeDefinition(
    id: 'word-explorer',
    emoji: '🌍',
    rule: BadgeRule.packsCompleted,
    threshold: 4,
    title: LocalizedText(tr: 'Kelime kâşifi', de: 'Wortentdecker', en: 'Word explorer'),
    description: LocalizedText(
      tr: '4 farklı kelime paketini bitir.',
      de: 'Spiel 4 verschiedene Wortpakete.',
      en: 'Finish 4 different word packs.',
    ),
  ),
  BadgeDefinition(
    id: 'quiz-champion',
    emoji: '🏅',
    rule: BadgeRule.quizLevels,
    threshold: 5,
    title: LocalizedText(tr: 'Bilgi şampiyonu', de: 'Quiz-Champion', en: 'Quiz champion'),
    description: LocalizedText(
      tr: '5 seviyede yıldız kazan.',
      de: 'Hol Sterne in 5 Stufen.',
      en: 'Earn stars in 5 levels.',
    ),
  ),
  BadgeDefinition(
    id: 'stars-25',
    emoji: '⭐',
    rule: BadgeRule.totalStars,
    threshold: 25,
    title: LocalizedText(tr: 'Yıldız toplayıcı', de: 'Sternensammler', en: 'Star collector'),
    description: LocalizedText(
      tr: 'Toplam 25 yıldız topla.',
      de: 'Sammle insgesamt 25 Sterne.',
      en: 'Collect 25 stars in total.',
    ),
  ),
  BadgeDefinition(
    id: 'stars-60',
    emoji: '🌟',
    rule: BadgeRule.totalStars,
    threshold: 60,
    title: LocalizedText(tr: 'Süper yıldız', de: 'Superstar', en: 'Superstar'),
    description: LocalizedText(
      tr: 'Toplam 60 yıldız topla.',
      de: 'Sammle insgesamt 60 Sterne.',
      en: 'Collect 60 stars in total.',
    ),
  ),
];
