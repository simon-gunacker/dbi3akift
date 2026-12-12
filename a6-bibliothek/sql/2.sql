-- aufgabe 2 - erste normalform

-- hinzufügen von hausnummer um atomarität
-- sicherzustellen
CREATE TABLE mitglied (
    id INT
    , mitglied_index INT
    , vorname VARCHAR
    , nachname VARCHAR
    , email VARCHAR
    , telefon INT
    , straße VARCHAR
    , hausnr INT -- neu
    , postleitzahl INT
    , mitglied_set DATE
    , status VARCHAR
    , offene_gebuehren DECIMAL
    , PRIMARY KEY (id, mitglied_index)
);

-- 1. NF erfüllt
CREATE TABLE reservierung (
    id INT
    , res_index INT
    , mitglied_id INT
    , buch_id INT
    , reserviert_am DATE
    , gueltig_bis DATE
    , status VARCHAR
    , PRIMARY KEY (id, res_index)
    , FOREIGN KEY (mitglied_id)
        REFERENCES mitglied(id)
    , FOREIGN KEY (buch_id)
        REFERENCES buch(id)
);

CREATE TABLE ausleihe (
    id INT
    , ausleihe_index INT
    , mitglied_id INT
    , buch_id INT
    , ausleihdatum DATE
    , faelligkeitsdatum DATE
    , rueckgabedatum DATE
    , mahngebuehr DECIMAL
    , bearbeiter_name VARCHAR
    , bearbeiter_abteilung VARCHAR
    , PRIMARY KEY (id, ausleihe_index)
    , FOREIGN KEY (mitglied_id)
        REFERENCES mitglied(id)
    , FOREIGN KEY (buch_id)
        REFERENCES buch(id)
);

-- autoren verletzt atomarität bzw. wäre
-- eine wiederholungsgruppe - kardinalität - m to n daher
-- zwischentabelle nötig
--
-- wenn man davon ausgeht, dass ein buch mehrere kategorien hat ist
-- die spalte kategorie nicht atomar
CREATE TABLE buchexemplar (
    isbn INT
    , buch_index INT
    , exemplar_nr INT
    , erscheinungsjahr INT
    , autoren VARCHAR
    , verlagname VARCHAR
    , verlagsort VARCHAR
    , titel VARCHAR
    , regalstandort VARCHAR
    , zustand VARCHAR
    , verfügbar VARCHAR
    , PRIMARY KEY (buch_index, isbn, exemplar_nr)
);

CREATE TABLE kategorie (
    id INT PRIMARY KEY
    , name VARCHAR
);

-- neu
CREATE TABLE buch_kategorie (
    buch_id INT
    , kategorie_id INT
    , PRIMARY KEY (buch_id, kategorie_id)
    , FOREIGN KEY (buch_id)
        REFERENCES buchexemplar(id)
    , FOREIGN KEY (kategorie_id)
        REFERENCES kategorie(id)
);

--neu
CREATE TABLE buch_autor (
    autor_id INT
    , buch_id INT
    , PRIMARY KEY (autor_id, buch_id)
    , FOREIGN KEY (buch_id)
        REFERENCES buchexemplar(isbn)
    , FOREIGN KEY (autor_id)
        REFERENCES autor(id)
);

--neu
CREATE TABLE autor (
    id INT
    , name VARCHAR
);

CREATE TABLE audit_log (
    id INT PRIMARY KEY
    , audit_index INT
    , tabelle VARCHAR
    , aktion VARCHAR
    , datensatz_id INT
    , alter_wert VARCHAR
    , neuer_wert VARCHAR
    , zeitstempel DATE
    , benutzer VARCHAR
);
