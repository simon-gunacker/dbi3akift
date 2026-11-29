CREATE VIEW v_ebook_ausleihe AS
SELECT n.name AS nutzername, m.titel, 1 AS dauer_tage
FROM nutzer n, medium m
-- 1=0 -> IMMER FALSCH! View dient als eingabemaske fuer trigger
WHERE 1 = 0
;

CREATE TRIGGER trg_ebook_ausleihe
INSTEAD OF INSERT ON v_ebook_ausleihe
BEGIN
    -- wenn e-book nicht existiert:
    SELECT RAISE(ABORT, 'E-Book nicht gefunden')
    WHERE NOT EXISTS    (SELECT 1
                        FROM medium
                        WHERE titel = NEW.titel
                        AND typ = 'ebook');
    INSERT INTO ausleihe (nutzer_id, medium_id, rueckgabedatum)
    SELECT n.id, m.id, DATE('now', '+' || NEW.dauer_tage || ' day')
    FROM nutzer n
    JOIN medium m ON m.typ = 'ebook'
    WHERE n.name = NEW.nutzername
    AND m.titel = NEW.titel;
END;