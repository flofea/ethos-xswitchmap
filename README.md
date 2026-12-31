# ethos-xswitchmap

**Switch plan** shows which switch does what, on a picture of your radio. For **FrSky Ethos** radios: X18 (480x320) and X20RS (800x480).

*Deutsche Anleitung [weiter unten](#deutsch).*

<p align="center"><img src="docs/x20rs-en.webp" width="640" alt="Switch plan on an X20RS"></p>

![Overview of all switches](docs/overview-en.png)

![Switch plan on the X18](docs/x18-en.png)

*Simulator screenshots with a test model, the radio is a photo montage. The X18 shows only what the widget read from the model.*

## Features

- **Reads the model:** mixes, rates, flight modes, logic switches and timers
- **Live view:** the switch you move lights up on the picture, with the function of each position below
- **Your own labels:** name, text for each position and a note, entered on the radio
- **Your own photo:** use a picture of your radio and tap the switches on it
- Second page for pots, sliders and function switches, English and German

| Source | Read automatically |
|---|---|
| Logic switches, timers | Ethos 26.1 or newer |
| Mixes, flight modes | Ethos 26.2.2 or newer |
| Special functions, variables | no, Ethos has no Lua interface for them |

**Status: in development, no release yet.** Tested in the X18 and X20RS simulators with Ethos 26.2.2, not yet on a real radio.

> **Safety:** "nothing found" does not mean that a switch is unused. The widget is a memory aid and does not replace checking your model before a flight.

## Install

1. There is no ready-made package yet. Build the zips with `python3 bin/package/build_package.py --all-langs`, they end up in `dist/`.
2. FrSky Suite → Lua library → **Install from local .zip**.
3. Restart the radio, add a screen with the layout "Full screen borderless" and choose **Switch plan**.
4. Move a switch, then tap **Edit** to give it a name.

Labels, photos and points are saved in `LOGS:/schalterplan/` and are kept when you update the widget.

## Documentation

The detailed manual is in German for now: [display](docs/anzeige.md), [labels](docs/beschriften.md), [photo and points](docs/foto.md).

## Develop

Based on the [Ethos Lua VS Code template](https://github.com/FrSkyRC/ethos-lua-vscode-template). The tools are explained in [DEVELOPMENT.md](DEVELOPMENT.md).

1. Open this folder in VS Code and install the recommended extensions.
2. **Ethos: Set Simulator** → choose your radio.
3. Run and Debug → **Deploy & Launch [SIM]**.

The code is in `src/schalter/`, the texts are in `i18n/`. A tag such as `release/1.0.0` builds and publishes the zips.

---

## Deutsch

**Schalterplan** zeigt auf einem Bild deines Senders, welcher Schalter was macht. Für die X18 (480x320) und die X20RS (800x480).

<p align="center"><img src="docs/x20rs-de.webp" width="640" alt="Schalterplan auf einer X20RS"></p>

![Übersicht aller Schalter](docs/uebersicht-de.png)

![Schalterplan auf der X18](docs/x18-de.png)

*Simulator-Screenshots mit einem Testmodell, der Sender ist eine Fotomontage. Die X18 zeigt nur, was das Widget selbst ausgelesen hat.*

- **Liest das Modell aus:** Mischer, Raten, Flugphasen, logische Schalter und Timer
- **Live:** Der bewegte Schalter leuchtet auf dem Bild auf, darunter steht die Funktion jeder Stellung
- **Eigene Texte:** Name, Text je Stellung und Notiz, direkt am Sender eingegeben
- **Eigenes Foto:** Bild deines Senders einsetzen und die Schalter darauf antippen
- Zweite Seite für Potis, Schieber und Funktionstasten, Deutsch und Englisch

| Quelle | Automatisch lesbar |
|---|---|
| Logische Schalter, Timer | ab Ethos 26.1 |
| Mischer, Flugphasen | ab Ethos 26.2.2 |
| Spezialfunktionen, Variablen | nein, dafür hat Ethos keine Lua-Schnittstelle |

**Stand: in Entwicklung, noch kein Release.** Im X18- und X20RS-Simulator mit Ethos 26.2.2 getestet, noch nicht auf einem echten Sender.

> **Sicherheit:** „Nichts erkannt“ heißt nicht, dass ein Schalter frei ist. Das Widget ist eine Gedächtnisstütze und ersetzt keine Prüfung des Modells vor dem Flug.

**Anleitung**

- [Anzeige](docs/anzeige.md): Felder, Symbole und was das Widget ausliest
- [Beschriften](docs/beschriften.md): eigene Namen, Texte und Notizen
- [Foto und Punkte](docs/foto.md): eigenes Senderfoto, Punkte setzen, Speicherort

**Installation**

1. Ein fertiges Paket gibt es noch nicht. `python3 bin/package/build_package.py --lang de` baut die Zip-Datei im Ordner `dist/`.
2. FrSky Suite → Lua library → **Install from local .zip**.
3. Sender neu starten, eine Seite mit „Vollbild randlos“ anlegen und **Schalterplan** wählen.
4. Einen Schalter bewegen und mit **Bearbeiten** benennen.

Beschriftungen, Fotos und Punkte liegen in `LOGS:/schalterplan/` und bleiben bei Updates erhalten.

## License

The widget (`src/`, `i18n/`, `docs/`) is released under the [MIT License](LICENSE), except for the radio photos shown in `docs/` (photos: flofea). FrSky, X18 and X20RS are names of FrSky; this is not an official FrSky project. The build and deploy tooling (`.vscode/`, `bin/`, `.github/`) comes from the FrSky template linked above.
