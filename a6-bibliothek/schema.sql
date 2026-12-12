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
    id INT
    , audit_index INT
    , tabelle VARCHAR
    , aktion VARCHAR
    , datensatz_id INT
    , alter_wert VARCHAR
    , neuer_wer VARCHAR
    , zeitstempel DATE
    , benutzer
);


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
    id INT
    , audit_index INT
    , tabelle VARCHAR
    , aktion VARCHAR
    , datensatz_id INT
    , alter_wert VARCHAR
    , neuer_wert VARCHAR
    , zeitstempel DATE
    , benutzer VARCHAR
);


-- aufgabe 3 - 2. NF

-- in allen tabellen ist eine spalte index, die teil des
-- gesamtschlüssels ist. alle nichtschlüsselattribute sind nicht voll
-- funktional abhängig von id und index. daher wird index aus allen
-- tabellen entfernt

-- 2. NF erfüllt
CREATE TABLE mitglied (
    id INT
    , vorname VARCHAR
    , nachname VARCHAR
    , email VARCHAR
    , telefon INT
    , straße VARCHAR
    , hausnr INT
    , postleitzahl INT
    , mitglied_set DATE
    , status VARCHAR
    , offene_gebuehren DECIMAL
    , PRIMARY KEY (id)
);

-- 2. NF erfüllt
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

-- alle attribute, die die exemplar_nr betreffen(regalstandort,
-- zustand, verfügbar) sind nicht voll funktional von isbn abhängig
-- buch - exemplar ist eine 1 zu n beziehung, daher wird exemplar
-- in eine neue tabelle ausgegliedert, buchexemplar in buch umbenannt
-- und buch_id als FK bei exemplar hinzugefügt
CREATE TABLE buch (
    isbn INT
    , erscheinungsjahr INT
    , autoren VARCHAR
    , verlagname VARCHAR
    , verlagsort VARCHAR
    , titel VARCHAR
    , kategorie VARCHAR
    , PRIMARY KEY (isbn)
);

-- neu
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
    id INT
    , audit_index INT
    , tabelle VARCHAR
    , aktion VARCHAR
    , datensatz_id INT
    , alter_wert VARCHAR
    , neuer_wert VARCHAR
    , zeitstempel DATE
    , benutzer VARCHAR
);
