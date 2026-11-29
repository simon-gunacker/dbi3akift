CREATE TRIGGER trg_medium_loeschen
AFTER DELETE ON medium
BEGIN
    INSERT INTO system_log (aktion, info)
    VALUES ('medium_geloescht',
            'Medium ' || OLD.id || ' (' || OLD.titel || ') geloescht');
END;

CREATE TRIGGER trg_nutzer_loeschen
-- nach loeschung kein verweis mehr auf mahnung etc.
BEFORE DELETE ON nutzer
BEGIN
    -- zuerst mahnungen (zeigen auf ausleihe)
    DELETE FROM mahnung
    WHERE ausleihe_id IN (SELECT id
                          FROM ausleihe
                          WHERE nutzer_id = OLD.id);
    -- dann die ausleihen (zeigen auf nutzer)
    DELETE FROM ausleihe
    WHERE nutzer_id = OLD.id;
    -- logging
    INSERT INTO system_log (aktion, info)
    VALUES ('nutzer_geloescht',
            'Nutzer ' || OLD.id || ' (' || OLD.name || ') inkl. Ausleihen und Mahnungen geloescht');
END;
