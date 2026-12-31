# Foto und Punkte

[← Zur README](../README.md#deutsch) · [Anzeige](anzeige.md) · [Beschriften](beschriften.md)

Mitgeliefert wird eine neutrale Zeichnung. Mit einem eigenen Foto siehst du deinen Sender.

## Foto vorbereiten

1. Sender gerade von vorn fotografieren, Schalter und Hebel gut sichtbar.
2. Eng zuschneiden und auf **höchstens 400 Pixel Breite** verkleinern.
3. Unter dem passenden Namen speichern.

| Sender | Dateiname | Anzeigegröße |
|---|---|---|
| X18, X18S, X18SE | `x18.jpg` oder `x18.png` | bis 180 x 149 Pixel |
| X20RS | `x20rs.jpg` oder `x20rs.png` | bis 314 x 254 Pixel |

- Die Anzeigegröße gilt für „Vollbild randlos“. Am schärfsten wird das Bild, wenn du es genau so hoch machst.
- PNG mit transparentem Hintergrund passt sich dem hellen und dunklen Design an.
- Ein Foto mit 800 Pixeln Breite war der X18 im Simulator zu groß für den Speicher, das Bild blieb leer.

## Foto auf den Sender kopieren

1. Sender per USB verbinden.
2. Datei nach `LOGS:/schalterplan/foto/` kopieren. Fehlt der Ordner, leg ihn an.
3. Sender neu starten.

Liegen JPG und PNG gleichzeitig dort, nimmt das Widget das JPG.

## Punkte setzen

![Punkte auf dem Foto setzen](punkte-de.png)

1. Zweimal ENTER drücken und **Punkte auf dem Foto setzen** wählen.
2. Oben steht, welcher Schalter dran ist. Tippe ihn auf dem Foto an.
3. **Weiter** geht zum nächsten Schalter. Sitzt der Punkt schon richtig, nur **Weiter** antippen.
4. **Fertig** beendet jederzeit, gesetzte Punkte sind schon gespeichert.

Danebengetippt? Einfach noch einmal tippen, bevor du auf **Weiter** gehst.

Schalter, die auf dem Foto nicht zu sehen sind, überspringst du. Ohne Punkt fehlt nur die Linie zum Bild, die Karte funktioniert normal.

> Bewege danach jeden Schalter einmal und prüf, ob der richtige aufleuchtet. Bei den hinteren Schaltern SE bis SH verwechselt man innen und außen leicht.

## Wo liegen die Dateien?

| Datei | Inhalt |
|---|---|
| `LOGS:/schalterplan/foto/x20rs.jpg` | Dein Foto |
| `LOGS:/schalterplan/foto/punkte_<sender>.lua` | Die Punkte, sie gelten für alle Modelle |

Zurück zur Zeichnung: beide Dateien löschen und den Sender neu starten.
