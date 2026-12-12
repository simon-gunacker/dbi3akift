-- aufgabe 4 - 3. NF

-- postleitzahl hängt transitiv von straße und Hausnr. ab, daher
--  wird die PLZ aus der tabelle herausgelöst und plz_id an mitglied
-- als FK angehängt
CREATE TABLE mitglied (
    id INT
    , vorname VARCHAR
    , nachname VARCHAR
    , email VARCHAR
    , telefon INT
    , straße VARCHAR
    , hausnr INT
    , plz_id INT
    , mitglied_set DATE
    , status VARCHAR
    , offene_gebuehren DECIMAL
    , PRIMARY KEY (id)
    , FOREIGN KEY (plz_id)
        REFERENCES postleitzahl(id)
);

-- neu
CREATE TABLE postleitzahl (
    id INT PRIMARY KEY
    , plz INT
);

CREATE TABLE reservierung (
    id INT
    , mitglied_id INT
    , buch_id INT
    , reserviert_am DATE
    , gueltig_bis DATE
    , status VARCHAR
    , PRIMARY KEY (id)
    , FOREIGN KEY (mitglied_id)
        REFERENCES mitglied(id)
    , FOREIGN KEY (buch_id)
        REFERENCES buch(id)
);

CREATE TABLE ausleihe (
    id INT
    , mitglied_id INT
    , buch_id INT
    , ausleihdatum DATE
    , faelligkeitsdatum DATE
    , rueckgabedatum DATE
    , mahngebuehr DECIMAL
    , bearbeiter_name VARCHAR
    , bearbeiter_abteilung VARCHAR
    , PRIMARY KEY (id)
    , FOREIGN KEY (mitglied_id)
        REFERENCES mitglied(id)
    , FOREIGN KEY (buch_id)
        REFERENCES buch(id)
);

CREATE TABLE buch (
    isbn INT
    , titel VARCHAR
    , erscheinungsjahr INT
    , autoren VARCHAR
    , verlagname VARCHAR
    , verlagsort VARCHAR
    , kategorie VARCHAR
    , PRIMARY KEY (isbn)
);

CREATE TABLE kategorie (
    id INT PRIMARY KEY
    , name VARCHAR
);

CREATE TABLE buch_kategorie (
    buch_id INT
    , kategorie_id INT
    , PRIMARY KEY (buch_id, kategorie_id)
    , FOREIGN KEY (buch_id)
        REFERENCES buchexemplar(id)
    , FOREIGN KEY (kategorie_id)
        REFERENCES kategorie(id)
);


CREATE TABLE exemplar (
    id INT PRIMARY KEY
    , regalstandort VARCHAR
    , zustand VARCHAR
    , verfügbar VARCHAR
    , buch_id INT
    , FOREIGN KEY (buch_id)
        REFERENCES buch(id)
);

CREATE TABLE buch_autor (
    autor_id INT
    , buch_id INT
    , PRIMARY KEY (autor_id, buch_id)
    , FOREIGN KEY (buch_id)
        REFERENCES buchexemplar(isbn)
    , FOREIGN KEY (autor_id)
        REFERENCES autor(id)
);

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
