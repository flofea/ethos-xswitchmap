<div align="center">

<img src="bilder/titel_x20rs.png" alt="FrSky X20RS, auf dem Display läuft das Widget Schalterplan" width="640">

# Schalterplan

**Welcher Schalter macht was? Das Widget für FrSky Ethos zeigt es auf dem Bild deines Senders.**

[![CI](https://github.com/flofea/ethos-xswitchmap/actions/workflows/ci.yml/badge.svg)](https://github.com/flofea/ethos-xswitchmap/actions/workflows/ci.yml)
[![Lizenz: MIT](https://img.shields.io/badge/Lizenz-MIT-blue.svg)](LICENSE)
![Ethos ab 26.1](https://img.shields.io/badge/Ethos-ab%2026.1-7ab800.svg)

</div>

Schalter bewegen, und er leuchtet auf dem Bild auf. Darunter steht, was er in jeder Stellung tut. Das Widget liest die Belegung aus dem Modell, eigene Namen ergänzt du direkt am Sender.

*English: a widget that shows the switch assignments of the current model on a picture of your radio. German and English versions are built from the same source.*

## So sieht es aus

| Übersicht | Beschriften |
| --- | --- |
| ![Alle Schalter mit Name und aktueller Stellung](bilder/widget_x20rs.png) | ![Eingabe von Name, Stellungen und Notiz](bilder/bearbeiten.png) |

Auf der X18, hier auf Englisch und mit der mitgelieferten Zeichnung statt eines Fotos:

![Schalterplan auf der X18](bilder/x18_en.png)

Alle Bilder zeigen ein Testmodell im Ethos-Simulator. Im Titelbild ist der Screenshot in das Foto eingesetzt.

## Was es kann

- **Automatisch auslesen:** Mischer, Raten, Flugphasen, logische Schalter und Timer
- **Live anzeigen:** Der bewegte Schalter und seine aktuelle Stellung sind markiert
- **Selbst beschriften:** Name, Text je Stellung und Notiz, gespeichert je Modellname
- **Eigenes Foto:** Bild deines Senders einsetzen und die Schalter darauf antippen
- **Potis, Schieber und Funktionstasten** auf einer zweiten Seite

## Voraussetzungen

| Sender | Display | Stand |
| --- | --- | --- |
| X20RS | 800x480 | im Simulator getestet |
| X18 | 480x320 | im Simulator getestet |

| Quelle | Automatisch lesbar |
| --- | --- |
| Logische Schalter, Timer | ab Ethos 26.1 |
| Mischer, Flugphasen | ab Ethos 26.2.2 |
| Spezialfunktionen, Variablen | nein, dafür gibt es keine Lua-Schnittstelle |

> [!IMPORTANT]
> „Nichts erkannt“ heißt nicht, dass ein Schalter frei ist. Das Widget ist eine Gedächtnisstütze und ersetzt keine Prüfung des Modells vor dem Flug. Auf einem echten Sender ist es noch nicht getestet.

## Installieren

1. Unter [Releases](https://github.com/flofea/ethos-xswitchmap/releases) die Datei `schalter-<version>-de.zip` laden. Solange dort noch nichts liegt, baust du sie mit `python bin/package/build_package.py --lang de` selbst.
2. In der FrSky Suite: **Lua Library → Install from local .zip**.
3. Am Sender einen Screen im Vollbild ohne Rand anlegen und das Widget **Schalterplan** wählen.

## Eigenes Foto einsetzen

Mitgeliefert wird eine neutrale Zeichnung. So kommt dein Sender aufs Display:

1. Sender gerade von vorn fotografieren und auf höchstens 400 Pixel Breite verkleinern. Größere Bilder passen auf der X18 eventuell nicht in den Speicher.
2. Als `x18.jpg` oder `x20rs.jpg` (auch `.png`) nach `LOGS:/schalterplan/foto/` kopieren.
3. Zweimal ENTER drücken, **Punkte auf dem Foto setzen** wählen und die Schalter der Reihe nach antippen.

Beschriftungen, Fotos und Punkte liegen in `LOGS:/schalterplan/` und bleiben bei Updates erhalten.

## Mitentwickeln

Das Projekt nutzt das [Ethos Lua VS Code template](https://github.com/FrSkyRC/ethos-lua-vscode-template). Einrichtung, Deploy und Releases stehen in [ENTWICKLUNG.md](ENTWICKLUNG.md).

## Lizenz

[MIT](LICENSE) für das Widget. Ausgenommen sind das Senderfoto in `bilder/` (Foto: flofea) und die Projektwerkzeuge aus dem FrSky-Template (`.vscode/`, `.github/`, `bin/`).

Kein offizielles FrSky-Projekt. FrSky und Ethos sind Marken ihrer Inhaber.
