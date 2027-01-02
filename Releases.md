# 27.1.0-RC1

First release candidate of **XSwitchMap**. Tested in the simulator only, not yet on a real radio.

- Shows on a picture of the radio what each switch does, for X18 (480x320) and X20RS (800x480), English and German
- Reads mixes, flight modes, logic switches and timers (mixes and flight modes need Ethos 26.2.2)
- Your own name, text for each position and note, entered on the radio
- Your own photo, with points you place by tapping and fine-tune with arrows

No functional changes since 27.1.0-dev7. The release workflow and the manual were corrected.

**Updating from 0.5.0-rc1 or older (name "Switch plan"):** the folders have new names. Delete `SCRIPTS:/schalter/`, otherwise both versions register the same widget. To keep your labels, photos and points, rename `LOGS:/schalterplan/` to `LOGS:/xswitchmap/`.

"Nothing found" does not mean that a switch is unused: special functions and variables cannot be read. Always check your model before a flight.

**Deutsch:** Erster Release Candidate, bisher nur im Simulator getestet, noch nicht auf einem echten Sender. Keine Funktionsänderungen seit 27.1.0-dev7. Beim Umstieg von 0.5.0-rc1 oder älter („Schalterplan“): `SCRIPTS:/schalter/` löschen und `LOGS:/schalterplan/` in `LOGS:/xswitchmap/` umbenennen, dann bleiben Texte, Fotos und Punkte erhalten. „Nichts erkannt“ heißt nicht, dass ein Schalter frei ist: Prüf dein Modell immer vor dem Flug.

***

# 27.1.0-dev7

Development snapshot of **XSwitchMap**.

- Fixed release publishing so existing GitHub releases are updated with the generated language ZIPs instead of failing on duplicate release creation.
- No functional changes to switch mapping behavior introduced in this snapshot.

***

# 27.1.0-dev6

Development snapshot of **XSwitchMap**.

- Fixed automated package building for the repository's flat `src/` layout.
- No functional changes to switch mapping behavior introduced in this snapshot.

***

# 27.1.0-dev5

Development snapshot of **XSwitchMap**.

- Release snapshot includes the matching release notes required by the automated ZIP packaging workflow.
- No functional changes to switch mapping behavior introduced in this snapshot.

***

# 27.1.0-dev4

Development snapshot of **XSwitchMap**.

- Includes the release-note extraction fix required for automated ZIP packaging.
- No functional changes to switch mapping behavior introduced in this snapshot.

***

# 27.1.0-dev3

Development snapshot of **XSwitchMap**.

- Corrected the release metadata so the automated workflow can extract the notes for this snapshot.
- No functional changes to switch mapping behavior introduced in this snapshot.

***

# 27.1.0-dev2

Development snapshot of **XSwitchMap**.

- Removed the repository's MIT license file; no explicit open-source license is currently provided.
- No functional changes to switch mapping behavior introduced in this snapshot.

***

# 27.1.0-dev1

Development snapshot of the current project state. Intended for evaluation and testing; this is not a stable release.

**Deutsch:** Entwicklungssnapshot des aktuellen Projektstands. Zum Ausprobieren und Testen gedacht; dies ist keine stabile Version.

***

# 0.5.0-rc1

Preview version. Tested in the simulator only (X18 and X20RS with Ethos 26.2.2, X20RS with 26.2.1), not yet on a real radio.

- Placing points on the photo: all switches are shown left and right of the picture, pick any of them by tapping it or by moving the switch
- Switches without a point are dimmed
- Arrows move a point in small steps
- Larger photo while placing points
- Ethos before 26.2.2: switches without an entry stay blank instead of showing "not readable". Blank does not mean unused.

Your labels, photos and points are kept.

**Deutsch:** Vorabversion, bisher nur im Simulator getestet. Beim Punktesetzen stehen jetzt alle Schalter links und rechts neben dem Foto: antippen oder bewegen wählt aus, Pfeile schieben den Punkt fein. Vor Ethos 26.2.2 bleiben Schalter ohne Eintrag leer statt „nicht lesbar“; leer heißt nicht „frei“. Deine Texte, Fotos und Punkte bleiben erhalten.

***

# 0.4.0-rc1

Preview version with a new design. Tested in the simulator only (X18 and X20RS with Ethos 26.2.2, X20RS with 26.2.1), not yet on a real radio.

- Larger picture of the radio, labels on both sides, the selected switch with all its positions below
- Colors by function: motor, flight mode, mix, timer, own label
- Dark and light colors
- Long texts get smaller or wrap instead of being cut off

Your labels, photos and points are kept. For a sharp picture, resize your own photo to 340 pixels wide (X20RS) or 200 pixels (X18).

"Nothing found" does not mean that a switch is unused. Always check your model before a flight.

**Deutsch:** Vorabversion mit neuem Design, bisher nur im Simulator getestet. Größeres Bild, alle Stellungen des gewählten Schalters unten, Farben nach Funktion, Dunkel und Hell. Deine Texte, Fotos und Punkte bleiben erhalten. „Nichts erkannt“ heißt nicht, dass ein Schalter frei ist: Prüf dein Modell immer vor dem Flug.

***

# 0.3.0-rc1

Preview version. Tested in the simulator only (X18 and X20RS, Ethos 26.2.2), not yet on a real radio. Feedback is welcome under Issues.

- Reads mixes, flight modes, logic switches and timers (mixes and flight modes need Ethos 26.2.2)
- Name, text for each position and a note, entered on the radio
- Your own photo of the radio with points you place yourself
- For X18 (480x320) and X20RS (800x480), English and German

"Nothing found" does not mean that a switch is unused: special functions and variables cannot be read. Always check your model before a flight.

**Deutsch:** Vorabversion, bisher nur im Simulator getestet, noch nicht auf einem echten Sender. „Nichts erkannt“ heißt nicht, dass ein Schalter frei ist: Spezialfunktionen und Variablen sind nicht lesbar. Prüf dein Modell immer vor dem Flug.

***

<!--
How this file is used: the release workflow takes the section whose heading
is exactly "# <version>" (the tag without its release/ or snapshot/ prefix)
and uses it as the GitHub release notes and the ethos_lua_manifest.json
release notes shown in FrSky Suite. Add the new section at the top BEFORE
pushing the tag. "***" ends a section.
-->
