# 0.3.0-rc1

Preview version. Tested in the simulator only (X18 and X20RS, Ethos 26.2.2), not yet on a real radio. Feedback is welcome under Issues.

- Reads mixes, flight modes, logic switches and timers (mixes and flight modes need Ethos 26.2.2)
- Name, text for each position and a note, entered on the radio
- Your own photo of the radio with points you place yourself
- For X18 (480x320) and X20RS (800x480), English and German

"Nothing found" does not mean that a switch is unused: special functions and variables cannot be read. Always check your model before a flight.

**Deutsch:** Vorabversion, bisher nur im Simulator getestet, noch nicht auf einem echten Sender. „Nichts erkannt“ heißt nicht, dass ein Schalter frei ist: Spezialfunktionen und Variablen sind nicht lesbar. Prüf dein Modell immer vor dem Flug.

***

# 0.3.0

Erste Veröffentlichung / first release.

- Liest Mischer, Flugphasen, logische Schalter und Timer aus (Mischer und Flugphasen ab Ethos 26.2.2)
- Name, Text je Stellung und Notiz direkt im Widget eingeben
- Eigenes Foto des Senders mit frei setzbaren Punkten
- Für X18 (480x320) und X20RS (800x480), Deutsch und Englisch
- Eigene Daten liegen in `LOGS:/schalterplan/` und überstehen Updates

***

<!--
How this file is used: the release workflow takes the section whose heading
is exactly "# <version>" (the tag without its release/ or snapshot/ prefix)
and uses it as the GitHub release notes and the ethos_lua_manifest.json
release notes shown in FrSky Suite. Add the new section at the top BEFORE
pushing the tag. "***" ends a section.
-->
