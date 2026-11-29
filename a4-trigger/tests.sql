PRAGMA foreign_keys = ON;

-- AUFGABE 1
-- Ausleihe
INSERT INTO ausleihe (nutzer_id, medium_id) VALUES (1, 2);  -- OK, Python-Buch: Bestand 1 → 0
INSERT INTO ausleihe (nutzer_id, medium_id) VALUES (2, 2);  -- Fehler: nicht verfügbar
INSERT INTO ausleihe (nutzer_id, medium_id) VALUES (1, 99); -- Fehler: Medium existiert nicht
SELECT id, titel, bestand FROM medium;
/*
Runtime error near line 6: Medium nicht verfügbar (19)
Runtime error near line 7: Medium nicht verfügbar (19)

id  titel                            bestand
--  -------------------------------  -------
1   Der Zauberberg                   3
2   Programmieren lernen mit Python  0
3   Digitale Welten                  9999
*/

-- Rückgabe
INSERT INTO ausleihe (nutzer_id, medium_id) VALUES (2,1);

UPDATE ausleihe SET status='beendet' WHERE id=1;    -- aktiv -> beendet: Bestand +1
UPDATE ausleihe SET status='gemahnt' WHERE id=2;    -- aktiv -> gemahnt: Bestand bleibt gleich (erzeugt Mahnung 1, siehe AUFGABE 2)
UPDATE ausleihe SET status='beendet' WHERE id=2;    -- gemahnt -> beendet: Bestand +1
UPDATE ausleihe SET status='beendet' WHERE id=1;    -- beendet -> beendet: Bestand bleibt gleich

SELECT * FROM ausleihe;
/*
id  nutzer_id  medium_id  startdatum  rueckgabedatum  status
--  ---------  ---------  ----------  --------------  -------
1   1          2          2026-11-29  2026-12-13      beendet
2   2          1          2026-11-29  2026-12-13      beendet
*/

-- AUFGABE 5
SELECT * FROM system_log;
/*
id  aktion     info                                       datum
--  ---------  -----------------------------------------  -------------------
1   ausleihe   Ausleihe 1 Nutzer 1 leiht Medium 2         2026-11-29 20:34:27
2   ausleihe   Ausleihe 2 Nutzer 2 leiht Medium 1         2026-11-29 20:34:27
3   rueckgabe  Ausleihe 1 Nutzer 1 gibt Medium 2 zurück.  2026-11-29 20:34:27
4   gemahnt    Mahnung 1 zu Ausleihe 2: 3.5 €             2026-11-29 20:34:27
5   rueckgabe  Ausleihe 2 Nutzer 2 gibt Medium 1 zurück.  2026-11-29 20:34:27
*/

-- AUFGABE 6
INSERT INTO mahnung (ausleihe_id, betrag) VALUES (1, 0);   -- erwartet: Fehler
INSERT INTO mahnung (ausleihe_id, betrag) VALUES (1, -5);  -- erwartet: Fehler
INSERT INTO mahnung (ausleihe_id, betrag) VALUES (1, 2.5); -- erwartet: OK, Mahnung 2, Anna: Guthaben 10 → 7,50
SELECT * FROM mahnung;

/*
Runtime error near line 49: Mahngebühren kleiner oder gleich 0€ (19)
Runtime error near line 50: Mahngebühren kleiner oder gleich 0€ (19)

id  ausleihe_id  betrag  datum
--  -----------  ------  ----------
1   2            3.5     2026-11-29
2   1            2.5     2026-11-29
*/

UPDATE mahnung SET betrag = 0 WHERE id = 2;   -- erwartet: Fehler
UPDATE mahnung SET betrag = 3 WHERE id = 2;   -- erwartet: OK
SELECT * FROM mahnung;

/*
Runtime error near line 64: Mahngebühren kleiner oder gleich 0€ (19)

id  ausleihe_id  betrag  datum
--  -----------  ------  ----------
1   2            3.5     2026-11-29
2   1            3       2026-11-29
*/

-- AUFGABE 2
-- Ben hat nach Mahnung 1 (aus AUFGABE 1) nur noch 1,50 €
SELECT * FROM nutzer;
/*
id  name          konto_guthaben
--  ------------  --------------
1   Anna Muster   7.5
2   Ben Beispiel  1.5
*/

INSERT INTO ausleihe (nutzer_id, medium_id) VALUES (2, 3);  -- OK, Ausleihe 3, Guthaben noch positiv
UPDATE ausleihe SET status='gemahnt' WHERE id=3;            -- erwartet: Mahnung 3, Ben: Guthaben 1,50 → -2,00
UPDATE ausleihe SET status='gemahnt' WHERE id=3;            -- erwartet: keine weitere Mahnung
INSERT INTO ausleihe (nutzer_id, medium_id) VALUES (2, 3);  -- erwartet: Fehler, Ben gesperrt

SELECT * FROM nutzer;
/*
Runtime error near line 90: Gesperrter Nutzer (19)

id  name          konto_guthaben
--  ------------  --------------
1   Anna Muster   7.5
2   Ben Beispiel  -2
*/

SELECT * FROM mahnung;
/*
id  ausleihe_id  betrag  datum
--  -----------  ------  ----------
1   2            3.5     2026-11-29
2   1            3       2026-11-29
3   3            3.5     2026-11-29
*/

-- AUFGABE 4
-- Ben hat eine beendete (2) und eine gemahnte Ausleihe (3) samt Mahnungen 1 und 3,
-- Anna behält Ausleihe 1 und Mahnung 2
DELETE FROM nutzer WHERE id = 2;                            -- erwartet: OK, Ben samt Ausleihen 2 + 3 und Mahnungen 1 + 3 weg

SELECT * FROM nutzer;      -- erwartet: nur Anna
/*
id  name         konto_guthaben
--  -----------  --------------
1   Anna Muster  7.5
*/

SELECT * FROM ausleihe;    -- erwartet: nur Ausleihe 1 (Anna)
/*
id  nutzer_id  medium_id  startdatum  rueckgabedatum  status
--  ---------  ---------  ----------  --------------  -------
1   1          2          2026-11-29  2026-12-13      beendet
*/

SELECT * FROM mahnung;     -- erwartet: nur Mahnung 2 (Anna)
/*
id  ausleihe_id  betrag  datum
--  -----------  ------  ----------
2   1            3       2026-11-29
*/

SELECT id, titel, bestand FROM medium;  -- erwartet: Digitale Welten bleibt bei 9998 (Ausleihe aufgegeben)
/*
id  titel                            bestand
--  -------------------------------  -------
1   Der Zauberberg                   3
2   Programmieren lernen mit Python  1
3   Digitale Welten                  9998
*/

-- AUFGABE 5: Löschen von Medien
DELETE FROM medium WHERE id = 2;                            -- erwartet: Fehler (FK), Python-Buch hat Ausleihe 1

INSERT INTO medium (titel, typ, bestand) VALUES ('Testbuch', 'buch', 1);
DELETE FROM medium WHERE titel = 'Testbuch';                -- erwartet: OK, wird geloggt

SELECT id, titel, bestand FROM medium;
/*
Runtime error near line 147: FOREIGN KEY constraint failed (19)

id  titel                            bestand
--  -------------------------------  -------
1   Der Zauberberg                   3
2   Programmieren lernen mit Python  1
3   Digitale Welten                  9998
*/

SELECT * FROM system_log;
/*
id  aktion            info                                       datum
--  ----------------  -----------------------------------------  -------------------
1   ausleihe          Ausleihe 1 Nutzer 1 leiht Medium 2         2026-11-29 20:34:27
2   ausleihe          Ausleihe 2 Nutzer 2 leiht Medium 1         2026-11-29 20:34:27
3   rueckgabe         Ausleihe 1 Nutzer 1 gibt Medium 2 zurück.  2026-11-29 20:34:27
4   gemahnt           Mahnung 1 zu Ausleihe 2: 3.5 €             2026-11-29 20:34:27
5   rueckgabe         Ausleihe 2 Nutzer 2 gibt Medium 1 zurück.  2026-11-29 20:34:27
6   gemahnt           Mahnung 2 zu Ausleihe 1: 2.5 €             2026-11-29 20:34:27
7   ausleihe          Ausleihe 3 Nutzer 2 leiht Medium 3         2026-11-29 20:34:27
8   gemahnt           Mahnung 3 zu Ausleihe 3: 3.5 €             2026-11-29 20:34:27
9   nutzer_geloescht  Nutzer 2 gelöscht                          2026-11-29 20:34:27
10  medium_geloescht  Medium 4 gelöscht                          2026-11-29 20:34:27
*/
