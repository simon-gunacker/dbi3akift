# Testfälle – Assignment 4: Trigger

## Ausführen

```bash
rm -f test.db && sqlite3 test.db < tests.sql
```

`tests.sql` legt bei jedem Durchlauf Schema, Testdaten und Trigger neu an. Die Tests bauen aufeinander auf und müssen in der angegebenen Reihenfolge laufen.

## Annahmen

- Eine Ausleihe gilt als **überfällig**, sobald ihr Status auf `gemahnt` gesetzt wird.
- Eine **Rückgabe** ist ein Statuswechsel auf `beendet`.
- Die **Mahngebühr** beträgt pauschal **10,00 €** (Variante mit 0,30 €/Tag ist in `triggers.sql` auskommentiert).
- Der `CHECK (konto_guthaben >= 0)` wurde aus dem Schema entfernt, da Anforderung 2 ein negatives Guthaben vorsieht.
- Gesperrt ist ein Nutzer erst bei Guthaben **< 0 €**; bei genau 0 € darf er noch ausleihen.
- Offene Ausleihen eines gelöschten Nutzers werden dem Bestand wieder gutgeschrieben.
- Im Log wird beim Löschen nur die Nutzer-ID gespeichert, nicht der Name (Datenschutz).
- Medien mit bestehenden Ausleihen können wegen des Fremdschlüssels nicht gelöscht werden. (FOREIGN KEY constraint failed)
- Eine direkt in `mahnung` eingefügte Mahnung wird nicht vom Guthaben abgezogen; der automatische Abzug erfolgt nur über den Statuswechsel auf `gemahnt` (Anforderung 2).

## 1. Bestandsverwaltung

| Test | Aktion | Erwartet | Ergebnis |
|---|---|---|---|
| T1.1 | Anna leiht „Der Zauberberg“ (Bestand 3) | Bestand → 2 | Bestand 2 |
| T1.2 | Anna leiht „Programmieren lernen mit Python“ (Bestand 1) | Bestand → 0 |  Bestand 0 |
| T1.3 | Ben will „Python“ bei Bestand 0 ausleihen | Fehler, keine neue Ausleihe |  Fehler „Medium nicht verfügbar (Bestand 0)“, weiterhin 2 Ausleihen |
| T1.4 | Rückgabe „Python“ (Status → beendet) | Bestand → 1 |  Bestand 1 |

## 2. Überfällige Ausleihen und Mahngebühren

| Test | Aktion | Erwartet | Ergebnis |
|---|---|---|---|
| T2.1 | Annas Ausleihe (ID 1) → gemahnt | Mahnung 10 €, Anna 10 € → 0 € | 1 Mahnung, Anna 0 € |
| T2.2 | Dieselbe Ausleihe nochmal → gemahnt | keine 2. Mahnung, Anna bleibt 0 € | weiterhin 1 Mahnung, Anna 0 € |
| T2.3 | Ben leiht „Digitale Welten“ und gibt es zurück | keine Mahnung, Ben bleibt 5 € | weiterhin 1 Mahnung, Ben 5 € |
| T2.4 | Ben leiht „Der Zauberberg“ mit abgelaufener Frist (ID 4) → gemahnt | Mahnung 10 €, Ben 5 € → −5 € | 2 Mahnungen, Ben −5 € |
| T2.5 | Ben (−5 €) will „Digitale Welten“ ausleihen | Fehler, keine neue Ausleihe | Fehler „Guthaben negativ, Konto gesperrt“, weiterhin 4 Ausleihen |
| T2.6 | Anna (0 €) leiht „Digitale Welten“ | Ausleihe erlaubt | kein Fehler, 5 Ausleihen |

## 3. Vereinfachte Ausleihe von E-Books

Ausleihe über die View `view_ebook_ausleihe` mit nur drei Angaben: Nutzername, Titel, Dauer in Tagen. Der `INSTEAD OF`-Trigger sucht `nutzer_id` und `medium_id` heraus, berechnet das Rückgabedatum und legt eine normale Ausleihe an. Die Regeln aus Anforderung 1 und 2 (Bestand, Sperre) gelten dadurch auch hier.

| Test | Aktion | Erwartet | Ergebnis |
|---|---|---|---|
| T3.1 | Anna, „Digitale Welten“, 7 Tage über View | Ausleihe mit nutzer_id 1, medium_id 3, Rückgabe heute + 7 Tage | Ausleihe ID 6 angelegt, Rückgabedatum 2026-12-05, Status aktiv; View zeigt Dauer 7 |
| T3.2 | Anna, „Der Zauberberg“ (Buch) über View | Fehler, keine Ausleihe | Fehler „kein E-Book mit diesem Titel“, weiterhin 6 Ausleihen |
| T3.3 | „Asmir Boesewicht“, „Digitale Welten“ über View | Fehler, keine Ausleihe | Fehler „Nutzer nicht gefunden“, weiterhin 6 Ausleihen |
| T3.4 | Ben (−5 €), „Digitale Welten“ über View | Fehler durch Sperre aus Anforderung 2 | Fehler „Guthaben negativ, Konto gesperrt“, weiterhin 6 Ausleihen |

## 4. Automatische Aufräumarbeiten

| Test | Aktion | Erwartet | Ergebnis |
|---|---|---|---|
| T4.1 | Ben löschen (2 Ausleihen, 1 Mahnung, Zauberberg offen) | Ausleihen + Mahnung weg, Zauberberg +1, Log-Eintrag | Ben gelöscht, 0 Ausleihen, nur Mahnung 1 übrig, Zauberberg wieder 2, Log „Nutzer 2 geloescht: 2 Ausleihe(n), 1 Mahnung(en) entfernt“ |
| T4.2 | Anna löschen (4 Ausleihen, 1 Mahnung, 3 offen) | alles weg, Log-Eintrag | 0 Ausleihen, 0 Mahnungen, 2. Log-Eintrag |
| T4.3 | Nicht vorhandenen Nutzer (ID 67) löschen | nichts passiert, kein Log | kein Fehler, weiterhin 2 Einträge „nutzer_geloescht“ |

## 5. Nachvollziehbarkeit von Änderungen

Jede wichtige Änderung wird in `system_log` mit einer festen Aktion (`ausleihe`, `rueckgabe`, `mahnung`, `medium_geloescht`, `nutzer_geloescht`) und den betroffenen IDs in `info` gespeichert. Da in Abschnitt 4 alle Nutzer gelöscht wurden, wird für diese Tests die Nutzerin „Sonia Lauser“ (ID 3, 20 €) angelegt.

| Test | Aktion | Erwartet | Ergebnis |
|---|---|---|---|
| T5.1 | Sonia leiht „Python“ aus | Log „ausleihe“ | „Ausleihe 7: Nutzer 3, Medium 2, Rückgabe bis …“ |
| T5.2 | Sonia gibt „Python“ zurück | Log „rueckgabe“ | „Ausleihe 7: Nutzer 3, Medium 2“ |
| T5.3 | Sonia leiht „Zauberberg“, Ausleihe → gemahnt | Log „ausleihe“ und „mahnung“ | „Ausleihe 8 …“ und „Mahnung 3: Ausleihe 8, Betrag 10 EUR“ |
| T5.4 | Medium „Fourth Wing“ anlegen und löschen | Log „medium_geloescht“ | „Medium 4 (Fourth Wing) gelöscht“ |
| T5.5 | „Zauberberg“ löschen (hat Ausleihe) | Fehler, kein Log-Eintrag | „FOREIGN KEY constraint failed“, weiterhin 1 × „medium_geloescht“ |
| T5.6 | Auswertung: Einträge pro Aktion | Log ist nach Aktion auswertbar | ausleihe 8, mahnung 3, medium_geloescht 1, nutzer_geloescht 2, rueckgabe 3 |

## 6. Plausibilitätsprüfung

Mahnungen mit 0 €, negativem oder fehlendem Betrag werden sowohl beim Anlegen als auch beim Ändern abgelehnt.

| Test | Aktion | Erwartet | Ergebnis |
|---|---|---|---|
| T6.1 | Mahnung mit 0 € für Ausleihe 8 anlegen | Fehler, keine Mahnung | Fehler „Betrag muss höher als 0 EUR sein“, weiterhin 1 Mahnung |
| T6.2 | Mahnung mit −5 € anlegen | Fehler, keine Mahnung | Fehler „Betrag muss höher als 0 EUR sein“, weiterhin 1 Mahnung |
| T6.3 | Mahnung mit 10 € anlegen | Mahnung wird angelegt | Mahnung 4 mit 10 € angelegt |
| T6.4 | Betrag von Mahnung 3 auf 0 € ändern | Fehler, Betrag bleibt | Fehler „Mahnbetrag muss größer 0.00 EUR sein!“, Mahnung 3 weiterhin 10 € |
| T6.5 | Log-Einträge „mahnung“ prüfen | nur für tatsächlich angelegte Mahnungen | 4 Einträge (Mahnung 1–4), keiner für abgelehnte |