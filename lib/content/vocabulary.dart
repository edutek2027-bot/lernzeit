/// One vocabulary entry with an emoji picture and the word in every language.
/// German nouns include their article (der / die / das) on purpose.
class VocabItem {
  const VocabItem(this.emoji, {required this.de, required this.en, required this.tr});

  final String emoji;
  final String de;
  final String en;
  final String tr;

  String inLanguage(String code) => switch (code) {
    'de' => de,
    'tr' => tr,
    _ => en,
  };
}

/// Vocabulary categories, index 0 = level 1.
const vocabularyLevels = <List<VocabItem>>[
  // 1 – Animals
  [
    VocabItem('🐶', de: 'der Hund', en: 'dog', tr: 'köpek'),
    VocabItem('🐱', de: 'die Katze', en: 'cat', tr: 'kedi'),
    VocabItem('🐦', de: 'der Vogel', en: 'bird', tr: 'kuş'),
    VocabItem('🐟', de: 'der Fisch', en: 'fish', tr: 'balık'),
    VocabItem('🐴', de: 'das Pferd', en: 'horse', tr: 'at'),
    VocabItem('🐮', de: 'die Kuh', en: 'cow', tr: 'inek'),
    VocabItem('🐭', de: 'die Maus', en: 'mouse', tr: 'fare'),
    VocabItem('🐻', de: 'der Bär', en: 'bear', tr: 'ayı'),
  ],
  // 2 – Fruit & food
  [
    VocabItem('🍎', de: 'der Apfel', en: 'apple', tr: 'elma'),
    VocabItem('🍌', de: 'die Banane', en: 'banana', tr: 'muz'),
    VocabItem('🍓', de: 'die Erdbeere', en: 'strawberry', tr: 'çilek'),
    VocabItem('🍇', de: 'die Traube', en: 'grapes', tr: 'üzüm'),
    VocabItem('🍞', de: 'das Brot', en: 'bread', tr: 'ekmek'),
    VocabItem('🥛', de: 'die Milch', en: 'milk', tr: 'süt'),
    VocabItem('🧀', de: 'der Käse', en: 'cheese', tr: 'peynir'),
    VocabItem('🥕', de: 'die Karotte', en: 'carrot', tr: 'havuç'),
  ],
  // 3 – Colours
  [
    VocabItem('🔴', de: 'rot', en: 'red', tr: 'kırmızı'),
    VocabItem('🔵', de: 'blau', en: 'blue', tr: 'mavi'),
    VocabItem('🟢', de: 'grün', en: 'green', tr: 'yeşil'),
    VocabItem('🟡', de: 'gelb', en: 'yellow', tr: 'sarı'),
    VocabItem('🟠', de: 'orange', en: 'orange', tr: 'turuncu'),
    VocabItem('🟣', de: 'lila', en: 'purple', tr: 'mor'),
    VocabItem('⚫', de: 'schwarz', en: 'black', tr: 'siyah'),
    VocabItem('⚪', de: 'weiß', en: 'white', tr: 'beyaz'),
  ],
  // 4 – Numbers
  [
    VocabItem('1', de: 'eins', en: 'one', tr: 'bir'),
    VocabItem('2', de: 'zwei', en: 'two', tr: 'iki'),
    VocabItem('3', de: 'drei', en: 'three', tr: 'üç'),
    VocabItem('4', de: 'vier', en: 'four', tr: 'dört'),
    VocabItem('5', de: 'fünf', en: 'five', tr: 'beş'),
    VocabItem('6', de: 'sechs', en: 'six', tr: 'altı'),
    VocabItem('7', de: 'sieben', en: 'seven', tr: 'yedi'),
    VocabItem('8', de: 'acht', en: 'eight', tr: 'sekiz'),
    VocabItem('9', de: 'neun', en: 'nine', tr: 'dokuz'),
    VocabItem('10', de: 'zehn', en: 'ten', tr: 'on'),
  ],
  // 5 – School & family
  [
    VocabItem('🏫', de: 'die Schule', en: 'school', tr: 'okul'),
    VocabItem('📚', de: 'das Buch', en: 'book', tr: 'kitap'),
    VocabItem('✏️', de: 'der Bleistift', en: 'pencil', tr: 'kurşun kalem'),
    VocabItem('🎒', de: 'der Schulranzen', en: 'school bag', tr: 'okul çantası'),
    VocabItem('🧑‍🏫', de: 'die Lehrerin', en: 'teacher', tr: 'öğretmen'),
    VocabItem('👩', de: 'die Mutter', en: 'mother', tr: 'anne'),
    VocabItem('👨', de: 'der Vater', en: 'father', tr: 'baba'),
    VocabItem('👶', de: 'das Baby', en: 'baby', tr: 'bebek'),
  ],
];
