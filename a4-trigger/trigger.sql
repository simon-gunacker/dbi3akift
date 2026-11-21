/* Aufgabe 1 */

CREATE TRIGGER check_bestand
BEFORE INSERT ON ausleihe
BEGIN
    SELECT CASE
    WHEN (SELECT bestand FROM medium WHERE id = NEW.medium_id) <= 0 THEN
    RAISE(ABORT, 'bestand leer')

    WHEN (SELECT konto_guthaben FROM nutzer WHERE id = NEW.nutzer_id) < 0 THEN RAISE (ABORT, 'Nutzer gesperrt')

    END;
END;

CREATE TRIGGER update_bestand
AFTER INSERT ON ausleihe
BEGIN
UPDATE medium SET bestand = bestand - 1 WHERE id = NEW.medium_id;
END;


/* Aufgabe 2 */

CREATE TRIGGER mahnung
AFTER UPDATE OF status ON ausleihe
WHEN OLD.status = 'aktiv' AND NEW.status = 'gemahnt'
BEGIN
    INSERT INTO mahnung(ausleihe_id, betrag) VALUES (NEW.id, 2.00);
    UPDATE nutzer SET konto_guthaben = konto_guthaben - 2.00 WHERE id = NEW.nutzer_id;
END;


CREATE TRIGGER rückgabe
AFTER UPDATE OF status ON ausleihe
WHEN OLD.status = 'aktiv' AND NEW.Status = 'beendet'
BEGIN
    UPDATE medium SET bestand = bestand + 1 WHERE id = NEW.medium_id
    UPDATE nutzer SET konto_guthaben = konto_guthaben + 2.00 WHERE id = NEW.nutzer_id;
END;

/* Aufgabe 3 */



