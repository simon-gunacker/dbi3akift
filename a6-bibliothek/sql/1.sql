-- Aufgabe 1

CREATE TABLE mitglied (
    id INT
    , mitglied_index INT
    , vorname VARCHAR
    , nachname VARCHAR
    , email VARCHAR
    , telefon INT
    , straße VARCHAR
    , postleitzahl INT
    , mitglied_set DATE
    , status VARCHAR
    , offene_gebuehren DECIMAL
    , PRIMARY KEY (id, mitglied_index)
);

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

CREATE TABLE buchexemplar (
    isbn INT
    , buch_index INT
    , exemplar_nr INT
    , erscheinungsjahr INT
    , autoren VARCHAR
    , verlagname VARCHAR
    , verlagsort VARCHAR
    , titel VARCHAR
    , kategorie VARCHAR
    , regalstandort VARCHAR
    , zustand VARCHAR
    , verfügbar VARCHAR
    , PRIMARY KEY (buch_index, isbn, exemplar_nr)
);

CREATE TABLE audit_log (
    id INT PRIMARY KEY
    , audit_index INT
    , tabelle VARCHAR
    , aktion VARCHAR
    , datensatz_id INT
    , alter_wert VARCHAR
    , neuer_wer VARCHAR
    , zeitstempel DATE
    , benutzer
);
