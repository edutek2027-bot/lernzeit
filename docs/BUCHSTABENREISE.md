# Buchstabenreise – Lesenlernen in der VS 1

Diese Datei hält fest, in welcher Reihenfolge die App die Buchstaben einführt und warum, wie eine Buchstaben-Insel aufgebaut ist und wie man neue Buchstaben ergänzt.

## Gibt es eine verbindliche Reihenfolge in Österreich?

Nein. Der Lehrplan der Volksschule schreibt keine Buchstabenfolge vor. Die Reihenfolge ergibt sich aus der **Fibel**, die die Schule verwendet. Typische Anfänge laut einer Fibel-Übersicht (Stand 2016, bitte mit der aktuellen Auflage abgleichen):

| Fibel | Beginn |
|---|---|
| Mimi | M, A, I, O, L, T, R, S … |
| Frohes Lernen | M, I, A, O, S … |
| Löwenzahn | M, A, I, O, P … |
| Karibu | O, I, U, A, E, M, L, S … |

Fast alle Fibeln folgen denselben didaktischen Regeln. Nach diesen Regeln richtet sich auch die App.

## Regeln aus der Sicht einer Lehrkraft

1. **Zuerst Dauerlaute** (M, L, S, N, R, F, W): Man kann sie lang ziehen („mmmm“). Dadurch gelingt das Zusammenschleifen zu Silben („mmmaaa → Ma“) leicht.
2. **Vokale früh**, damit schon in den ersten Wochen Silben und Wörter gelesen werden können (Mama, Oma, Lama).
3. **Stopplaute später** (T, D, K, B, P, G): Sie lassen sich nicht dehnen, das Schleifen ist schwerer.
4. **Verwechselbare Buchstaben nie nah beieinander**: b/d, p/q, b/p, m/n, ei/ie und I/l haben jeweils mehrere Wochen Abstand.
5. **E nicht ganz am Anfang**: Das unbetonte e (wie in Mal*e*r) klingt anders. Die erste Lese-Erfahrung soll lauttreu sein.
6. **Zwielaute und Buchstabengruppen als eigene Inseln** (Ei, Au, Eu, Sch, Ch, ie, St, Sp, Pf, Qu): Kinder lernen sie als *einen* Laut.
7. **Nur lesen, was man schon kennt**: Auf jeder Insel kommen nur Wörter aus bereits gelernten Buchstaben vor. Ein Test prüft das automatisch.

## Jahresplan (ca. 1 Insel pro Schulwoche)

| Phase | Zeitraum | Buchstaben | Damit lesbar (Beispiele) |
|---|---|---|---|
| 1 | Sept – Okt | **M, A, I, O, L, U** ✅ in der App | Mama, Oma, Lama, Lolli, lila, Alm, Uli |
| 2 | Okt – Nov | **S, E, N, R, T, F** ✅ in der App | Sofa, Nase, Ananas, Roller, Tomate, Elefant, *Uli malt. Timo turnt.* |
| 3 | Nov – Dez | **W, H, Ei, D, K, Au** ✅ in der App | Wasser, Hose, Eis, Seife, Delfin, Rakete, Auto, *Eine Maus im Haus.* |
| 4 | Jän – Feb | Sch, G, Z, ie, B, Ch | Schule, Gans, Zebra, Biene, Buch |
| 5 | Feb – Apr | P, Eu, J, Ä, Ö, Ü, St, Sp, Pf, V, ß, Qu, X, Y, C | Pinsel, Eule, Jause, Käse, Öl, Übung, Stern … |

Ab Mai: Lesen von kurzen Sätzen und Texten, Wiederholung unsicherer Buchstaben.

## Aufbau einer Insel (Beispiel U)

1. **Kennenlernen 👋**: Anlautbild 🦉 „**U**hu“, „U wie Uhu“. Danach 3–4 Sätze, um das Tier kennenzulernen (Der Uhu ist eine große Eule … Er ruft „Uhu, uhu!“). Zum Schluss der Buchstabe **U u** und weitere Wörter (Uhr, Ufo, U-Bahn).
2. **Hör-Detektiv 👂**: Ein Wort wird vorgesprochen (nur Bild, kein Text). Das Kind sagt, wo es das U hört: Anfang, Mitte oder Ende.
3. **Buchstaben fangen 🫧**: In 12 Blasen alle **U** und **u** finden. Großes I und kleines l kommen nie als Ablenker vor, weil sie gleich aussehen.
4. **Silben-Schaukel 🎠**: **M** + **u** rutschen zusammen zu „Mu“. Danach hört das Kind eine Silbe und wählt sie aus.
5. **Lesen & Hören 📖**: Wörter in Silbenfarben (blau/rot), z. B. **U**-**li**. Bei Wörtern mit Bild wählt das Kind das passende Bild. Bei Namen liest es laut, hört zur Kontrolle und sagt selbst: „Richtig gelesen 👍“ oder „Nochmal 🤔“.

Jede Station gibt 1–3 Sterne, je nach Fehleranzahl. Sind alle Stationen fertig, erscheint „🏆 Buchstabe geschafft!“.

## Neue Buchstaben ergänzen

Die Inseln stehen in `assets/content/letters/de-vs1.json`. Eine neue Insel wird in der richtigen Reihenfolge in `letters` eingefügt:

```json
{
  "id": "s", "upper": "S", "lower": "s",
  "anchor": {"word": "Sonne", "emoji": "☀️"},
  "facts": ["Die Sonne ist ein riesiger Stern.", "Sie gibt uns Licht und Wärme.", "…"],
  "moreWords": [{"word": "Sofa", "emoji": "🛋️"}],
  "detective": [{"word": "Sonne", "emoji": "☀️", "pos": "start"}, {"word": "Hose", "emoji": "👖", "pos": "middle"}, {"word": "Haus", "emoji": "🏠", "pos": "end"}],
  "syllables": ["Sa", "So", "Si"],
  "words": [{"word": "So-fa", "emoji": "🛋️"}, {"word": "Sa-mi"}]
}
```

- `word` mit `-` zwischen den Silben ergibt die Silbenfarben. Bei Sätzen steht `-` auch vor jedem weiteren Wort: `"U-li- malt."`.
- Hör-Detektiv-Wörter dürfen den Laut nur **einmal** enthalten (nicht „Ente“ für E), sonst ist unklar, wo man ihn hört. Doppelbuchstaben (Lamm, Bett) zählen als ein Laut.
- **Zwielaute und Buchstabengruppen** (ei, au, eu, ie, sch, ch, pf, qu, st/sp am Silbenanfang) gelten erst nach ihrer eigenen Insel als lesbar, auch wenn die Einzelbuchstaben schon bekannt sind. „Eis“ ist also erst nach der Ei-Insel lesbar. Über Silbengrenzen hinweg gilt das nicht (Mu-se-um).
- **D am Wortende** klingt wie T (Hund), **H nach einem Vokal** ist stumm (Kuh). Der Hör-Detektiv fragt dort nur nach Anfang und Mitte.
- Beim R nur Wörter mit hörbarem R wählen: Am Wortende klingt R meist wie „a“ (Tiger, Uhr). Deshalb fragt die R-Insel nur nach Anfang und Mitte.
- Wörter ohne `emoji` (z. B. Namen) werden mit Vorlesen und Selbstkontrolle geübt.
- `flutter test test/letters_test.dart` prüft, dass nur bekannte Buchstaben gelesen werden und die Hör-Detektiv-Angaben stimmen.

## Offene Punkte

- **Echte Lautaufnahmen**: Die Sprachausgabe spricht Silben und Wörter richtig. Einzelne Konsonanten spricht sie aber mit dem Buchstabennamen („Em“ statt „mmm“). Für die Lautiermethode sollten ca. 35 kurze Aufnahmen (je ca. 1 Sekunde) ergänzt werden.
- **Nachspuren** der Buchstaben mit dem Finger (Schreibrichtung) ist als nächste Station vorgesehen.
- Die Inseln sind derzeit in der App eingebaut. Ein späterer Schritt ist die Aktualisierung über `content/`, wie bei den Wochenthemen.
