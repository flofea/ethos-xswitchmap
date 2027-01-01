# Anzeige

[← Zur README](../README.de.md) · [Beschriften](beschriften.md) · [Foto und Punkte](foto.md)

*Alle Bilder stammen aus dem Simulator und zeigen ein Testmodell.*

## Übersicht

![Übersicht mit eigenen Texten](uebersicht-de.png)

| Bereich | Bedeutung |
|---|---|
| **Links und rechts** | Alle Schalter mit Name und aktueller Stellung |
| **Bild** | Punkte zeigen, wo die Schalter sitzen. Der gewählte hat einen Ring und ist mit seiner Zeile verbunden |
| **Farbfläche unten links** | Der gewählte Schalter |
| **Unten Mitte** | Alle seine Stellungen, die aktuelle ist hervorgehoben |
| **Zeile darunter** | Deine Notiz. Ohne Notiz: Zahl der Bedienelemente ohne Eintrag, beide Seiten zusammen |
| **Unten rechts** | Tasten für die andere Seite und zum Bearbeiten |

Gewählt wird ein Schalter, indem du ihn bewegst oder seine Zeile antippst. Ist noch keiner gewählt, steht unten der Modellname.

### Farben

| Farbe | Bedeutung |
|---|---|
| Orange | Motor |
| Blau | Flugphase |
| Grün | Mischer |
| Lila | Timer, logischer Schalter ohne weitere Verwendung |
| Rosa | Nur von dir beschriftet, automatisch nichts erkannt |
| Grau | Nichts erkannt und nicht beschriftet |

Als Motor zählt der Gas-Mischer und jeder Mischer mit `motor`, `throttle`, `gas`, `impeller` oder `engine` im Namen. Hat ein Schalter mehrere Aufgaben, gilt die oberste passende Farbe der Tabelle.

Dunkel oder hell richtet sich nach dem Ethos-Design.

### Symbole

| Symbol | Bedeutung |
|---|---|
| Dreieck nach oben, Strich, Dreieck nach unten | Stellung oben, Mitte, unten |
| Balken | Wert eines Potis oder Schiebers, die Mitte ist 0 % |

Passt ein Text nicht, wird er kleiner, umgebrochen oder mit `...` gekürzt. Angeschnittene Zahlen lässt das Widget ganz weg.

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
| `Thermik` oder `aktiv` | Diese Stellung schaltet eine Flugphase |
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

Mit einer älteren Version als 26.2.2 steht unten „Mischer erst ab Ethos 26.2.2 lesbar“. Schalter ohne Eintrag bleiben dann leer. Auch das heißt nicht „frei“.

### Wann wird neu gelesen?

- beim Laden des Modells
- wenn du aus einem Menü zurückkommst, in dem du länger als 2 Sekunden warst
- über das Menü des Widgets: **Modell neu einlesen**

![Menü des Widgets](menue-de.png)

Das Menü öffnest du mit zweimal ENTER.

## Größe

Am besten passt „Vollbild randlos“. „Vollbild“ geht auch, auf der X18 wird es dann eng. In kleineren Feldern erscheint „Schalterplan: Vollbild wählen“.
