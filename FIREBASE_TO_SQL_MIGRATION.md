# Firebase → SQL Server: Migrationsplan

## Grundsatz

Die Weboberfläche darf künftig nicht direkt an Firebase oder SQL gebunden sein. Zielarchitektur:

Browser / PWA → HTTPS-API (Node.js) → Datenzugriffsschicht → SQL Server

Dateien werden separat in einem geschützten Dateispeicher abgelegt. In SQL liegen nur Metadaten und Speicherreferenzen.

## Zuordnung der aktuellen Firestore-Sammlungen

| Firestore | SQL-Ziel | Hinweise |
|---|---|---|
| `machines` | `dbo.Machines` | Maschinen-ID, Inventar, Kennzeichen, Serien-/Gerätenummer, Kategorie, Gewicht, Status |
| `logs` | `dbo.HandoverLogs` | Ausgabe/Rückgabe/Werkstatt; Kunden-/Baustellenfelder, Betriebsstunden, Kraftstoff, Prüfpunkte, Abweichungen |
| `docs` | `dbo.MachineDocuments` | TÜV, UVV, Versicherung, Dokumenttyp, Titel, Frist, Datei-Referenz |
| `files` | `dbo.Files` | Data-URL-Inhalt dekodieren und in geschützten Dateispeicher migrieren; nicht als Data-URL in SQL übernehmen |
| `guest` | `dbo.GuestMachineViews` oder neu aus Maschinen-/Freigabedaten erzeugen | Nur veröffentlichte, freigegebene Felder übernehmen |
| `staff` | `dbo.Users` | Benutzeridentität und Rollen; Passwörter niemals aus Firestore übernehmen |
| `firstnames` | entfällt | Login-Kürzel nicht als öffentlich lesbare Sammlung weiterführen |
| `config` | `dbo.SystemSettings` | Setup-Flag und Systemeinstellungen |

## Zusätzliche Zieltabellen

Das SQL-Schema ergänzt:
- `Customers`: Kundenstammdaten (aktuell werden Kundendaten teilweise direkt in Protokollen erfasst; daher beim Import nicht automatisch als vollständige Kundenstammdaten interpretieren).
- `Rentals`: Vermietvorgänge und Zuordnung von Maschine/Kunde/Zeitraum.
- `Attachments`: Anbaugeräte und Zuordnungen.
- `AuditLog`: spätere revisionsfähige Änderungsprotokollierung.

## Migrationsschritte

1. Schreibstopp oder klar definierter Stichtag für den Export.
2. Firestore-Export der Sammlungen.
3. Exportierte JSON-Daten in ein Zwischenformat überführen.
4. Dateien aus Data-URLs dekodieren, MIME-Typ prüfen, Dateigröße und SHA-256-Prüfsumme erfassen.
5. SQL-Datensätze mit stabilen Quell-IDs importieren.
6. Verweise `logs.photos`, `docs.file` und `guest.files[].file` auf neue Datei-IDs umstellen.
7. Anzahl Datensätze je Sammlung vergleichen.
8. Stichproben je Maschine: Stammdaten, Ausgabe, Rückgabe, Fotos, Unterschrift, Dokumente/Fristen.
9. Berechtigungen und Gastfreigaben testen.
10. Erst danach Backend auf SQL umstellen und Firebase schreibgeschützt als Rückfallkopie behalten.
11. Nach erfolgreicher Abnahme Firebase-Zugriff kontrolliert deaktivieren.

## Nicht automatisch übernehmen

- Firebase-Authentication-Passwörter/PINs: neue Zugangsdaten ausgeben.
- `firstnames`: nach neuem Loginverfahren nicht erforderlich.
- `guest`: besser aus freigegebenen SQL-Daten neu generieren, statt alte Gastkopien blind zu importieren.
- `files.data`: Inhalt dekodieren und als Datei migrieren; nicht als Textfeld übernehmen.

## Offline-Anforderung

Für Offline-Betrieb braucht die spätere PWA:
- lokalen verschlüsselten Datenspeicher
- ausgehende Synchronisationswarteschlange
- eindeutige Vorgangs-IDs (UUID)
- Zeitstempel und Benutzer-ID
- Wiederholungslogik bei Verbindungsfehlern
- Konfliktregeln, z. B. keine stille Überschreibung zweier Rückgabeprotokolle
- Anzeige „lokal gespeichert / synchronisiert / Konflikt“
- Schutz gegen doppelte Übergaben und doppelte Uploads

Diese Funktionen sind im aktuellen Firebase-Prototyp noch nicht enthalten.
