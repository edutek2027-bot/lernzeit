/// Text available in all supported UI languages.
class LocalizedText {
  const LocalizedText({required this.tr, required this.de, required this.en});

  final String tr;
  final String de;
  final String en;

  String resolve(String languageCode) => switch (languageCode) {
    'tr' => tr,
    'de' => de,
    _ => en,
  };

  Iterable<String> get all => [tr, de, en];
}

/// A short everyday scenario with one right answer and a gentle explanation.
/// The correct answer is always the first option; options are shuffled at
/// runtime.
class ValuesItem {
  const ValuesItem({
    required this.emoji,
    required this.situation,
    required this.options,
    required this.lesson,
  });

  final String emoji;
  final LocalizedText situation;
  final List<LocalizedText> options;
  final LocalizedText lesson;
}

/// Values & religious-culture content, index 0 = level 1.
///
/// The content teaches shared, universal values and respectful, factual
/// knowledge about different religions. It intentionally avoids favouring
/// one faith, so families of every background can use it.
const valuesLevels = <List<ValuesItem>>[
  // 1 – Honesty
  [
    ValuesItem(
      emoji: '✏️',
      situation: LocalizedText(
        tr: 'Yanlışlıkla arkadaşının kalemini kırdın. Ne yaparsın?',
        de: 'Du hast aus Versehen den Stift deiner Freundin kaputt gemacht. Was tust du?',
        en: 'You accidentally broke your friend’s pencil. What do you do?',
      ),
      options: [
        LocalizedText(
          tr: 'Doğruyu söyler ve özür dilerim.',
          de: 'Ich sage die Wahrheit und entschuldige mich.',
          en: 'I tell the truth and say sorry.',
        ),
        LocalizedText(
          tr: 'Hemen saklarım.',
          de: 'Ich verstecke ihn schnell.',
          en: 'I quickly hide it.',
        ),
        LocalizedText(
          tr: 'Başkası yaptı derim.',
          de: 'Ich sage, jemand anderes war es.',
          en: 'I say someone else did it.',
        ),
      ],
      lesson: LocalizedText(
        tr: 'Doğruyu söylemek cesaret ister ve güven oluşturur.',
        de: 'Die Wahrheit zu sagen braucht Mut – und schafft Vertrauen.',
        en: 'Telling the truth takes courage – and it builds trust.',
      ),
    ),
    ValuesItem(
      emoji: '👛',
      situation: LocalizedText(
        tr: 'Oyun alanında bir cüzdan buldun. Doğru olan nedir?',
        de: 'Du findest auf dem Spielplatz einen Geldbeutel. Was ist richtig?',
        en: 'You find a wallet on the playground. What is right?',
      ),
      options: [
        LocalizedText(
          tr: 'Bir öğretmene ya da büyüğe veririm.',
          de: 'Ich gebe ihn einer Lehrkraft oder einem Erwachsenen.',
          en: 'I give it to a teacher or another adult.',
        ),
        LocalizedText(
          tr: 'İçindeki parayı alırım.',
          de: 'Ich behalte das Geld.',
          en: 'I keep the money.',
        ),
        LocalizedText(
          tr: 'Orada bırakır, kimseye söylemem.',
          de: 'Ich lasse ihn liegen und sage nichts.',
          en: 'I leave it and tell no one.',
        ),
      ],
      lesson: LocalizedText(
        tr: 'Bulduğumuz eşyalar birine aittir. Onları geri vermek dürüstlüktür.',
        de: 'Gefundene Dinge gehören jemandem. Sie zurückzugeben ist ehrlich.',
        en: 'Things we find belong to someone. Giving them back is honest.',
      ),
    ),
    ValuesItem(
      emoji: '🪙',
      situation: LocalizedText(
        tr: 'Bakkal sana fazla para üstü verdi. Ne yaparsın?',
        de: 'Der Verkäufer gibt dir zu viel Wechselgeld. Was tust du?',
        en: 'The shopkeeper gives you too much change. What do you do?',
      ),
      options: [
        LocalizedText(
          tr: 'Fazla parayı geri veririm.',
          de: 'Ich gebe das zu viele Geld zurück.',
          en: 'I give the extra money back.',
        ),
        LocalizedText(
          tr: 'Sessizce cebime koyarım.',
          de: 'Ich stecke es leise ein.',
          en: 'I quietly keep it.',
        ),
        LocalizedText(
          tr: 'Onunla şeker alırım.',
          de: 'Ich kaufe mir davon Süßigkeiten.',
          en: 'I buy sweets with it.',
        ),
      ],
      lesson: LocalizedText(
        tr: 'Dürüstlük, kimse görmediğinde de önemlidir.',
        de: 'Ehrlichkeit zählt auch dann, wenn niemand zusieht.',
        en: 'Honesty counts even when nobody is watching.',
      ),
    ),
    ValuesItem(
      emoji: '🍪',
      situation: LocalizedText(
        tr: 'Kardeşin son kurabiyeyi kimin yediğini soruyor. Sen yedin.',
        de: 'Dein Bruder fragt, wer den letzten Keks gegessen hat. Du warst es.',
        en: 'Your brother asks who ate the last cookie. It was you.',
      ),
      options: [
        LocalizedText(
          tr: '“Bendim, özür dilerim!” derim.',
          de: 'Ich sage: „Ich war es, Entschuldigung!“',
          en: 'I say: “It was me, sorry!”',
        ),
        LocalizedText(
          tr: '“Ben değildim” derim.',
          de: 'Ich sage: „Ich war es nicht.“',
          en: 'I say: “It wasn’t me.”',
        ),
        LocalizedText(
          tr: 'Kaçıp saklanırım.',
          de: 'Ich laufe weg und verstecke mich.',
          en: 'I run away and hide.',
        ),
      ],
      lesson: LocalizedText(
        tr: 'Hatamızı kabul etmek bizi güçlü ve güvenilir yapar.',
        de: 'Fehler zuzugeben macht uns stark und vertrauenswürdig.',
        en: 'Admitting a mistake makes us strong and trustworthy.',
      ),
    ),
    ValuesItem(
      emoji: '🤝',
      situation: LocalizedText(
        tr: 'Sözünü tutmak ne demektir?',
        de: 'Was bedeutet es, ein Versprechen zu halten?',
        en: 'What does it mean to keep a promise?',
      ),
      options: [
        LocalizedText(
          tr: 'Söylediğini yapmak.',
          de: 'Das zu tun, was man gesagt hat.',
          en: 'Doing what you said you would do.',
        ),
        LocalizedText(
          tr: 'Hemen unutmak.',
          de: 'Es schnell vergessen.',
          en: 'Forgetting it quickly.',
        ),
        LocalizedText(
          tr: 'Sadece canın isterse yapmak.',
          de: 'Es nur tun, wenn man Lust hat.',
          en: 'Only doing it if you feel like it.',
        ),
      ],
      lesson: LocalizedText(
        tr: 'Sözünü tutan insana herkes güvenir.',
        de: 'Auf Menschen, die ihr Wort halten, kann man sich verlassen.',
        en: 'People can rely on someone who keeps their word.',
      ),
    ),
  ],
  // 2 – Helping & sharing
  [
    ValuesItem(
      emoji: '🥪',
      situation: LocalizedText(
        tr: 'Bir sınıf arkadaşının bugün yiyeceği yok. Ne yapabilirsin?',
        de: 'Ein Kind aus deiner Klasse hat heute kein Pausenbrot. Was kannst du tun?',
        en: 'A classmate has no lunch today. What can you do?',
      ),
      options: [
        LocalizedText(
          tr: 'Yiyeceğimi onunla paylaşırım.',
          de: 'Ich teile mein Essen mit ihm.',
          en: 'I share my food with them.',
        ),
        LocalizedText(
          tr: 'Önünde yemeğimi yerim.',
          de: 'Ich esse vor ihm mein Brot.',
          en: 'I eat my lunch in front of them.',
        ),
        LocalizedText(tr: 'Ona gülerim.', de: 'Ich lache ihn aus.', en: 'I laugh at them.'),
      ],
      lesson: LocalizedText(
        tr: 'Paylaşınca mutluluk çoğalır.',
        de: 'Wenn wir teilen, wird die Freude größer.',
        en: 'When we share, happiness grows.',
      ),
    ),
    ValuesItem(
      emoji: '🛍️',
      situation: LocalizedText(
        tr: 'Annen ağır poşetler taşıyor.',
        de: 'Deine Mutter trägt schwere Einkaufstaschen.',
        en: 'Your mother is carrying heavy shopping bags.',
      ),
      options: [
        LocalizedText(
          tr: 'Taşımasına yardım ederim.',
          de: 'Ich helfe ihr beim Tragen.',
          en: 'I help her carry them.',
        ),
        LocalizedText(
          tr: 'Oynamaya devam ederim.',
          de: 'Ich spiele einfach weiter.',
          en: 'I just keep playing.',
        ),
        LocalizedText(
          tr: 'Acele etmesini söylerim.',
          de: 'Ich sage, sie soll sich beeilen.',
          en: 'I tell her to hurry up.',
        ),
      ],
      lesson: LocalizedText(
        tr: 'Ailemize yardım etmek sevgimizi göstermenin bir yoludur.',
        de: 'Der Familie zu helfen ist eine Art, Liebe zu zeigen.',
        en: 'Helping our family is a way of showing love.',
      ),
    ),
    ValuesItem(
      emoji: '🧒',
      situation: LocalizedText(
        tr: 'Okula yeni gelen bir çocuk tek başına duruyor.',
        de: 'Ein neues Kind steht in der Pause ganz allein.',
        en: 'A new child at school is standing all alone.',
      ),
      options: [
        LocalizedText(
          tr: 'Onu oyuna davet ederim.',
          de: 'Ich lade es zum Mitspielen ein.',
          en: 'I invite them to play.',
        ),
        LocalizedText(tr: 'Görmezden gelirim.', de: 'Ich beachte es nicht.', en: 'I ignore them.'),
        LocalizedText(
          tr: 'Arkasından fısıldaşırım.',
          de: 'Ich tuschle über es.',
          en: 'I whisper about them.',
        ),
      ],
      lesson: LocalizedText(
        tr: 'Küçük bir davet, birinin gününü güzelleştirebilir.',
        de: 'Eine kleine Einladung kann jemandem den Tag retten.',
        en: 'A small invitation can make someone’s day.',
      ),
    ),
    ValuesItem(
      emoji: '🩹',
      situation: LocalizedText(
        tr: 'Arkadaşın düştü ve ağlıyor.',
        de: 'Dein Freund ist hingefallen und weint.',
        en: 'Your friend fell down and is crying.',
      ),
      options: [
        LocalizedText(
          tr: 'Kalkmasına yardım eder, iyi olup olmadığını sorarım.',
          de: 'Ich helfe ihm auf und frage, ob alles okay ist.',
          en: 'I help them up and ask if they are okay.',
        ),
        LocalizedText(tr: 'Ona gülerim.', de: 'Ich lache.', en: 'I laugh.'),
        LocalizedText(tr: 'Gider giderim.', de: 'Ich gehe einfach weg.', en: 'I just walk away.'),
      ],
      lesson: LocalizedText(
        tr: 'Zor anlarda yanında olmak gerçek arkadaşlıktır.',
        de: 'In schweren Momenten da zu sein ist echte Freundschaft.',
        en: 'Being there in hard moments is true friendship.',
      ),
    ),
    ValuesItem(
      emoji: '🧸',
      situation: LocalizedText(
        tr: 'Artık oynamadığın birçok oyuncağın var.',
        de: 'Du hast viele Spielsachen, mit denen du nicht mehr spielst.',
        en: 'You have many toys you no longer play with.',
      ),
      options: [
        LocalizedText(
          tr: 'İhtiyacı olan çocuklara bağışlayabilirim.',
          de: 'Ich kann sie Kindern schenken, die sie brauchen.',
          en: 'I could give them to children who need them.',
        ),
        LocalizedText(
          tr: 'Hepsini çöpe atarım.',
          de: 'Ich werfe alle in den Müll.',
          en: 'I throw them all in the bin.',
        ),
        LocalizedText(
          tr: 'Kimse almasın diye saklarım.',
          de: 'Ich verstecke sie, damit sie keiner bekommt.',
          en: 'I hide them so nobody gets them.',
        ),
      ],
      lesson: LocalizedText(
        tr: 'Bize gerekmeyen şeyler başkasını çok mutlu edebilir.',
        de: 'Was wir nicht mehr brauchen, kann andere sehr glücklich machen.',
        en: 'What we no longer need can make others very happy.',
      ),
    ),
  ],
  // 3 – Respect & kindness
  [
    ValuesItem(
      emoji: '👵',
      situation: LocalizedText(
        tr: 'Büyüklerimizle nasıl konuşmalıyız?',
        de: 'Wie sprechen wir mit älteren Menschen?',
        en: 'How should we talk to older people?',
      ),
      options: [
        LocalizedText(
          tr: 'Kibar ve saygılı.',
          de: 'Höflich und freundlich.',
          en: 'Politely and kindly.',
        ),
        LocalizedText(tr: 'Bağırarak ve kaba.', de: 'Laut und frech.', en: 'Loudly and rudely.'),
        LocalizedText(
          tr: 'Onlara hiç cevap vermeyiz.',
          de: 'Wir antworten gar nicht.',
          en: 'We don’t answer at all.',
        ),
      ],
      lesson: LocalizedText(
        tr: 'Büyüklere saygı göstermek güzel bir davranıştır.',
        de: 'Älteren Menschen Respekt zu zeigen ist eine schöne Haltung.',
        en: 'Showing respect to older people is a beautiful habit.',
      ),
    ),
    ValuesItem(
      emoji: '🌍',
      situation: LocalizedText(
        tr: 'Bir arkadaşının dini ya da kültürü seninkinden farklı.',
        de: 'Ein Kind hat eine andere Religion oder Kultur als du.',
        en: 'A friend has a different religion or culture than you.',
      ),
      options: [
        LocalizedText(
          tr: 'Ona saygı duyar, merakla öğrenirim.',
          de: 'Ich respektiere es und lerne neugierig dazu.',
          en: 'I respect them and am curious to learn.',
        ),
        LocalizedText(
          tr: 'Onunla alay ederim.',
          de: 'Ich mache mich lustig.',
          en: 'I make fun of them.',
        ),
        LocalizedText(
          tr: 'Onunla oynamam.',
          de: 'Ich spiele nicht mit ihm.',
          en: 'I won’t play with them.',
        ),
      ],
      lesson: LocalizedText(
        tr: 'Farklılıklar dünyayı zenginleştirir. Herkes saygıyı hak eder.',
        de: 'Unterschiede machen die Welt reicher. Alle verdienen Respekt.',
        en: 'Differences make the world richer. Everyone deserves respect.',
      ),
    ),
    ValuesItem(
      emoji: '🌳',
      situation: LocalizedText(
        tr: 'Parkta yerde çöp görüyorsun.',
        de: 'Im Park liegt Müll auf dem Boden.',
        en: 'You see rubbish on the ground in the park.',
      ),
      options: [
        LocalizedText(
          tr: 'Alıp çöp kutusuna atarım.',
          de: 'Ich werfe ihn in den Mülleimer.',
          en: 'I put it in the bin.',
        ),
        LocalizedText(
          tr: 'Ayağımla iteklerim.',
          de: 'Ich kicke ihn weiter.',
          en: 'I kick it away.',
        ),
        LocalizedText(
          tr: 'Ben de çöp atarım.',
          de: 'Ich werfe noch mehr Müll dazu.',
          en: 'I drop more rubbish too.',
        ),
      ],
      lesson: LocalizedText(
        tr: 'Doğayı korumak hepimizin görevidir.',
        de: 'Die Natur zu schützen ist unser aller Aufgabe.',
        en: 'Protecting nature is everyone’s job.',
      ),
    ),
    ValuesItem(
      emoji: '🐈',
      situation: LocalizedText(
        tr: 'Evinin önünde aç bir kedi var.',
        de: 'Vor deinem Haus sitzt eine hungrige Katze.',
        en: 'There is a hungry cat outside your house.',
      ),
      options: [
        LocalizedText(
          tr: 'Bir büyüğe sorup ona su ve mama veririm.',
          de: 'Ich frage einen Erwachsenen und wir geben ihr Wasser und Futter.',
          en: 'I ask an adult and we give it water and food.',
        ),
        LocalizedText(
          tr: 'Ona taş atarım.',
          de: 'Ich werfe Steine nach ihr.',
          en: 'I throw stones at it.',
        ),
        LocalizedText(tr: 'Onu kovalarım.', de: 'Ich jage sie weg.', en: 'I chase it away.'),
      ],
      lesson: LocalizedText(
        tr: 'Hayvanlara şefkat göstermek iyi kalpli olmaktır.',
        de: 'Tieren gegenüber freundlich zu sein zeigt ein gutes Herz.',
        en: 'Being kind to animals shows a good heart.',
      ),
    ),
    ValuesItem(
      emoji: '🙂',
      situation: LocalizedText(
        tr: 'Bir şey isterken hangi kelime kibardır?',
        de: 'Welches Wort ist höflich, wenn man etwas möchte?',
        en: 'Which word is polite when you want something?',
      ),
      options: [
        LocalizedText(tr: 'Lütfen', de: 'Bitte', en: 'Please'),
        LocalizedText(tr: 'Hemen ver!', de: 'Gib sofort!', en: 'Give it now!'),
        LocalizedText(tr: 'O benim!', de: 'Meins!', en: 'Mine!'),
      ],
      lesson: LocalizedText(
        tr: '“Lütfen” ve “teşekkür ederim” sihirli kelimelerdir.',
        de: '„Bitte“ und „Danke“ sind Zauberwörter.',
        en: '“Please” and “thank you” are magic words.',
      ),
    ),
  ],
  // 4 – Thankfulness & patience
  [
    ValuesItem(
      emoji: '🎁',
      situation: LocalizedText(
        tr: 'Büyükannen sana bir hediye verdi.',
        de: 'Deine Oma schenkt dir etwas.',
        en: 'Your grandmother gives you a present.',
      ),
      options: [
        LocalizedText(
          tr: 'İçtenlikle teşekkür ederim.',
          de: 'Ich bedanke mich herzlich.',
          en: 'I thank her warmly.',
        ),
        LocalizedText(tr: 'Hiçbir şey söylemem.', de: 'Ich sage gar nichts.', en: 'I say nothing.'),
        LocalizedText(
          tr: 'Beğenmediğimi söylerim.',
          de: 'Ich meckere darüber.',
          en: 'I complain about it.',
        ),
      ],
      lesson: LocalizedText(
        tr: 'Teşekkür etmek, karşımızdakini mutlu eder.',
        de: 'Danke zu sagen macht dem anderen Freude.',
        en: 'Saying thank you brings joy to others.',
      ),
    ),
    ValuesItem(
      emoji: '⏳',
      situation: LocalizedText(
        tr: 'Uzun bir sırada beklemen gerekiyor.',
        de: 'Du musst in einer langen Schlange warten.',
        en: 'You have to wait in a long queue.',
      ),
      options: [
        LocalizedText(
          tr: 'Sabırla sıramı beklerim.',
          de: 'Ich warte geduldig, bis ich dran bin.',
          en: 'I wait patiently for my turn.',
        ),
        LocalizedText(
          tr: 'Öne geçmek için iterim.',
          de: 'Ich dränge mich vor.',
          en: 'I push to the front.',
        ),
        LocalizedText(tr: 'Bağırırım.', de: 'Ich schreie herum.', en: 'I start shouting.'),
      ],
      lesson: LocalizedText(
        tr: 'Sabır, herkese adil davranmamızı sağlar.',
        de: 'Geduld hilft uns, fair zu allen zu sein.',
        en: 'Patience helps us be fair to everyone.',
      ),
    ),
    ValuesItem(
      emoji: '💞',
      situation: LocalizedText(
        tr: 'Arkadaşın seni üzdüğü için özür diliyor.',
        de: 'Deine Freundin entschuldigt sich, weil sie dich verletzt hat.',
        en: 'Your friend says sorry for hurting your feelings.',
      ),
      options: [
        LocalizedText(
          tr: 'Onu affeder, barışırız.',
          de: 'Ich verzeihe ihr und wir vertragen uns.',
          en: 'I forgive them and we make up.',
        ),
        LocalizedText(
          tr: 'Sonsuza kadar küserim.',
          de: 'Ich bleibe für immer böse.',
          en: 'I stay angry forever.',
        ),
        LocalizedText(
          tr: 'Ben de onu üzerim.',
          de: 'Ich verletze sie zurück.',
          en: 'I hurt them back.',
        ),
      ],
      lesson: LocalizedText(
        tr: 'Affetmek kalbi hafifletir ve dostluğu korur.',
        de: 'Verzeihen macht das Herz leicht und rettet Freundschaften.',
        en: 'Forgiving lightens the heart and saves friendships.',
      ),
    ),
    ValuesItem(
      emoji: '🏆',
      situation: LocalizedText(
        tr: 'Bir oyunu kaybettin.',
        de: 'Du hast ein Spiel verloren.',
        en: 'You lost a game.',
      ),
      options: [
        LocalizedText(
          tr: 'Kazananı tebrik eder, tekrar denerim.',
          de: 'Ich gratuliere und versuche es nochmal.',
          en: 'I congratulate the winner and try again.',
        ),
        LocalizedText(
          tr: 'Oyunu fırlatırım.',
          de: 'Ich werfe das Spiel weg.',
          en: 'I throw the game away.',
        ),
        LocalizedText(
          tr: 'Kazanan hile yaptı derim.',
          de: 'Ich sage, der andere hat geschummelt.',
          en: 'I say the winner cheated.',
        ),
      ],
      lesson: LocalizedText(
        tr: 'Kaybetmeyi bilmek de bir kazanımdır.',
        de: 'Gut verlieren zu können ist auch ein Gewinn.',
        en: 'Being a good loser is a win too.',
      ),
    ),
    ValuesItem(
      emoji: '🌈',
      situation: LocalizedText(
        tr: 'Her gün neler için şükredebiliriz?',
        de: 'Wofür können wir jeden Tag dankbar sein?',
        en: 'What can we be thankful for every day?',
      ),
      options: [
        LocalizedText(
          tr: 'Ailemiz, arkadaşlarımız, yemeğimiz ve sağlığımız',
          de: 'Familie, Freunde, Essen und Gesundheit',
          en: 'Family, friends, food and health',
        ),
        LocalizedText(tr: 'Hiçbir şey için', de: 'Für gar nichts', en: 'Nothing at all'),
        LocalizedText(
          tr: 'Sadece yeni oyuncaklar için',
          de: 'Nur für neue Spielsachen',
          en: 'Only new toys',
        ),
      ],
      lesson: LocalizedText(
        tr: 'Sahip olduklarımızın farkına varmak bizi mutlu eder.',
        de: 'Wer sieht, was er hat, ist glücklicher.',
        en: 'Noticing what we have makes us happier.',
      ),
    ),
  ],
  // 5 – Religions & festivals (factual, respectful religious culture)
  [
    ValuesItem(
      emoji: '📖',
      situation: LocalizedText(
        tr: 'İslam’ın kutsal kitabının adı nedir?',
        de: 'Wie heißt das heilige Buch des Islam?',
        en: 'What is the holy book of Islam called?',
      ),
      options: [
        LocalizedText(tr: 'Kur’an-ı Kerim', de: 'der Koran', en: 'the Quran'),
        LocalizedText(tr: 'İncil', de: 'die Bibel', en: 'the Bible'),
        LocalizedText(tr: 'Tevrat', de: 'die Tora', en: 'the Torah'),
      ],
      lesson: LocalizedText(
        tr: 'Müslümanların kutsal kitabı Kur’an, Hristiyanlarınki İncil, Yahudilerinki Tevrat’tır.',
        de: 'Muslime lesen den Koran, Christen die Bibel und Juden die Tora.',
        en: 'Muslims read the Quran, Christians the Bible and Jews the Torah.',
      ),
    ),
    ValuesItem(
      emoji: '🌙',
      situation: LocalizedText(
        tr: 'Ramazan Bayramı hangi ayın sonunda kutlanır?',
        de: 'Am Ende welches Monats wird das Ramadanfest gefeiert?',
        en: 'Eid al-Fitr is celebrated at the end of which month?',
      ),
      options: [
        LocalizedText(tr: 'Ramazan ayı', de: 'Ramadan', en: 'Ramadan'),
        LocalizedText(tr: 'Yaz tatili', de: 'Sommerferien', en: 'the summer holidays'),
        LocalizedText(tr: 'Paskalya', de: 'Ostern', en: 'Easter'),
      ],
      lesson: LocalizedText(
        tr: 'Müslümanlar Ramazan ayında oruç tutar ve sonunda bayram kutlar.',
        de: 'Muslime fasten im Ramadan und feiern danach das Ramadanfest (Zuckerfest).',
        en: 'Muslims fast during Ramadan and celebrate Eid al-Fitr afterwards.',
      ),
    ),
    ValuesItem(
      emoji: '🎄',
      situation: LocalizedText(
        tr: 'Hristiyanlar Hz. İsa’nın doğumunu hangi bayramla kutlar?',
        de: 'Mit welchem Fest feiern Christen die Geburt von Jesus?',
        en: 'Which festival do Christians celebrate for the birth of Jesus?',
      ),
      options: [
        LocalizedText(tr: 'Noel', de: 'Weihnachten', en: 'Christmas'),
        LocalizedText(tr: 'Kurban Bayramı', de: 'Opferfest', en: 'Eid al-Adha'),
        LocalizedText(tr: 'Hanuka', de: 'Chanukka', en: 'Hanukkah'),
      ],
      lesson: LocalizedText(
        tr: 'Her dinin kendine özgü bayramları vardır. Bayramlar paylaşma ve birlik zamanıdır.',
        de: 'Jede Religion hat eigene Feste. Feste sind Zeiten des Teilens und der Gemeinschaft.',
        en: 'Every religion has its own festivals – times of sharing and togetherness.',
      ),
    ),
    ValuesItem(
      emoji: '🕍',
      situation: LocalizedText(
        tr: 'Yahudilerin ibadet ettiği yere ne denir?',
        de: 'Wie heißt das Gotteshaus der Juden?',
        en: 'What is the Jewish house of prayer called?',
      ),
      options: [
        LocalizedText(tr: 'Sinagog', de: 'Synagoge', en: 'synagogue'),
        LocalizedText(tr: 'Cami', de: 'Moschee', en: 'mosque'),
        LocalizedText(tr: 'Kilise', de: 'Kirche', en: 'church'),
      ],
      lesson: LocalizedText(
        tr: 'Müslümanlar camide, Hristiyanlar kilisede, Yahudiler sinagogda ibadet eder.',
        de: 'Muslime beten in der Moschee, Christen in der Kirche und Juden in der Synagoge.',
        en: 'Muslims pray in a mosque, Christians in a church and Jews in a synagogue.',
      ),
    ),
    ValuesItem(
      emoji: '💛',
      situation: LocalizedText(
        tr: 'Neredeyse bütün dinler bize ne öğretir?',
        de: 'Was lehren fast alle Religionen?',
        en: 'What do almost all religions teach?',
      ),
      options: [
        LocalizedText(
          tr: 'İnsanlara iyi davranmayı',
          de: 'Gut zu anderen Menschen zu sein',
          en: 'To be good to other people',
        ),
        LocalizedText(
          tr: 'Sadece kendini düşünmeyi',
          de: 'Nur an sich selbst zu denken',
          en: 'To think only of yourself',
        ),
        LocalizedText(
          tr: 'Kimseye yardım etmemeyi',
          de: 'Niemandem zu helfen',
          en: 'Never to help anyone',
        ),
      ],
      lesson: LocalizedText(
        tr: 'Sevgi, merhamet ve yardımlaşma pek çok inancın ortak değeridir.',
        de: 'Liebe, Mitgefühl und Hilfsbereitschaft verbinden viele Glaubensrichtungen.',
        en: 'Love, compassion and helping others are shared by many faiths.',
      ),
    ),
  ],
];
