-- Annahme: 
-- Ein Skipt setzt ueberfaellige Ausleihen auf 'gemahnt'
-- Trigger koennen nicht auf Zeit reagieren!!

/*
UPDATE ausleihe
SET status = 'gemahnt'
WHERE status = 'aktiv'
AND rueckgabedatum < DATE('now')
;
*/

-- Annahme: Mahngebuehr = 5Eur
CREATE TRIGGER trg_ueberfaellig
AFTER UPDATE OF status ON ausleihe
WHEN NEW.status = 'gemahnt'
AND OLD.status = 'aktiv'
BEGIN
    INSERT INTO mahnung (ausleihe_id, betrag)
    VALUES (NEW.id, 5.00);
END;

-- Wenn eine neue mahnung erfasst wird, muss der betrag vom 
-- Guthaben abgezogen werden und ein system_log erfasst werden
CREATE TRIGGER trg_mahnung_guthaben
AFTER INSERT ON mahnung
BEGIN
    UPDATE nutzer
    SET konto_guthaben = konto_guthaben - NEW.betrag
    WHERE id = (SELECT nutzer_id
                FROM ausleihe
                WHERE id = NEW.ausleihe_id);
    INSERT INTO system_log (aktion, info)
     VALUES ('mahnung',
            -- string concatination wie in python
            'Mahnung ueber ' || NEW.betrag || ' Euro fuer Ausleihe ' || NEW.ausleihe_id);
END;

-- Ist das Guthaben eines Kunden negativ, darf keine neue
-- Ausleihe gemacht werden
-- SELECT RAISE (ABOURT, ...) beendet den Befehl der den trigger
-- ausgeloest hat, und returned einen error
CREATE TRIGGER trg_sperre
BEFORE INSERT ON ausleihe
WHEN (SELECT konto_guthaben
        FROM nutzer
        WHERE id = NEW.nutzer_id) < 0
BEGIN
    SELECT RAISE(ABORT, 'Nutzer ist gesperrt: Guthaben negativ');
END;