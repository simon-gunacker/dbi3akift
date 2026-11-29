# Dokumentierte Testfälle – Automatisierte Abläufe im Bibliothekssystem

## Ausgangszustand der Testdatenbank

Die Datenbank wurde rein in SQL (SQLite) mit den Tabellen `nutzer`, `medium`, `ausleihe`, `mahnung` und `system_log`, allen erforderlichen Triggern sowie der View `ebook_ausleihe` angelegt.

* **Initiale Nutzer:**
  * `id = 1`: Anna Muster (`konto_guthaben = 10.00`)
  * `id = 2`: Ben Beispiel (`konto_guthaben = 5.00`)
* **Initiale Medien:**

```sql
SELECT id, titel, typ, bestand FROM medium;
```

```text
id  titel                            typ    bestand
--  -------------------------------  -----  -------
1   Der Zauberberg                   buch   3      
2   Programmieren lernen mit Python  buch   1      
3   Digitale Welten                  ebook  9999   
```

---

## Testfall 1: Bestandsverwaltung bei Ausleihe, Bestand 0 und Rückgabe 

### Ziel
Prüfen, ob der verfügbare Bestand beim Ausleihen automatisch reduziert wird, ob bei Bestand `0` keine weitere Ausleihe möglich ist und ob der Bestand bei Rückgabe wieder erhöht wird.

### Ausgeführte SQL-Befehle & Systemausgaben

```sql
-- 1. Anna (id=1) leiht 'Programmieren lernen mit Python' (id=2, Bestand=1) aus
INSERT INTO ausleihe (nutzer_id, medium_id) VALUES (1, 2);

SELECT id, titel, bestand FROM medium WHERE id = 2;
-- id  titel                            bestand
-- --  -------------------------------  -------
-- 2   Programmieren lernen mit Python  0      

-- 2. Ben (id=2) versucht dasselbe Buch bei Bestand 0 auszuleihen
INSERT INTO ausleihe (nutzer_id, medium_id) VALUES (2, 2);
-- Runtime error: Kein Bestand vorhanden (19)

-- 3. Ausleihe 1 beenden (Rückgabe)
UPDATE ausleihe SET status = 'beendet' WHERE id = 1;

SELECT id, titel, bestand FROM medium WHERE id = 2;
-- id  titel                            bestand
-- --  -------------------------------  -------
-- 2   Programmieren lernen mit Python  1     

SELECT * FROM system_log;
-- id  aktion              info           datum              
-- --  ------------------  -------------  -------------------
-- 1   AUSLEIHE_NEU        ausleihe_id=1  2026-11-29 12:28:30
-- 2   AUSLEIHE_RUECKGABE  ausleihe_id=1  2026-11-29 12:30:32
```

### Beobachtetes Systemverhalten
* Bei der Ausleihe wird der Bestand von `medium_id = 2` automatisch von `1` auf `0` reduziert.
* Ein weiterer Ausleihversuch bei Bestand `0` wird durch `trigger_bestandcheck` mit `Runtime error: Kein Bestand vorhanden` abgewiesen.
* Nach der Rückgabe (`status = 'beendet'`) steigt der Bestand wieder auf `1`.
* Beide Vorgänge werden automatisch als `AUSLEIHE_NEU` und `AUSLEIHE_RUECKGABE` in `system_log` dokumentiert.

---

## Testfall 2: Plausibilitätsprüfung bei Mahngebühren 

### Ziel
Sicherstellen, dass keine Mahngebühren mit `0 €` oder negativen Beträgen erfasst werden können.

### Ausgeführte SQL-Befehle & Systemausgaben

```sql
INSERT INTO mahnung (ausleihe_id, betrag) VALUES (1, 0);
-- Runtime error: CHECK constraint failed: betrag > 0 (19)

INSERT INTO mahnung (ausleihe_id, betrag) VALUES (1, -3.50);
-- Runtime error: CHECK constraint failed: betrag > 0 (19)
```

### Beobachtetes Systemverhalten
* Sowohl `0` als auch `-3.50` werden durch das Datenbank-Constraint `CHECK (betrag > 0)` abgewiesen. Ungültige Mahngebühren werden nicht gespeichert.

---

## Testfall 3: Vereinfachte Ausleihe von E-Books über View 

### Ziel
Prüfen, ob beim Einfügen von Nutzername, Titel und gewünschter Ausleihdauer in die View `ebook_ausleihe` alle weiteren Ausleihdaten automatisch ergänzt werden.

### Ausgeführte SQL-Befehle & Systemausgaben

```sql
INSERT INTO ebook_ausleihe (nutzername, titel, dauer)
VALUES ('Anna Muster', 'Digitale Welten', 14);

SELECT * FROM ausleihe ORDER BY id DESC;
-- id  nutzer_id  medium_id  startdatum  rueckgabedatum  status 
-- --  ---------  ---------  ----------  --------------  -------
-- 2   1          3          2026-11-29  2026-12-13      aktiv  
-- 1   1          2          2026-11-29  2026-12-13      beendet
```

### Beobachtetes Systemverhalten
* Der `INSTEAD OF INSERT`-Trigger `trigger_ebook_ausleihe` ergänzt automatisch `nutzer_id = 1`, `medium_id = 3`, `startdatum = 2026-11-29`, `rueckgabedatum = 2026-12-13` (`+14 Tage`) sowie `status = 'aktiv'`.

---

## Testfall 4: Automatische Aufräumarbeiten beim Löschen eines Nutzers 

### Ziel
Prüfen, ob beim Löschen eines Nutzers alle zugehörigen Ausleihen und Mahnungen entfernt werden und eine nachvollziehbare Notiz im System-Log entsteht.

### Ausgeführte SQL-Befehle & Systemausgaben

```sql
DELETE FROM nutzer WHERE id = 2;

SELECT * FROM ausleihe WHERE nutzer_id = 2;
-- (keine Ergebnisse)

SELECT * FROM mahnung;
-- (keine Ergebnisse)

SELECT * FROM system_log;
-- id  aktion              info                       datum              
-- --  ------------------  -------------------------  -------------------
-- 1   AUSLEIHE_NEU        ausleihe_id=1              2026-11-29 12:28:30
-- 2   AUSLEIHE_RUECKGABE  ausleihe_id=1              2026-11-29 12:30:32
-- 3   AUSLEIHE_NEU        ausleihe_id=2              2026-11-29 15:10:03
-- 4   NUTZER_GELOESCHT    ID: 2, Name: Ben Beispiel  2026-11-29 15:14:08
```

### Beobachtetes Systemverhalten
* Alle zugehörigen Datensätze des gelöschten Nutzers (`Ben Beispiel`, `id = 2`) werden automatisch bereinigt.
* In `system_log` wird ein Eintrag `NUTZER_GELOESCHT` mit ID und Name des Nutzers erzeugt.

---

## Testfall 5: Überfällige Ausleihen, Mahngebühren & Kontosperre 

### Teil A: Mahnung führt zu negativem Guthaben und Sperre (Ben Beispiel)

#### Ziel
Prüfen, ob eine überfällige Ausleihe automatisch eine Mahnung (`5.10 €`) auslöst, den Betrag vom Guthaben abzieht und bei negativem Guthaben bestehende offene Ausleihen sperrt sowie neue Ausleihen blockiert.

#### Ausgeführte SQL-Befehle & Systemausgaben
*(Hinweis: Im ersten Testlauf mit `id = 3` prüfte `trigger_sperrung` nur auf `status = 'aktiv'`, wodurch die bereits auf `'gemahnt'` gesetzte Ausleihe nicht auf `'gesperrt'` wechselte. Nach Anpassung der Bedingung auf `status != 'beendet'` und Wiederholung mit `id = 4` verhielt sich das System wie gewünscht.)*

```sql
-- Überfällige Ausleihe für Ben Beispiel (id=4, Guthaben=5.00) anlegen und mahnen
INSERT INTO ausleihe (nutzer_id, medium_id, startdatum, rueckgabedatum, status)
VALUES (4, 1, DATE('now', '-20 day'), DATE('now', '-5 day'), 'aktiv');

UPDATE ausleihe
SET status = 'gemahnt'
WHERE status = 'aktiv'
  AND DATE(rueckgabedatum) < DATE('now');

SELECT id, name, konto_guthaben FROM nutzer WHERE id = 4;
-- id  name          konto_guthaben     
-- --  ------------  -------------------
-- 4   Ben Beispiel  -0.0999999999999996

SELECT id, nutzer_id, medium_id, rueckgabedatum, status
FROM ausleihe
WHERE nutzer_id = 4;
-- id  nutzer_id  medium_id  rueckgabedatum  status  
-- --  ---------  ---------  --------------  --------
-- 4   4          1          2026-11-24      gesperrt

SELECT * FROM mahnung;
-- id  ausleihe_id  betrag  datum     
-- --  -----------  ------  ----------
-- 2   4            5.1     2026-11-29

-- Versuch einer neuen Ausleihe bei negativem Guthaben
INSERT INTO ausleihe (nutzer_id, medium_id) VALUES (4, 1);
-- Runtime error: Nutzer ist gesperrt (19)
```

#### Beobachtetes Systemverhalten
* Eine Mahnung über `5.10 €` wird erfasst und vom Guthaben (`5.00 €`) abgezogen, wodurch das Guthaben negativ wird (`-0.10 €`).
* `trigger_sperrung` setzt den Status der offenen Ausleihe auf `'gesperrt'`.
* Jeder neue Ausleihversuch wird durch `trigger_gesperrt` mit `Runtime error: Nutzer ist gesperrt` verhindert.

---

### Teil B: Mahnung bei ausreichendem Guthaben ohne Sperre (Anna Muster)

#### Ziel
Prüfen, ob ein Nutzer nach einer Mahnung weiterhin ausleihen darf, wenn sein Guthaben positiv bleibt.

#### Ausgeführte SQL-Befehle & Systemausgaben

```sql
-- Überfällige Ausleihe für Anna Muster (id=1, Guthaben=10.00) anlegen und mahnen
INSERT INTO ausleihe (nutzer_id, medium_id, startdatum, rueckgabedatum, status)
VALUES (1, 1, DATE('now', '-20 day'), DATE('now', '-5 day'), 'aktiv');

UPDATE ausleihe
SET status = 'gemahnt'
WHERE status = 'aktiv'
  AND DATE(rueckgabedatum) < DATE('now');

SELECT id, name, konto_guthaben FROM nutzer WHERE id = 1;
-- id  name         konto_guthaben
-- --  -----------  --------------
-- 1   Anna Muster  4.9      

SELECT id, nutzer_id, medium_id, rueckgabedatum, status
FROM ausleihe
WHERE nutzer_id = 1;
-- id  nutzer_id  medium_id  rueckgabedatum  status 
-- --  ---------  ---------  --------------  -------
-- 1   1          2          2026-12-13      beendet
-- 2   1          3          2026-12-13      aktiv  
-- 5   1          1          2026-11-24      gemahnt

SELECT * FROM mahnung;
-- id  ausleihe_id  betrag  datum     
-- --  -----------  ------  ----------
-- 2   4            5.1     2026-11-29
-- 3   5            5.1     2026-11-29

-- Neue Ausleihe durchführen
INSERT INTO ausleihe (nutzer_id, medium_id) VALUES (1, 3);

SELECT * FROM ausleihe;
-- id  nutzer_id  medium_id  startdatum  rueckgabedatum  status  
-- --  ---------  ---------  ----------  --------------  --------
-- 1   1          2          2026-11-29  2026-12-13      beendet 
-- 2   1          3          2026-11-29  2026-12-13      aktiv   
-- 4   4          1          2026-11-09  2026-11-24      gesperrt
-- 5   1          1          2026-11-09  2026-11-24      gemahnt 
-- 6   1          3          2026-11-29  2026-12-13      aktiv   
```

#### Beobachtetes Systemverhalten
* Annas Guthaben sinkt von `10.00 €` auf `4.90 €`.
* Da kein negatives Guthaben vorliegt, erfolgt keine Kontosperre (`status` bleibt `'gemahnt'`) und die anschließende Ausleihe (`id = 6`) wird erfolgreich durchgeführt.

---

## Testfall 6: Löschen eines Mediums & vollständige Nachvollziehbarkeit im System-Log 

### Ziel
Prüfen, ob das Löschen eines Mediums automatisch in `system_log` protokolliert wird und ob sämtliche wichtigen Systemereignisse (Ausleihen, Rückgaben, Mahnungen, Löschen von Nutzern und Medien) lückenlos auswertbar sind.

### Ausgeführte SQL-Befehle & Systemausgaben

```sql
-- Test-Medium anlegen und anschließend löschen
INSERT INTO medium (titel, typ, bestand)
VALUES ('Testbuch zum Löschen', 'buch', 2);

SELECT id, titel, typ, bestand FROM medium;
-- id  titel                            typ    bestand
-- --  -------------------------------  -----  -------
-- 1   Der Zauberberg                   buch   0      
-- 2   Programmieren lernen mit Python  buch   1      
-- 3   Digitale Welten                  ebook  9999   
-- 4   Testbuch zum Löschen             buch   2    

DELETE FROM medium
WHERE titel = 'Testbuch zum Löschen';

SELECT id, titel, typ, bestand FROM medium;
-- id  titel                            typ    bestand
-- --  -------------------------------  -----  -------
-- 1   Der Zauberberg                   buch   0      
-- 2   Programmieren lernen mit Python  buch   1      
-- 3   Digitale Welten                  ebook  9999   

-- Gesamtes System-Log abfragen
SELECT * FROM system_log;
-- id  aktion              info                         datum              
-- --  ------------------  ---------------------------  -------------------
-- 1   AUSLEIHE_NEU        ausleihe_id=1                2026-11-29 12:28:30
-- 2   AUSLEIHE_RUECKGABE  ausleihe_id=1                2026-11-29 12:30:32
-- 3   AUSLEIHE_NEU        ausleihe_id=2                2026-11-29 15:10:03
-- 4   NUTZER_GELOESCHT    ID: 2, Name: Ben Beispiel    2026-11-29 15:14:08
-- 5   AUSLEIHE_NEU        ausleihe_id=3                2026-11-29 16:02:31
-- 6   MAHNUNG_NEU         mahnung_id=1, ausleihe_id=3  2026-11-29 16:05:33
-- 7   NUTZER_GELOESCHT    ID: 3, Name: Ben Beispiel    2026-11-29 16:14:54
-- 8   AUSLEIHE_NEU        ausleihe_id=4                2026-11-29 16:16:09
-- 9   MAHNUNG_NEU         mahnung_id=2, ausleihe_id=4  2026-11-29 16:16:28
-- 10  AUSLEIHE_NEU        ausleihe_id=5                2026-11-29 16:19:45
-- 11  MAHNUNG_NEU         mahnung_id=3, ausleihe_id=5  2026-11-29 16:20:01
-- 12  AUSLEIHE_NEU        ausleihe_id=6                2026-11-29 16:22:21
-- 13  MEDIUM_GELOESCHT    medium_id=4                  2026-11-29 16:47:30
```

### Beobachtetes Systemverhalten
* Das gelöschte Medium (`id = 4`) wurde aus der Tabelle `medium` entfernt und automatisch als `MEDIUM_GELOESCHT` (`medium_id=4`) in `system_log` erfasst.
* Die Tabelle `system_log` dokumentiert alle geforderten Vorgänge (`AUSLEIHE_NEU`, `AUSLEIHE_RUECKGABE`, `MAHNUNG_NEU`, `NUTZER_GELOESCHT`, `MEDIUM_GELOESCHT`) chronologisch und vollständig mit Zeitstempel.