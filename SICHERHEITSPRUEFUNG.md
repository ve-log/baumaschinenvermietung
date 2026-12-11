# VE-Log – Sicherheitsprüfung des hochgeladenen Projekts

## Ergebnis

Geprüft wurde `ve-log-maschinenverwaltung.zip` (index.html, firestore.rules, README.md).

Die Anwendung hat bereits drei Rollen-/Zugriffsideen:
- Administrator: `staff/{uid}.role == "admin"`
- Mitarbeiter: aktiver Eintrag in `staff/{uid}`
- Gast: Firebase Anonymous Authentication und veröffentlichte `guest`-Dokumente

**Das ist noch keine ausreichend sichere Produktionsanmeldung.** Ich habe deshalb die vorhandenen Regeln nicht blind ersetzt: Eine strengere Regel würde Teile der aktuellen Anwendung sperren oder die Gastansicht beschädigen. Die folgenden Punkte müssen gemeinsam mit einer Änderung der Anwendung umgesetzt und getestet werden.

## Kritische Befunde

1. **Mitarbeiter-PIN ist ein schwaches Passwort:** Die Oberfläche verlangt 6–12 Ziffern. Das ist nicht für Firmenkonten geeignet.
2. **Vorname-Verzeichnis ist öffentlich lesbar:** `firstnames/{name}` erlaubt `read: if true`. Dadurch lassen sich Login-Kennungen ermitteln.
3. **Clientseitige Anmeldeversuche:** Die Anwendung probiert nach einem Vornamen mehrere Konten durch. Der lokale 30-Sekunden-Zähler ist keine verlässliche serverseitige Begrenzung.
4. **Gast-Daten:** Alle angemeldeten Konten einschließlich anonymer Gäste können sämtliche Dokumente in `guest` lesen. Das ist nur vertretbar, wenn dort ausschließlich ausdrücklich öffentliche Daten gespeichert werden.
5. **Dateien:** `files/{id}` erlaubt jedem angemeldeten Benutzer `get`. Eine erratbare oder weitergegebene Datei-ID ist damit kein ausreichender Schutz.
6. **Ersteinrichtung:** Der erste Benutzer kann sich über die öffentliche Ersteinrichtungsseite als Admin registrieren, solange `config/setup` fehlt. Die Regeln schützen danach, aber der Bootstrap muss kontrolliert und unmittelbar durchgeführt werden.
7. **Rollenprüfung:** Die Firestore-Regeln prüfen `staff`-Dokumente. Das ist grundsätzlich sinnvoll; Rollenänderungen und Benutzeranlage sollten aber nur über vertrauenswürdige Admin-Backend-Funktionen erfolgen.

## Sichere Zielarchitektur

- Firebase Authentication: individuelle Firmen-E-Mail + langes, zufälliges Passwort (keine numerische PIN).
- Mitarbeiterkonto erstellen/sperren: ausschließlich über eine vertrauenswürdige Backend-Funktion mit Firebase Admin SDK.
- Firestore: Rollen und Aktivstatus in `staff/{uid}`; Regeln verweigern standardmäßig alles, erlauben nur die benötigten Aktionen.
- Gast: anonyme Anmeldung nur für eine explizit freigegebene, getrennte Datenstruktur. Keine internen Dokumente, Kundendaten, Mietprotokolle oder ungeschützten Dateiobjekte.
- Dateien: Firebase Storage mit eigenen Storage-Regeln oder geschützte Download-Endpunkte; keine bloße Geheimhaltung von IDs.
- Audit: unveränderliche Serverprotokolle für Benutzer-/Rollenänderungen und wichtige Geschäftsvorgänge.
- SQL-Migration: Datenzugriff über Backend-Repository-Schnittstellen; Firebase SDK nicht direkt in fachliche UI-Komponenten verteilen.

## Umsetzung in sicherer Reihenfolge

1. Admin-Bootstrap kontrollieren (nur einmal, mit vorher festgelegtem Bootstrap-Geheimnis bzw. serverseitigem Admin-Prozess).
2. Login auf individuelle E-Mail und Passwort umstellen.
3. Benutzerverwaltung in Backend-Funktionen verlagern.
4. Gastdaten minimieren und getrennt veröffentlichen.
5. Dateien aus Firestore-Base64-Dokumenten in geschützten Objektspeicher überführen.
6. Firestore- und Storage-Regeln gemeinsam mit Emulator-Tests absichern.
7. Offline-PWA und Synchronisierung erst danach mit Konfliktbehandlung und Gerätebindung implementieren.

## Wichtiger Hinweis

Diese Prüfung ist keine Zertifizierung und kein Penetrationstest. Vor dem produktiven Einsatz sind Firebase Emulator Tests, Rollen-/Gasttests, Backup-/Restore-Test und eine Prüfung durch eure IT erforderlich. Die aktuelle ZIP-Datei sollte nicht mit den bisherigen Regeln öffentlich produktiv betrieben werden, bevor die genannten Punkte umgesetzt sind.
