# Schalterplan

Ein Widget für **FrSky Ethos**, das zeigt, was im aktuellen Modell auf welchem Schalter liegt, auf einem Bild des Senders. Für die X18 (480x320) und die X20RS (800x480).

*English: a widget that shows the switch assignments of the current model on a picture of your radio. Install the `-en.zip` from the releases.*

![Schalterplan auf der X20RS](bilder/x20rs.png)

## Was es kann

- Liest Mischer, Flugphasen, logische Schalter und Timer automatisch aus
- Schalter bewegen: Er leuchtet auf dem Bild auf, darunter stehen alle Stellungen
- Name, Text je Stellung und Notiz direkt am Sender eingeben
- Eigenes Foto des Senders mit frei setzbaren Punkten

| Quelle | Automatisch lesbar |
| --- | --- |
| Mischer, Flugphasen | ab Ethos 26.2.2 |
| Logische Schalter, Timer | ab Ethos 26.1 |
| Spezialfunktionen, Variablen | nein, dafür gibt es keine Lua-Schnittstelle |

„Nichts erkannt“ heißt deshalb nicht, dass ein Schalter frei ist. Das Widget ist eine Gedächtnisstütze und ersetzt keine Prüfung des Modells vor dem Flug.

**Stand:** im Ethos-Simulator 26.2.2 getestet (X18, X20RS), noch nicht auf einem echten Sender.

## Installieren

1. Unter **Releases** die Datei `schalter-<version>-de.zip` laden.
2. In der FrSky Suite: **Lua Library → Install from local .zip**.
3. Am Sender einen Screen im Vollbild ohne Rand anlegen und das Widget **Schalterplan** wählen.

## Eigenes Foto

1. Sender gerade von vorn fotografieren und auf höchstens 400 Pixel Breite verkleinern. Größere Bilder passen auf der X18 eventuell nicht in den Speicher.
2. Als `x18.jpg` oder `x20rs.jpg` (auch `.png`) nach `LOGS:/schalterplan/foto/` kopieren.
3. Zweimal ENTER drücken, **Punkte auf dem Foto setzen** wählen und die Schalter der Reihe nach antippen.

Beschriftungen, Fotos und Punkte liegen in `LOGS:/schalterplan/` und bleiben bei Updates erhalten. Gespeichert wird je Modellname.

![Schalter beschriften](bilder/bearbeiten.png)

## Mitentwickeln

Aufgebaut mit dem [Ethos Lua VS Code template](https://github.com/FrSkyRC/ethos-lua-vscode-template). Einrichtung, Deploy und Releases stehen in [ENTWICKLUNG.md](ENTWICKLUNG.md).

Kein offizielles FrSky-Projekt.

## Lizenz

[MIT](LICENSE) für das Widget. Die Projektwerkzeuge in `.vscode/`, `.github/` und `bin/` stammen aus dem Template von FrSky.
