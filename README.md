# VE-LOG Maschinenverwaltung

Webseite für die Baumaschinen-Vermietung der VE-LOG GmbH, Erlangen.

## Was die Seite kann

- **Anmeldeseite** als erste Seite, danach Auswahl "Als Mitarbeiter eintreten" oder "Als Gast fortfahren"
- **Mitarbeiter-Anmeldung** mit Vorname und persönlicher Sicherheitsnummer, Verwaltung der Mitarbeiter durch Admins
- **QR-Code pro Maschine**, der auf eine Einstiegsseite mit Gast- und Werkstatt-Ansicht führt
- **Suche** über Kennzeichen, Inventar-, Geräte- oder Seriennummer
- **Übergabe- und Rücknahme-Protokoll** mit Betriebsständen, Prüfpunkten, Fotos und Unterschrift, Abweichungen zur Ausgabe werden markiert
- **Dokumente und Fristen** pro Maschine (TÜV, UVV, Versicherung, Anleitung und weitere) mit Ablaufwarnung
- **Fotos früherer Mieten** pro Maschine
- **Werkstatt-Übersicht** für den PC mit Suche, Filter, Status und Fristen
- **Gast-Ansicht** mit freigegebenen Daten: Maschinendaten, Übergabeprotokoll, Unterlagen, Kontakt

## Wichtig: Voraussetzungen für den Betrieb

`index.html` ist eine einzelne Datei, benötigt aber im Betrieb eine Laufzeitumgebung, die Anmeldung, Datenbank und Datei-Upload bereitstellt. Sie wird über `window.claude.use("db" | "user" | "assets")` angesprochen und ist nur vorhanden, wenn die Seite als Artifact auf claude.ai veröffentlicht ist.

**Auf GitHub Pages oder einem normalen Webserver läuft die Seite deshalb nicht vollständig**: Sie zeigt dort nur die Anmeldung, weil Konto, Datenbank und Upload fehlen. Für eigenes Hosting müssen diese drei Teile durch einen eigenen Dienst ersetzt werden (z. B. Supabase oder Firebase für Anmeldung, Datenbank und Dateien).

Dieses Repository dient als Sicherung und Quellcode-Verwaltung der Seite.

## Datenmodell

Sammlungen der Datenbank:

| Sammlung | Inhalt | Lesen | Schreiben |
|---|---|---|---|
| `machines` | Stammdaten, Status | Mitarbeiter | Mitarbeiter |
| `logs` | Ausgabe-, Rückgabe- und Werkstatt-Einträge | Mitarbeiter | Mitarbeiter |
| `docs` | Dokumente mit Ablaufdatum | Mitarbeiter | Mitarbeiter |
| `guest` | Freigegebene Daten für Gäste | alle Angemeldeten | Mitarbeiter |
| `staff` | Mitarbeiter, Sicherheitsnummer als SHA-256-Wert | Mitarbeiter | Admins |

## Anpassen

Firmendaten (Telefon, E-Mail, Öffnungszeiten, Notfallnummer) stehen oben im Skript im Objekt `FIRMA`. Die Prüfpunkte des Protokolls stehen in `GRUPPEN`.

## Sicherheitshinweis

Die Sicherheitsnummer identifiziert den Mitarbeiter in der Seite und ersetzt keine Anmeldung. Der Zugriffsschutz kommt aus dem Konto und den Zugriffsregeln der Datenbank.
