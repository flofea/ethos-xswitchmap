# Anzeige

[← Zur README](../README.md#deutsch) · [Beschriften](beschriften.md) · [Foto und Punkte](foto.md)

*Alle Bilder stammen aus dem Simulator und zeigen ein Testmodell.*

## Übersicht

![Übersicht mit eigenen Texten](uebersicht-de.png)

| Bereich | Bedeutung |
|---|---|
| **Oben links** | Name des Modells |
| **Oben rechts** | Zahl der Bedienelemente ohne Eintrag, beide Seiten zusammen |
| **Karten links und rechts** | Ein Schalter je Karte: Kennung, Name, aktuelle Stellung |
| **Bild** | Punkte zeigen, wo die Schalter sitzen. Der gewählte ist größer und mit seiner Karte verbunden |
| **Feld unter dem Bild** | Alle Stellungen des gewählten Schalters, die aktuelle ist orange |

Gewählt wird ein Schalter, indem du ihn bewegst oder seine Karte antippst.

### Symbole

| Symbol | Bedeutung |
|---|---|
| Dreieck nach oben, Strich, Dreieck nach unten | Stellung oben, Mitte, unten |
| Kästchen unter der Kennung | Zahl der Stellungen, das gefüllte ist die aktuelle |
| Balken unter der Kennung | Wert eines Potis oder Schiebers |
| Punkt orange | Es gibt einen Eintrag |
| Punkt grau | Nichts erkannt und nicht beschriftet |

SF, SH, SI und SJ gelten als Schalter mit zwei Stellungen. Hat deiner drei, erkennt das Widget das, sobald er einmal in der Mitte steht.

## Geber

![Seite Geber](geber-de.png)

Die Taste **Geber** zeigt die zweite Seite:

| Kennung | Bedienelement |
|---|---|
| LS, RS | Schieber links und rechts |
| S1, S2, S3 | Potis, S3 nur auf der X20RS |
| F1 bis F6 | Funktionstasten |

Bewegst du ein Bedienelement der anderen Seite, wechselt das Widget von selbst dorthin.

## Was automatisch ausgelesen wird

![Übersicht nur mit automatischen Texten](automatisch-de.png)

| Anzeige | Bedeutung |
|---|---|
| `Ailerons 75 %` | In dieser Stellung gilt für den Mischer „Ailerons“ die Rate 75 % |
| `Motor Eingang -100 %` | Der Schalter ist Eingang des Mischers „Motor“ und liefert hier -100 % |
| `Butterfly an` | Der Mischer „Butterfly“ ist in dieser Stellung aktiv |
| `Thermik aktiv` | Diese Stellung schaltet die Flugphase „Thermik“ |
| `Motor frei > Motor` | Die Stellung gehört zum logischen Schalter „Motor frei“, und der steuert „Motor“ |
| `Motorzeit Start` | Die Stellung startet den Timer „Motorzeit“, ebenso Stopp und Reset |
| `-` | Für diese Stellung wurde nichts gefunden |

Steuert ein Schalter nur eine Sache, lässt das Widget deren Namen in der zweiten Zeile meist weg, weil er schon darüber steht.

> „Eingang -100 %“ ist der Wert des Schalters, nicht der Ausschlag am Servo. Gewicht, Kurve und Offset des Mischers kommen erst danach.

### Was fehlt

| Quelle | Lesbar |
|---|---|
| Logische Schalter, Timer | ab Ethos 26.1 |
| Mischer, Flugphasen | ab Ethos 26.2.2 |
| Spezialfunktionen, zum Beispiel Ansagen und Logs | nein |
| Variablen | nein |

> **„Nichts erkannt“ heißt nicht „frei“.** Der Schalter kann trotzdem eine Ansage oder eine Variable auslösen. Solche Belegungen trägst du [von Hand](beschriften.md) ein.

Mit einer älteren Version als 26.2.2 steht oben rechts „Mischer erst ab Ethos 26.2.2 lesbar“ und auf leeren Karten „nicht lesbar“.

### Wann wird neu gelesen?

- beim Laden des Modells
- wenn du aus einem Menü zurückkommst, in dem du länger als 2 Sekunden warst
- über das Menü des Widgets: **Modell neu einlesen**

![Menü des Widgets](menue-de.png)

Das Menü öffnest du mit zweimal ENTER.

## Größe

Am besten passt „Vollbild randlos“. „Vollbild“ geht auch, auf der X18 wird es dann eng. In kleineren Feldern erscheint „Schalterplan: Vollbild wählen“.
