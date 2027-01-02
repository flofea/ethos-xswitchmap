<img src="docs/icon.svg" width="96" alt="Icon XSwitchMap">

# XSwitchMap

**Deine Schalter- und Funktionsübersicht**

**XSwitchMap** zeigt auf einem Bild deines Senders, welcher Schalter was macht. Für **FrSky Ethos**: X18 (480x320) und X20RS (800x480).

<p align="center"><img src="docs/x20rs-de.gif" width="640" alt="XSwitchMap: Schalter an einer X20RS werden bewegt, das Widget zeigt ihre Funktion"></p>

![Übersicht aller Schalter](docs/uebersicht-de.png)

![XSwitchMap auf der X18](docs/x18-de.png)

*Simulator-Screenshots mit einem Testmodell, der animierte Sender ist eine Fotomontage. Senderfotos: © FrSky. Die X18 zeigt nur, was das Widget selbst ausgelesen hat.*

## Funktionen

- **Liest das Modell aus:** Mischer, Raten, Flugphasen, logische Schalter und Timer
- **Live:** Der bewegte Schalter leuchtet auf dem Bild auf, darunter steht die Funktion jeder Stellung
- **Farben nach Funktion:** Motor, Flugphase, Mischer, Timer und eigene Texte, in Dunkel und Hell
- **Eigene Texte:** Name, Text je Stellung und Notiz, direkt am Sender eingegeben
- **Eigenes Foto:** Bild deines Senders einsetzen und die Schalter darauf antippen
- Zweite Seite für Potis, Schieber und Funktionstasten, Deutsch und Englisch

| Quelle | Automatisch lesbar |
|---|---|
| Logische Schalter, Timer | ab Ethos 26.1 |
| Mischer, Flugphasen | ab Ethos 26.2.2 |
| Spezialfunktionen, Variablen | nein, dafür hat Ethos keine Lua-Schnittstelle |

**Stand: Vorabversion.** Im X18- und X20RS-Simulator mit Ethos 26.2.2 getestet, noch nicht auf einem echten Sender.

> **Sicherheit:** „Nichts erkannt“ heißt nicht, dass ein Schalter frei ist. Das Widget ist eine Gedächtnisstütze und ersetzt keine Prüfung des Modells vor dem Flug.

## Installation

1. Unter [Releases](https://github.com/flofea/ethos-xswitchmap/releases) die Datei `xswitchmap-<version>-de.zip` herunterladen.
2. FrSky Suite → Lua library → **Install from local .zip**.
3. Sender neu starten, eine Seite mit „Vollbild randlos“ anlegen und **XSwitchMap** wählen.
4. Einen Schalter bewegen und mit **Bearbeiten** benennen.

Beschriftungen, Fotos und Punkte liegen in `LOGS:/xswitchmap/` und bleiben bei Updates erhalten.

## Anleitung

- [Anzeige](docs/anzeige.md): Felder, Symbole und was das Widget ausliest
- [Beschriften](docs/beschriften.md): eigene Namen, Texte und Notizen
- [Foto und Punkte](docs/foto.md): eigenes Senderfoto, Punkte setzen, Speicherort

## Entwickeln

Basiert auf dem [Ethos Lua VS Code template](https://github.com/FrSkyRC/ethos-lua-vscode-template). Die Werkzeuge sind in [DEVELOPMENT.md](DEVELOPMENT.md) erklärt (Englisch).

1. Diesen Ordner in VS Code öffnen und die empfohlenen Erweiterungen installieren.
2. **Ethos: Set Simulator** → Sender wählen.
3. Run and Debug → **Deploy & Launch [SIM]**.

Der Code liegt in `src/xswitchmap/`, die Texte in `i18n/`. Ein Tag wie `release/27.1.0` baut und veröffentlicht die Zip-Dateien.

## Lizenz

Die Kennungen sind aus der Schrift [Saira Condensed](https://fonts.google.com/specimen/Saira+Condensed) gezeichnet (SIL Open Font License). Das Widget (`src/`, `i18n/`, `docs/`) hat derzeit keine Open-Source-Lizenz. Senderfotos in `docs/`: © FrSky. FrSky, X18 und X20RS sind Namen von FrSky, dies ist kein offizielles FrSky-Projekt. Die Werkzeuge zum Bauen und Übertragen (`.vscode/`, `bin/`, `.github/`) stammen aus dem oben verlinkten FrSky-Template.
