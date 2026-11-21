CREATE TRIGGER check_bestand
BEFORE INSERT IN ausleihe
WHEN (SELECT bestand FROM medium WHERE id = NEW.medium_id) <= 0
BEGIN
    RAISE(ABORT, 'bestand leer')
END;

CREATE TRIGGER update_bestand
AFTER INSERT IN ausleihe
BEGIN
UPDATE medium SET bestand = bestand - 1 WHERE id = NEW.medium_id
END;


