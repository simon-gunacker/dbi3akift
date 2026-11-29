CREATE TRIGGER trg_kein_neg_mahnung
BEFORE INSERT ON mahnung
WHEN NEW.betrag IS NULL
OR NEW.betrag <= 0
BEGIN
    SELECT RAISE(ABORT, 'Mahngebuehren muessen groesser als 0 sein');
END;


