.headers on
.mode column
--ausganszustand:
SELECT id, titel, typ, bestand FROM medium;
-- id  titel                            typ    bestand
-- --  -------------------------------  -----  -------
-- 1   Der Zauberberg                   buch   3      
-- 2   Programmieren lernen mit Python  buch   1      
-- 3   Digitale Welten                  ebook  9999   

--test ausleihe
INSERT INTO ausleihe (nutzer_id, medium_id) VALUES (1, 2);

--bestand prüfen
SELECT id, titel, bestand FROM medium WHERE id = 2;
-- id  titel                            bestand
-- --  -------------------------------  -------
-- 2   Programmieren lernen mit Python  0      

--test ausleihe mit 0
INSERT INTO ausleihe (nutzer_id, medium_id) VALUES (2, 2);
--Runtime error: Kein Bestand vorhanden (19)


-- 1. Ausleihe 1 beenden 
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
-- sqlite> 

--Mahnungen
INSERT INTO mahnung (ausleihe_id, betrag) VALUES (1, 0);
--Runtime error: CHECK constraint failed: betrag > 0 (19)

INSERT INTO mahnung (ausleihe_id, betrag) VALUES (1, -3.50);
--INSERT INTO mahnung (ausleihe_id, betrag) VALUES (1, -3.50);

--E-Book über View
INSERT INTO ebook_ausleihe (nutzername, titel, dauer)
VALUES ('Anna Muster', 'Digitale Welten', 14);

SELECT * FROM ausleihe ORDER BY id DESC;

-- id  nutzer_id  medium_id  startdatum  rueckgabedatum  status 
-- --  ---------  ---------  ----------  --------------  -------
-- 2   1          3          2026-11-29  2026-12-13      aktiv  
-- 1   1          2          2026-11-29  2026-12-13      beendet

--Nutzer löschen

DELETE FROM nutzer WHERE id = 2;
SELECT * FROM ausleihe WHERE nutzer_id = 2;
-- 
SELECT * FROM mahnung;
-- 
SELECT * FROM system_log;

-- id  aktion              info                       datum              
-- --  ------------------  -------------------------  -------------------
-- 1   AUSLEIHE_NEU        ausleihe_id=1              2026-11-29 12:28:30
-- 2   AUSLEIHE_RUECKGABE  ausleihe_id=1              2026-11-29 12:30:32
-- 3   AUSLEIHE_NEU        ausleihe_id=2              2026-11-29 15:10:03
-- 4   NUTZER_GELOESCHT    ID: 2, Name: Ben Beispiel  2026-11-29 15:14:08

---MAhnung Guthaben und Sperre

-- INSERT INTO nutzer (name, konto_guthaben)
-- VALUES ('Ben Beispiel', 5.00);

INSERT INTO ausleihe (nutzer_id, medium_id, startdatum, rueckgabedatum, status)
VALUES (3, 1, DATE('now', '-20 day'), DATE('now', '-5 day'), 'aktiv');

UPDATE ausleihe
SET status = 'gemahnt'
WHERE status = 'aktiv'
  AND DATE(rueckgabedatum) < DATE('now');

SELECT id, name, konto_guthaben FROM nutzer WHERE name = 'Ben Beispiel';
-- id  name          konto_guthaben     
-- --  ------------  -------------------
-- 3   Ben Beispiel  -0.0999999999999996
SELECT * FROM mahnung;
-- id  ausleihe_id  betrag  datum     
-- --  -----------  ------  ----------
-- 1   3            5.1     2026-11-29
SELECT * FROM ausleihe WHERE nutzer_id = 3;
-- id  nutzer_id  medium_id  startdatum  rueckgabedatum  status 
-- --  ---------  ---------  ----------  --------------  -------
-- 3   3          1          2026-11-09  2026-11-24      gemahnt

-->falsches ergebnis trigger sperrung angepasst 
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
INSERT INTO ausleihe (nutzer_id, medium_id) VALUES (4, 1);
-- Runtime error: Nutzer ist gesperrt (19)

--nur mahnung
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


INSERT INTO ausleihe (nutzer_id, medium_id) VALUES (1, 3);

id  nutzer_id  medium_id  startdatum  rueckgabedatum  status  
-- --  ---------  ---------  ----------  --------------  --------
-- 1   1          2          2026-11-29  2026-12-13      beendet 
-- 2   1          3          2026-11-29  2026-12-13      aktiv   
-- 4   4          1          2026-11-09  2026-11-24      gesperrt
-- 5   1          1          2026-11-09  2026-11-24      gemahnt 
-- 6   1          3          2026-11-29  2026-12-13      aktiv   
