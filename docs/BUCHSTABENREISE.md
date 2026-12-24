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

1. **Zuerst die Selbstlaute A, E, I, O, U** (wie z. B. in Karibu). Sobald der erste Mitlaut dazukommt, kann das Kind damit schon **viele** Silben und Wörter lesen: Mit dem M sind das Ma, Me, Mi, Mo, Mu und Mama, Oma, Omi, Mimi, Mia, Emma.
2. **Dann Dauerlaute** (M, L, S, N, R, F, W): Man kann sie lang ziehen („mmmm“). Dadurch gelingt das Zusammenschleifen zu Silben („mmmaaa → Ma“) leicht.
3. **Stopplaute später** (T, D, K, B, P, G): Sie lassen sich nicht dehnen, das Schleifen ist schwerer.
4. **Verwechselbare Buchstaben nie nah beieinander**: b/d, p/q, b/p, m/n, ei/ie und I/l haben jeweils mehrere Wochen Abstand.
5. **Viel lesen, auch zu Hause**: Jede Insel hat eine lange Leseliste (Silbenteppich und alle schon lesbaren Wörter). Die Liste wächst mit jedem Buchstaben und lässt sich für die Eltern teilen oder ausdrucken.
6. **Zwielaute und Buchstabengruppen als eigene Inseln** (Ei, Au, Eu, Sch, Ch, ie, St, Sp, Pf, Qu): Kinder lernen sie als *einen* Laut.
7. **Nur lesen, was man schon kennt**: Auf jeder Insel kommen nur Wörter aus bereits gelernten Buchstaben vor. Ein Test prüft das automatisch.

## Jahresplan (ca. 1 Insel pro Schulwoche)

| Phase | Zeitraum | Buchstaben | Damit lesbar (Beispiele) |
|---|---|---|---|
| 1 | Sept – Okt | **A, E, I, O, U, M, L** ✅ in der App | Ma Me Mi Mo Mu · Mama, Oma, Omi, Mimi, Mia, Emma, Lama, Lolli, Uli |
| 2 | Okt – Nov | **S, N, R, T, F** ✅ in der App | Sofa, Nase, Ananas, Roller, Tomate, Elefant, *Uli malt. Timo turnt.* |
| 3 | Nov – Dez | **W, H, Ei, D, K, Au** ✅ in der App | Wasser, Hose, Uhu, Eis, Seife, Delfin, Rakete, Auto, *Eine Maus im Haus.* |
| 4 | Jän – Feb | **Sch, G, Z, ie, B, Ch** ✅ in der App | Schule, Fisch, Igel, Zebra, Ziege, Banane, Biene, Buch, Kuchen, *Wir gehen in die Schule.* |
| 5 | Feb – Apr | **P, Eu, J, Ä, Ö, Ü, St, Sp, Pf, V, ß, Qu, X, Y, C** ✅ in der App | Opa, Eule, Jause, Käse, Löwe, Küken, Stern, Spinne, Apfel, Vogel, Straße, Qualle, Taxi, Pony, Clown, Zucker |

Ab Mai: Lesen von kurzen Sätzen und Texten, Wiederholung unsicherer Buchstaben.

## Aufbau einer Insel (Beispiel M)

Die Selbstlaut-Inseln (A–U) haben die Stationen 1–3. Ab dem M gibt es alle sechs Stationen.

1. **Kennenlernen 👋**: Anlautbild 🐭 „**M**aus“, „M wie Maus“. Danach 3–4 Sätze, um das Tier kennenzulernen. Beim U ist es zum Beispiel der Uhu: „Der Uhu ist eine große Eule … Er ruft ‚Uhu, uhu!‘“. Zum Schluss der Buchstabe **M m** und weitere Wörter (Mond, Milch, Melone).
2. **Hör-Detektiv 👂**: Ein Wort wird vorgesprochen (nur Bild, kein Text). Das Kind sagt, wo es das M hört: Anfang, Mitte oder Ende.
3. **Buchstaben fangen 🫧**: In 12 Blasen alle **M** und **m** finden. Großes I und kleines l kommen nie als Ablenker vor, weil sie gleich aussehen.
4. **Silben-Schaukel 🎠**: **M** + **u** rutschen zusammen zu „Mu“. Danach hört das Kind eine Silbe und wählt sie aus.
5. **Lesen & Hören 📖**: Bis zu 10 Wörter in Silbenfarben (blau/rot), z. B. **Ma**-**ma**, **O**-**ma**. Bei Wörtern mit Bild wählt das Kind das passende Bild. Bei Namen liest es laut, hört zur Kontrolle und sagt selbst: „Richtig gelesen 👍“ oder „Nochmal 🤔“.
6. **Lesen üben 📚**: Der **Silbenteppich** (Ma Me Mi Mo Mu · am em im om um) und **alle** Wörter, die das Kind schon lesen kann: zuerst die neuen mit M, dann die älteren zum Wiederholen. Jedes Wort lässt sich antippen und anhören. Über „Leseliste für zu Hause teilen“ bekommen die Eltern die Liste mit Silbenstrichen (Ma-ma, O-mi) zum Ausdrucken.

Jede Station gibt 1–3 Sterne, je nach Fehleranzahl. Sind alle Stationen fertig, erscheint „🏆 Buchstabe geschafft!“.

## Wortschatz (`wordBank`)

In `wordBank` stehen ca. 180 lauttreue Wörter und kurze Sätze, gerne mit Bild:

```json
"wordBank": [{"word": "O-ma", "emoji": "👵"}, {"word": "O-mi"}, {"word": "U-hu", "emoji": "🦉"}, {"word": "O-pa", "emoji": "👴"}]
```

Die App ordnet jedes Wort automatisch der ersten Insel zu, ab der es lesbar ist. Auf der M-Insel steht deshalb „Oma“, „Uhu“ erscheint erst beim H und „Opa“ erst beim P. Neue Wörter einfach dazuschreiben; die Reihenfolge in der Liste spielt keine Rolle.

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
- **ie und Ch** stehen nie am Wortanfang. Das Ankerwort hat den Laut deshalb in der Mitte (B**ie**ne, Dra**ch**e), und dort wird er rot markiert. Der Hör-Detektiv fragt hier nur nach Mitte und Ende.
- `say` (optional) legt fest, wie die Sprachausgabe den Laut ansagt, wo sie sonst buchstabieren würde (ie → „langes I“, Ch → „ch“).
- **Ch beginnt keine Silbe**: Der Silbenteppich der Ch-Insel zeigt nur ach, ech, ich, och, uch.
- Ein Wort zählt nur dann für einen Laut, wenn er nicht Teil einer längeren Gruppe ist. „Schule“ ist kein Ch-Wort, „Eis“ ist kein E-Wort.
- **Verwechslungen** kommen beim Buchstaben-Fangen gezielt als falsche Antworten vor: b/d/p/q, m/n, sch/ch, ei/ie/eu/au. So lernt das Kind, genau hinzusehen.
- **St und Sp** klingen nur am Silbenanfang wie „scht“, „schp“ (Stern, ge-stern). „Nest“ und „Wespe“ zählen nicht als St-/Sp-Wörter und sind schon vorher lesbar.
- **ß** hat keine eigene Großform. Karte und Titel zeigen es nur einmal („ß“ statt „ß ß“). Ids bleiben ASCII: `ae`, `oe`, `ue`, `ss`.
- **ck** gilt ab der C-Insel als lesbar (Zucker, Jacke, Schnecke). Bis dahin sind diese Wörter im Wortschatz ausgefiltert.
- **äu** hat (noch) keine eigene Insel. Wörter wie „Bäume“ werden deshalb nicht angeboten.
- **Nachspuren ✍️** (Station nach „Buchstaben fangen“): zuerst der Großbuchstabe, dann der kleine, bei Gruppen Buchstabe für Buchstabe (S-c-h). Die Formen stehen in `lib/models/strokes.dart` als Striche in Schreibrichtung (Druckschrift), im Vierliniensystem: 0 Oberlinie, 0,5 Mittellinie, 1 Grundlinie, 1,4 Unterlinie. Das Kind beginnt beim grünen Punkt und folgt dem Pfeil. Rückwärts oder an der falschen Stelle anfangen zählt nicht. Wer die Linie verlässt, macht beim Punkt weiter, und das zählt als Fehler für die Sterne. Ein neuer Buchstabe braucht nur einen Eintrag in `_glyphs`.
- Wörter ohne `emoji` (z. B. Namen) werden mit Vorlesen und Selbstkontrolle geübt.
- `flutter test test/letters_test.dart` prüft, dass nur bekannte Buchstaben gelesen werden und die Hör-Detektiv-Angaben stimmen.

## Offene Punkte

- **Echte Lautaufnahmen**: Die Sprachausgabe spricht Silben und Wörter richtig. Einzelne Konsonanten spricht sie aber mit dem Buchstabennamen („Em“ statt „mmm“). Für die Lautiermethode sollten ca. 35 kurze Aufnahmen (je ca. 1 Sekunde) ergänzt werden.
- Die Inseln sind derzeit in der App eingebaut. Ein späterer Schritt ist die Aktualisierung über `content/`, wie bei den Wochenthemen.

## Lernstandsheft „Das kann ich schon“ ✅

- Erreichbar über 📒 oben rechts auf der Buchstabenkarte und über eine Karte auf jeder Insel.
- Übersicht: alle Buchstaben als Kacheln – grau = noch nicht begonnen, gelb = in Arbeit,
  grün = alle Stationen geschafft; 😊 wenn sich das Kind überall „Kann ich!“ gibt.
- Pro Buchstabe: ein Ich-kann-Satz je Station (zum Vorlesen antippen), daneben die Sterne
  aus der App und drei Smileys zur Selbsteinschätzung (😟 noch nicht · 😐 fast · 😊 kann ich).
  Die Einschätzung kann sich jederzeit ändern und zählt nicht als Sterne
  (`ProgressType.letterSelfCheck`).
- „Lernstand teilen“ erzeugt eine Textübersicht für Eltern und Lehrkraft.
- Eigene Texte und Gestaltung, nichts aus Schulbüchern übernommen.
