# Sicherheitsprüfung und Funktionsgrenzen

Dieses Dokument bezieht sich auf die hochgeladene `index.html` und die dazugehörigen `firestore.rules`.

## Aktuelle Sammlungen

| Sammlung | Verwendung im aktuellen Code |
|---|---|
| `machines` | Maschinenstammdaten und Status |
| `logs` | Ausgabe-, Rückgabe- und Werkstattprotokolle, Betriebsstände, Kunden-/Baustellenangaben, Fotos, Signatur |
| `docs` | Dokumentmetadaten und Fristen |
| `guest` | veröffentlichte Maschineninformationen für QR-/Gastansicht |
| `files` | Bild-/Dokumentinhalte als Data-URL |
| `staff` | Mitarbeitername, Rolle, aktiv |
| `firstnames` | Vorname → Login-Konto-Kürzel |
| `config/setup` | Kennzeichen für abgeschlossene Ersteinrichtung |

## Vor produktivem Einsatz zu beheben

1. **Schwache Mitarbeiter-PINs:** Die Oberfläche nutzt 6–12 Ziffern als Firebase-Passwort. Der clientseitige 30-Sekunden-Schutz ist kein verlässlicher Schutz gegen automatisierte Anmeldeversuche. Starke individuelle Passwörter oder ein zentraler Identity-Provider sind erforderlich.
2. **Öffentlich lesbare `firstnames` und `config`:** Die aktuelle Login-Methode liest `firstnames` vor der Authentifizierung. Damit sind Vornamen und Konto-Kürzel grundsätzlich öffentlich lesbar. Das sollte bei einer späteren Auth/API-Umstellung beseitigt werden.
3. **Gast-Daten:** Alle angemeldeten Nutzer einschließlich anonymer Gäste können die Dokumente in `guest` lesen. Die App synchronisiert Maschineninformationen und ausgewählte Dokumentverweise dorthin. In `guest` dürfen daher ausschließlich Informationen stehen, die jedem QR-Code-Aufrufer gezeigt werden dürfen. Keine Kundennamen, Baustellen, internen Notizen, Schadensfotos oder vertraulichen Dokumente dort ablegen.
4. **Dateizugriff:** Die aktuelle Regel erlaubt angemeldeten Nutzern das Lesen einer Datei per Dokument-ID. Dateien dürfen nicht als geheim betrachtet werden, sobald ihre ID an einen Gast weitergegeben wurde.
5. **Dateispeicherung in Firestore:** Dateien werden als Data-URL in `files` gespeichert. Für den produktiven Einsatz ist ein kontrollierter Dateispeicher mit eigenen Download-Berechtigungen vorzuziehen.
6. **Keine serverseitige Geschäftslogik:** Statusänderungen und Schreibvorgänge kommen direkt aus dem Browser. Für belastbare Validierung, Audit-Log, Transaktionen und Rollenprüfung ist ein Backend erforderlich.
7. **Offline-Modus fehlt:** Die aktuelle App enthält keine vollständige PWA-/Offline-Warteschlange und keine Konfliktbehandlung. Sie ist nicht für netzlose Baustellen freigegeben.
8. **Kein SQL-Backend:** Die aktuelle Seite nutzt Firestore direkt. Das SQL-Schema ist nur die Zielstruktur für die spätere Backend-Umstellung.

## Regeln im Paket

Die enthaltene `firestore.rules` ist bewusst kompatibel mit dem aktuellen Funktionsumfang der Oberfläche. Sie ist keine zertifizierte oder abschließende Sicherheitsprüfung. Die Regeln ersetzen keine Prüfung des tatsächlichen Dateninhalts und keine serverseitigen Validierungen.

## Sofortmaßnahmen

- Firebase-Projekt nicht mit Test-/Produktivdaten vermischen.
- API-Key auf benötigte APIs und Webdomains einschränken.
- Firebase App Check vorbereiten und nach Integration erzwingen.
- Firestore-Backups/Exports und regelmäßige Wiederherstellungstests einrichten.
- Keine echten Kundendaten oder Unterschriften verwenden, bis Datenschutz und Zugriffskonzept freigegeben sind.
- Keine produktiven Daten in einem öffentlichen Repository ablegen.
- Vor jedem Regelwechsel Emulator-/Testprojekt verwenden und Zugriffsprüfungen durchführen.
