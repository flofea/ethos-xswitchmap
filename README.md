<div align="center">

<img src="images/hero_x20rs.png" alt="FrSky X20RS with the Switch plan widget on its display" width="640">

# Switch plan

**Which switch does what? This FrSky Ethos widget shows it on a picture of your radio.**

[![CI](https://github.com/flofea/ethos-xswitchmap/actions/workflows/ci.yml/badge.svg)](https://github.com/flofea/ethos-xswitchmap/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
![Ethos 26.1 or newer](https://img.shields.io/badge/Ethos-26.1%2B-7ab800.svg)

</div>

Move a switch and it lights up on the picture. Below it you see what each position does. The widget reads the assignments from the model, and you can add your own names right on the radio.

The widget is available in English and German (where it is called "Schalterplan").

## Screenshots

| Overview | Labelling a switch |
| --- | --- |
| ![All switches with name and current position](images/widget_x20rs.png) | ![Entering a name, position texts and a note](images/edit_x20rs.png) |

On the X18, showing only what the widget read from the model:

![Switch plan on the X18](images/widget_x18.png)

All screenshots show a test model in the Ethos simulator. In the title picture, the screenshot was placed into the photo.

## Features

- **Reads the model:** mixes, rates, flight modes, logic switches and timers
- **Live view:** highlights the switch you moved and its current position
- **Your own labels:** a name, a text for each position and a note, saved per model name
- **Your own photo:** use a picture of your radio and tap the switches on it
- **Pots, sliders and function switches** on a second page

## Compatibility

| Radio | Display | Status |
| --- | --- | --- |
| X20RS | 800x480 | tested in the simulator |
| X18 | 480x320 | tested in the simulator |

| Source | Read automatically |
| --- | --- |
| Logic switches, timers | Ethos 26.1 or newer |
| Mixes, flight modes | Ethos 26.2.2 or newer |
| Special functions, variables | no, Ethos has no Lua interface for them |

> [!IMPORTANT]
> "Nothing found" does not mean that a switch is unused. The widget is a memory aid and does not replace checking your model before a flight. It has not been tested on a real radio yet.

## Installation

1. Download `schalter-<version>-en.zip` from [Releases](https://github.com/flofea/ethos-xswitchmap/releases). Until the first release is out, build it yourself with `python bin/package/build_package.py --lang en`.
2. In FrSky Suite, choose **Lua Library → Install from local .zip**.
3. On the radio, add a borderless full-screen page and select the **Switch plan** widget.

## Using your own photo

The widget comes with a neutral drawing. To see your own radio instead:

1. Take a photo straight from the front and scale it down to 400 pixels wide or less. Larger images may not fit into the X18's memory.
2. Copy it to `LOGS:/schalterplan/foto/` as `x18.jpg` or `x20rs.jpg` (`.png` works too).
3. Press ENTER twice, choose **Place points on the photo** and tap the switches one after the other.

Labels, photos and points are stored in `LOGS:/schalterplan/` and are kept when you update the widget.

## Development

This project uses the [Ethos Lua VS Code template](https://github.com/FrSkyRC/ethos-lua-vscode-template). Setup, deployment and releases are described in [DEVELOPMENT.md](DEVELOPMENT.md).

## License

[MIT](LICENSE) for the widget. This does not cover the radio photos in `images/` (photos: flofea) or the project tooling from the FrSky template (`.vscode/`, `.github/`, `bin/`).

This is not an official FrSky project. FrSky and Ethos are trademarks of their respective owners.
