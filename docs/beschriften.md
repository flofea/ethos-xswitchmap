# Beschriften

[← Zur README](../README.de.md) · [Anzeige](anzeige.md) · [Foto und Punkte](foto.md)

Eigene Texte haben immer Vorrang vor den automatischen.

## So geht es

1. Schalter bewegen oder seine Zeile antippen.
2. **Bearbeiten** oder die Stellungen unter dem Bild antippen.
3. Texte eingeben und mit **Fertig** zurück.

![Schalter beschriften](beschriften-de.png)

| Feld | Bedeutung |
|---|---|
| **Name** | Bezeichnung des Schalters, zum Beispiel „Motor“ |
| **Oben, Mitte, Unten** | Was in dieser Stellung passiert. „Mitte“ fehlt bei Schaltern mit zwei Stellungen |
| **Aus, Ein** | Dasselbe bei den Funktionstasten F1 bis F6 |
| **Notiz** | Zusatz in der Zeile unter den Stellungen, zum Beispiel „Nur aktiv, wenn SH unten steht“ |

Potis und Schieber haben nur Name und Notiz. Unter den Bezeichnungen links steht klein, was das Widget selbst erkannt hat. Die aktuelle Stellung ist farbig.

**Leeres Feld = automatischer Text.** Willst du einen eigenen Text loswerden, lösche ihn einfach.

> Eigene Texte ändern sich nicht mit, wenn du das Modell umbaust. Prüf sie nach jeder Änderung an den Mischern.

## Wo liegen die Texte?

Pro Modell gibt es eine Datei: `LOGS:/schalterplan/modelle/<Modellname>.lua`

- Gespeichert wird sofort nach jeder Eingabe.
- Zeichen außer Buchstaben ohne Umlaut, Ziffern, `-` und `_` werden im Dateinamen durch `_` ersetzt.
- **Modell umbenannt?** Dann beginnt eine neue Datei. Benenne die alte passend um, wenn du die Texte behalten willst.
- **Zweiter Sender?** Kopiere die Datei dorthin, das Modell muss gleich heißen.
- **Von vorn anfangen?** Lösche die Datei.

> Haben zwei Modelle denselben Namen, teilen sie sich die Texte.

Versionen vor 0.3.0 speicherten in `scripts/schalter/modelle/`. Diese Dateien liest das Widget weiter, solange es am neuen Ort noch keine gibt.

> **Vor dem Update von einer älteren Version:** Sichere `scripts/schalter/modelle/`. Beim Übertragen aus VS Code werden fremde Dateien in diesem Ordner gelöscht.
