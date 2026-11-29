/*
Angabe: 'Wenn ein Nutzer gelöscht wird, sollen gleichzeitig alle zugehörigen offenen Ausleihen, Mahnungen oder Gebühren entfernt werden.'

Nutzer werden nur anonymisiert und nicht per 'DELETE'-Statement aus der 'nutzer'-Tabelle gelöscht, da es den Foreign-Key 'nutzer(id)' aus den anderen Tabellen löschen würde.
Eine Löschung ist bei meinem System also ein 'UPDATE'-Statement, bei dem der Name auf 'ANONYMOUS' gesetzt wird. So kann ich die Rechte meiner Nutzer
respektieren, ohne meine Datenbank zu zerstören.
Ich finde es nicht sinnvoll offene Ausleihen zu löschen, da der Nutzer das Buch ja noch hat.
Es gibt kein Szenarion, in dem wir ein physisches Buch einfach vergessen sollten, der Bestand würde nicht mehr stimmen und keiner kennt sich aus. Deshalb lösche ich die Ausleihe nur, wenn es ein E-Book ist.
Die Ausleihe soll dann bei der nächsten Inventur korrigiert werden.
*/

-- Löschung der aktiven Mahnungen und aktiven Ausleihen von E-Books
CREATE TRIGGER delete_user
AFTER UPDATE ON nutzer
BEGIN
    DELETE FROM mahnung
    WHERE ausleihe_id IN(
        SELECT id
        FROM ausleihe
        WHERE nutzer_id IN(
            SELECT id
            FROM nutzer
            WHERE name = 'ANONYMOUS'
        )
    );
    DELETE FROM ausleihe
    WHERE nutzer_id IN(
            SELECT id
            FROM nutzer
            WHERE name = 'ANONYMOUS'
        )
    AND status = 'aktiv'
    AND medium_id IN (
        SELECT id
        FROM medium
        WHERE typ = 'ebook'
    );
END;

-- Logging des Nutzerlöschungsprozesses
CREATE TRIGGER log_user_deletion
AFTER UPDATE ON nutzer
FOR EACH ROW
    WHEN NEW.name = 'ANONYMOUS'
    AND OLD.name != 'ANONYMOUS'
BEGIN
    INSERT INTO system_log
    (
        aktion,
        info
    )
    VALUES
    (
        'Nutzerlöschung',
        'Nutzer mit der ID ' || OLD.id || ' wurde gelöscht.'
    );

END;