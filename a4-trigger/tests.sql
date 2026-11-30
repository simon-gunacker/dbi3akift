-- 1.1 Normale Ausleihe
SELECT titel, bestand FROM medium WHERE id = 2;
-- +---------------------------------+---------+
-- |              titel              | bestand |
-- +---------------------------------+---------+
-- | Programmieren lernen mit Python | 1       |
-- +---------------------------------+---------+

INSERT INTO ausleihe (nutzer_id, medium_id) VALUES (1, 2);

SELECT titel, bestand FROM medium WHERE id = 2;
-- +---------------------------------+---------+
-- |              titel              | bestand |
-- +---------------------------------+---------+
-- | Programmieren lernen mit Python | 0       |
-- +---------------------------------+---------+
-- Anna leiht "Programmieren lernen mit Python" aus, Bestand geht von 1 auf 0


-- 1.2 Kein Exemplar mehr da
INSERT INTO ausleihe (nutzer_id, medium_id) VALUES (2, 2);
-- Runtime error: Kein Exemplar verfuegbar (19)

SELECT COUNT(*) FROM ausleihe WHERE medium_id = 2;
-- +----------+
-- | COUNT(*) |
-- +----------+
-- | 1        |
-- +----------+
-- Ben will dasselbe Buch: Fehler, keine Ausleihe, Bestand bleibt 0

-- 2.1 Überfällige Ausleihe für Ben
INSERT INTO ausleihe (nutzer_id, medium_id, startdatum, rueckgabedatum)
VALUES (2, 1, DATE('now', '-30 day'), DATE('now', '-16 day'));

SELECT * FROM ausleihe WHERE nutzer_id = 2;
-- +----+-----------+-----------+------------+----------------+--------+
-- | id | nutzer_id | medium_id | startdatum | rueckgabedatum | status |
-- +----+-----------+-----------+------------+----------------+--------+
-- | 2  | 2         | 1         | 2026-10-30 | 2026-11-13     | aktiv  |
-- +----+-----------+-----------+------------+----------------+--------+
-- Rückgabedatum vor 16 Tagen, Status ist noch 'aktiv'


-- 2.2 Täglicher Lauf
.read taeglich.sql

SELECT * FROM ausleihe WHERE nutzer_id = 2;
-- +----+-----------+-----------+------------+----------------+---------+
-- | id | nutzer_id | medium_id | startdatum | rueckgabedatum | status  |
-- +----+-----------+-----------+------------+----------------+---------+
-- | 2  | 2         | 1         | 2026-10-30 | 2026-11-13     | gemahnt |
-- +----+-----------+-----------+------------+----------------+---------+

SELECT * FROM mahnung;
-- +----+-------------+--------+------------+
-- | id | ausleihe_id | betrag |   datum    |
-- +----+-------------+--------+------------+
-- | 1  | 2           | 6      | 2026-11-29 |
-- +----+-------------+--------+------------+

SELECT name, konto_guthaben FROM nutzer WHERE id = 2;
-- +--------------+----------------+
-- |     name     | konto_guthaben |
-- +--------------+----------------+
-- | Ben Beispiel | -1             |
-- +--------------+----------------+
-- Bens Ausleihe ist 'gemahnt', Mahnung über 6.00, Ben geht von 5.00 auf -1.00


-- 2.3 Täglicher Lauf am nächsten Tag
.read taeglich.sql

SELECT COUNT(*) FROM mahnung;
-- +----------+
-- | COUNT(*) |
-- +----------+
-- | 1        |
-- +----------+
-- Keine zweite Mahnung, Ben bleibt bei -1.00


-- 2.4 Ben will ausleihen
INSERT INTO ausleihe (nutzer_id, medium_id) VALUES (2, 1);
-- Runtime error: Guthaben negativ, Ausleihe gesperrt (19)
-- Fehler, weil sein Guthaben negativ ist


-- 2.5 Überfällig, aber genug Guthaben
INSERT INTO ausleihe (nutzer_id, medium_id, startdatum, rueckgabedatum)
VALUES (1, 1, DATE('now', '-30 day'), DATE('now', '-16 day'));

.read taeglich.sql

INSERT INTO ausleihe (nutzer_id, medium_id) VALUES (1, 3);

SELECT * FROM mahnung;
-- +----+-------------+--------+------------+
-- | id | ausleihe_id | betrag |   datum    |
-- +----+-------------+--------+------------+
-- | 1  | 2           | 6      | 2026-11-29 |
-- | 2  | 3           | 6      | 2026-11-29 |
-- +----+-------------+--------+------------+

SELECT name, konto_guthaben FROM nutzer WHERE id = 1;
-- +-------------+----------------+
-- |    name     | konto_guthaben |
-- +-------------+----------------+
-- | Anna Muster | 4              |
-- +-------------+----------------+

SELECT titel, bestand FROM medium;
-- +---------------------------------+---------+
-- |              titel              | bestand |
-- +---------------------------------+---------+
-- | Der Zauberberg                  | 1       |
-- | Programmieren lernen mit Python | 0       |
-- | Digitale Welten                 | 9998    |
-- +---------------------------------+---------+
-- Anna bekommt eine Mahnung (von 10 auf 4), aber sie darf trotzdem ein E-Book ausleihen


-- 3.1 E-Book mit Name, Titel und Dauer
INSERT INTO ebook_ausleihe (name, titel, dauer) VALUES ('Anna Muster', 'Digitale Welten', 7);

SELECT * FROM ausleihe ORDER BY id DESC LIMIT 1;
-- +----+-----------+-----------+------------+----------------+--------+
-- | id | nutzer_id | medium_id | startdatum | rueckgabedatum | status |
-- +----+-----------+-----------+------------+----------------+--------+
-- | 5  | 1         | 3         | 2026-11-29 | 2026-12-06     | aktiv  |
-- +----+-----------+-----------+------------+----------------+--------+

SELECT * FROM ebook_ausleihe;
-- +-------------+-----------------+----------------+-------+
-- |    name     |      titel      | rueckgabedatum | dauer |
-- +-------------+-----------------+----------------+-------+
-- | Anna Muster | Digitale Welten | 2026-12-13     |       |
-- | Anna Muster | Digitale Welten | 2026-12-06     |       |
-- +-------------+-----------------+----------------+-------+
-- Startdatum und Rückgabedatum (heute + 7) sind automatisch ergänzt


-- 3.2 Buch statt E-Book
INSERT INTO ebook_ausleihe (name, titel, dauer) VALUES ('Anna Muster', 'Der Zauberberg', 7);
-- Runtime error: Nutzer oder E-Book nicht gefunden (19)
-- Fehler, "Der Zauberberg" ist kein E-Book


-- 3.3 Unbekannter Nutzer
INSERT INTO ebook_ausleihe (name, titel, dauer) VALUES ('Niemand', 'Digitale Welten', 7);
-- Runtime error: Nutzer oder E-Book nicht gefunden (19)
-- Fehler, "Niemand" gibt es nicht


-- 3.4 Gesperrter Nutzer über die View
INSERT INTO ebook_ausleihe (name, titel, dauer) VALUES ('Ben Beispiel', 'Digitale Welten', 7);
-- Runtime error: Guthaben negativ, Ausleihe gesperrt (19)
-- Fehler, die Sperre aus Teil 2 gilt auch hier

-- 4.1 Ben löschen
DELETE FROM nutzer WHERE id = 2;

SELECT * FROM nutzer;
-- +----+--------------------+----------------+
-- | id |        name        | konto_guthaben |
-- +----+--------------------+----------------+
-- | 1  | Anna Muster        | 4              |
-- | 2  | Geloeschter Nutzer | -1             |
-- +----+--------------------+----------------+

SELECT * FROM ausleihe WHERE nutzer_id = 2;
-- +----+-----------+-----------+------------+----------------+----------+
-- | id | nutzer_id | medium_id | startdatum | rueckgabedatum |  status  |
-- +----+-----------+-----------+------------+----------------+----------+
-- | 2  | 2         | 1         | 2026-10-30 | 2026-11-13     | verloren |
-- +----+-----------+-----------+------------+----------------+----------+

SELECT * FROM mahnung;
-- +----+-------------+--------+------------+
-- | id | ausleihe_id | betrag |   datum    |
-- +----+-------------+--------+------------+
-- | 1  | 2           | 6      | 2026-11-29 |
-- | 2  | 3           | 6      | 2026-11-29 |
-- +----+-------------+--------+------------+
-- Name ist weg, ID bleibt, seine Ausleihe ist 'verloren', die Mahnung bleibt


-- 4.2 Anna löschen
DELETE FROM nutzer WHERE id = 1;

SELECT * FROM ausleihe WHERE nutzer_id = 1;
-- +----+-----------+-----------+------------+----------------+----------+
-- | id | nutzer_id | medium_id | startdatum | rueckgabedatum |  status  |
-- +----+-----------+-----------+------------+----------------+----------+
-- | 1  | 1         | 2         | 2026-11-29 | 2026-12-13     | verloren |
-- | 3  | 1         | 1         | 2026-10-30 | 2026-11-13     | verloren |
-- | 4  | 1         | 3         | 2026-11-29 | 2026-12-13     | verloren |
-- | 5  | 1         | 3         | 2026-11-29 | 2026-12-06     | verloren |
-- +----+-----------+-----------+------------+----------------+----------+

SELECT titel, bestand FROM medium;
-- +---------------------------------+---------+
-- |              titel              | bestand |
-- +---------------------------------+---------+
-- | Der Zauberberg                  | 1       |
-- | Programmieren lernen mit Python | 0       |
-- | Digitale Welten                 | 9997    |
-- +---------------------------------+---------+
-- Alle offenen Ausleihen von Anna sind 'verloren', der Bestand bleibt gleich


-- 5.1 Rückgabe
INSERT INTO nutzer (name, konto_guthaben) VALUES ('Mia Test', 10.00);
INSERT INTO ausleihe (nutzer_id, medium_id) VALUES (3, 1);
UPDATE ausleihe SET status = 'beendet' WHERE nutzer_id = 3 AND status = 'aktiv';

SELECT * FROM ausleihe WHERE nutzer_id = 3;
-- +----+-----------+-----------+------------+----------------+---------+
-- | id | nutzer_id | medium_id | startdatum | rueckgabedatum | status  |
-- +----+-----------+-----------+------------+----------------+---------+
-- | 6  | 3         | 1         | 2026-11-29 | 2026-12-13     | beendet |
-- +----+-----------+-----------+------------+----------------+---------+

SELECT titel, bestand FROM medium WHERE id = 1;
-- +----------------+---------+
-- |     titel      | bestand |
-- +----------------+---------+
-- | Der Zauberberg | 1       |
-- +----------------+---------+
-- Neue Testnutzerin Mia (ID 3), weil Anna und Ben gelöscht sind.
-- Sie leiht "Der Zauberberg" aus (von 1 auf 0) und gibt es zurück (0 auf 1)


-- 5.2 Medium löschen
DELETE FROM medium WHERE id = 2;
-- Runtime error: FOREIGN KEY constraint failed (19)

INSERT INTO medium (titel, typ, bestand) VALUES ('Testbuch', 'buch', 1);
DELETE FROM medium WHERE titel = 'Testbuch';
-- Ein Medium mit Ausleihen kann nicht gelöscht werden wegen dem Fremdschlüssel,
-- ein neues Testbuch ist angelegt und gelöscht


-- 5.3 Gesamtes Log
SELECT aktion, info FROM system_log;
-- +------------------+------------------------------------------------+
-- |      aktion      |                      info                      |
-- +------------------+------------------------------------------------+
-- | AUSLEIHE         | Nutzer mit ID: 1 leiht Medium mit ID: 2        |
-- | AUSLEIHE         | Nutzer mit ID: 2 leiht Medium mit ID: 1        |
-- | MAHNUNG          | Mahnung ueber 6.00 Euro fuer Ausleihe ID: 2    |
-- | AUSLEIHE         | Nutzer mit ID: 1 leiht Medium mit ID: 1        |
-- | MAHNUNG          | Mahnung ueber 6.00 Euro fuer Ausleihe ID: 3    |
-- | AUSLEIHE         | Nutzer mit ID: 1 leiht Medium mit ID: 3        |
-- | AUSLEIHE         | Nutzer mit ID: 1 leiht Medium mit ID: 3        |
-- | NUTZER_GELOESCHT | Nutzer mit ID: 2 anonymisiert                  |
-- | NUTZER_GELOESCHT | Nutzer mit ID: 1 anonymisiert                  |
-- | AUSLEIHE         | Nutzer mit ID: 3 leiht Medium mit ID: 1        |
-- | RUECKGABE        | Nutzer mit ID: 3 gibt Medium mit ID: 1 zurueck |
-- | MEDIUM_GELOESCHT | Medium mit Titel: Testbuch (ID: 4) geloescht   |
-- +------------------+------------------------------------------------+
-- Alles aus den Tests ist protokolliert, abgelehnte Ausleihen nicht


-- 5.4 Auswertung: Einträge pro Aktion
SELECT aktion, COUNT(*) AS anzahl FROM system_log GROUP BY aktion;
-- +------------------+--------+
-- |      aktion      | anzahl |
-- +------------------+--------+
-- | AUSLEIHE         | 6      |
-- | MAHNUNG          | 2      |
-- | MEDIUM_GELOESCHT | 1      |
-- | NUTZER_GELOESCHT | 2      |
-- | RUECKGABE        | 1      |
-- +------------------+--------+


-- 6.1 Mahnung mit 0 Euro
INSERT INTO mahnung (ausleihe_id, betrag) VALUES (2, 0);
-- Runtime error: Mahngebuehr muss groesser als 0 sein (19)


-- 6.2 Mahnung mit negativem Betrag
INSERT INTO mahnung (ausleihe_id, betrag) VALUES (2, -5.00);
-- Runtime error: Mahngebuehr muss groesser als 0 sein (19)


-- 6.3 Mahnung ohne Betrag
INSERT INTO mahnung (ausleihe_id, betrag) VALUES (2, NULL);
-- Runtime error: Mahngebuehr muss groesser als 0 sein (19)

SELECT COUNT(*) FROM mahnung;
-- +----------+
-- | COUNT(*) |
-- +----------+
-- | 2        |
-- +----------+
-- Es gibt weiterhin nur die zwei Mahnungen aus Teil 2


-- 6.4 Mahnung für eine Ausleihe, dass es nicht gibt
INSERT INTO mahnung (ausleihe_id, betrag) VALUES (999, 6.00);
-- Runtime error: FOREIGN KEY constraint failed (19)
-- Fehler durch Fremdschlüssel