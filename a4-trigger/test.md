# Dokumentierte Testfälle – Automatisierte Abläufe im Bibliothekssystem

## Ausgangszustand der Testdatenbank

Die Datenbank wurde mit den vorgegebenen Tabellen (`nutzer`, `medium`, `ausleihe`, `mahnung`, `system_log`), Triggern und der View `ebook_ausleihe` angelegt und mit folgenden Testdaten befüllt:

- **Nutzer:**
  - `id = 1`: Anna Muster (`konto_guthaben = 10.00`)
  - `id = 2`: Ben Beispiel (`konto_guthaben = 5.00`)
- **Medien:**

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
Prüfen, ob der Bestand beim Ausleihen eines Buches automatisch reduziert wird, ob bei Bestand `0` keine weitere Ausleihe möglich ist und ob der Bestand bei Rückgabe wieder erhöht wird inklusive Protokollierung in `system_log`.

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

-- 3. Rückgabe der Ausleihe 1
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
- Nach der Ausleihe durch Anna sinkt der Bestand von `medium_id = 2` automatisch von `1` auf `0`.
- Der zweite Ausleihversuch bei Bestand `0` wird durch den Trigger `trigger_bestandcheck` mit der Fehlermeldung `Kein Bestand vorhanden` abgebrochen.
- Nach dem Setzen des Status auf `'beendet'` steigt der Bestand wieder auf `1`.
- Beide Vorgänge (`AUSLEIHE_NEU` und `AUSLEIHE_RUECKGABE`) werden automatisch in `system_log` protokolliert.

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
- Sowohl der Betrag `0` als auch der negative Betrag `-3.50` werden durch das Datenbank-Constraint `CHECK (betrag > 0)` abgewiesen. Es werden keine ungültigen Mahnungen gespeichert.

---

## Testfall 3: Vereinfachte Ausleihe von E-Books über View 

### Ziel
Prüfen, ob beim Einfügen von Nutzername, Titel und gewünschter Ausleihdauer in die View `ebook_ausleihe` alle restlichen Ausleihdaten automatisch ergänzt werden.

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
- Der `INSTEAD OF INSERT`-Trigger `trigger_ebook_ausleihe` löst `nutzername` und `titel` automatisch in `nutzer_id = 1` und `medium_id = 3` auf, setzt `startdatum` auf das aktuelle Datum (`2026-11-29`), berechnet `rueckgabedatum` (`+14 Tage` = `2026-12-13`) und setzt `status` auf `'aktiv'`.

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
- Beim Löschen von `Ben Beispiel` (`id = 2`) entfernt `trigger_nutzer_loeschen` alle zugehörigen Ausleihen und Mahnungen.
- In `system_log` wird automatisch ein Eintrag `NUTZER_GELOESCHT` mit ID und Name des gelöschten Nutzers gespeichert.

---

## Testfall 5: Überfällige Ausleihen, Mahngebühren & Kontosperre 

### Teil A: Mahnung führt zu negativem Guthaben und Sperre (Ben Beispiel)

#### Ziel
Prüfen, ob eine überfällige Ausleihe automatisch eine Mahnung (`5.10 €`) auslöst, das Guthaben reduziert und bei negativem Guthaben sowohl offene Ausleihen sperrt als auch neue Ausleihen verhindert.

#### Ausgeführte SQL-Befehle & Systemausgaben

*(Hinweis aus dem Testlauf: Zunächst prüfte `trigger_sperrung` nur auf `status = 'aktiv'`, wodurch eine frisch gemahnte Ausleihe (`status = 'gemahnt'`) nicht auf `'gesperrt'` gesetzt wurde. Nach Anpassung der Bedingung auf `status != 'beendet'` verhielt sich das System wie erwartet.)*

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
- Durch die Mahnung über `5.10 €` sinkt Bens Guthaben von `5.00 €` auf `-0.10 €` (Gleitkommadarstellung `-0.0999999999999996`).
- Der Trigger `trigger_sperrung` setzt daraufhin den Status der offenen Ausleihe auf `'gesperrt'`.
- Ein weiterer Ausleihversuch wird durch `trigger_gesperrt` mit `Nutzer ist gesperrt` blockiert.

---

### Teil B: Mahnung bei ausreichendem Guthaben ohne Sperre (Anna Muster)

#### Ziel
Prüfen, ob ein Nutzer nach einer Mahnung weiterhin ausleihen darf, solange sein Guthaben positiv bleibt.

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
- Annas Guthaben reduziert sich durch die Mahnung von `10.00 €` auf `4.90 €`.
- Da das Guthaben weiterhin positiv ist (`>= 0`), bleibt ihre gemahnte Ausleihe auf `'gemahnt'` (keine Sperre) und die anschließende neue Ausleihe (`id = 6`) wird erfolgreich angelegt.