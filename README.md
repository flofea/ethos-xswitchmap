<img src="docs/icon.svg" width="96" alt="Icon XSwitchMap"> 

# XSwitchMap: FrSky Ethos LUA Widget [[get it]](https://github.com/flofea/ethos-xswitchmap/releases)

**Your RC Switch Configuration Map**

**XSwitchMap** shows which switch does what, on a picture of your radio. For **FrSky Ethos** radios: X18 (480x320) and X20RS (800x480).

<p align="center"><img src="docs/x20rs-en.gif" width="640" alt="XSwitchMap: switches are moved on an X20RS, the widget shows their function"></p>

![Overview of all switches](docs/overview-en.png)

![XSwitchMap on the X18](docs/x18-en.png)

*Simulator screenshots with a test model, the animated radio is a photo montage. Radio photos: © FrSky. The X18 shows only what the widget read from the model.*

## Features

- **Reads the model:** mixes, rates, flight modes, logic switches and timers
- **Live view:** the switch you move lights up on the picture, with the function of each position below
- **Colors by function:** motor, flight mode, mix, timer and your own labels, in dark and light
- **Your own labels:** name, text for each position and a note, entered on the radio
- **Your own photo:** use a picture of your radio and tap the switches on it
- Second page for pots, sliders and function switches, English and German

| Source | Read automatically |
|---|---|
| Logic switches, timers | Ethos 26.1 or newer |
| Mixes, flight modes | Ethos 26.2.2 or newer |
| Special functions, variables | no, Ethos has no Lua interface for them |

**Status: preview version.** Tested in the X18 and X20RS simulators with Ethos 26.2.2, not yet on a real radio.

> **Safety:** "nothing found" does not mean that a switch is unused. The widget is a memory aid and does not replace checking your model before a flight.

## Install

1. Download the zip for your language from [Releases](https://github.com/flofea/ethos-xswitchmap/releases): `xswitchmap-<version>-en.zip` or `-de.zip`.
2. FrSky Suite → Lua library → **Install from local .zip**.
3. Restart the radio, add a screen with the layout "Full screen borderless" and choose **XSwitchMap**.
4. Move a switch, then tap **Edit** to give it a name.

Labels, photos and points are saved in `LOGS:/xswitchmap/` and are kept when you update the widget.

## Documentation

The detailed manual is in German for now: [display](docs/anzeige.md), [labels](docs/beschriften.md), [photo and points](docs/foto.md).

## Develop

Based on the [Ethos Lua VS Code template](https://github.com/FrSkyRC/ethos-lua-vscode-template). The tools are explained in [DEVELOPMENT.md](DEVELOPMENT.md).

1. Open this folder in VS Code and install the recommended extensions.
2. **Ethos: Set Simulator** → choose your radio.
3. Run and Debug → **Deploy & Launch [SIM]**.

The code is in `src/xswitchmap/`, the texts are in `i18n/`. A tag such as `release/27.1.0` builds and publishes the zips.

## License

The letters are drawn from the [Saira Condensed](https://fonts.google.com/specimen/Saira+Condensed) typeface (SIL Open Font License). Photos shown in `docs/` (photos: © FrSky). FrSky, X18 and X20RS are names of FrSky; this is not an official FrSky project. The build and deploy tooling (`.vscode/`, `bin/`, `.github/`) comes from the FrSky template linked above.
