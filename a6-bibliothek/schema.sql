-- Bibliothek Datenbank (Endstand nach 3NF)
-- Die Zwischenschritte sind in den .png Dateien
--
-- 1NF: keine mehrwertigen Felder
--   autoren waren mehrere Namen in einem Feld:
--     autor(autor_id PK, vorname, nachname)
--   zwischentabelle n:m relation:
--     buchexemplar_autor(isbn PK FK, exemplar_nr PK FK, exemplar_idx PK FK, autor_id PK FK)
--   laut Aufgabe 7 kann eine Ausleihe mehrere Bearbeiter haben:
--     ausleihe_bearbeiter(ausleihe_id PK FK, ausleihe_idx PK FK, bearbeiter_vorname PK, bearbeiter_nachname PK, bearbeiter_abt)
--   strasse -> strasse, hausnummer (atomar)
--
-- 2NF: keine Abhängigkeit von nur einem Teil des PK index aus allen PKs entfernt, die ID allein reicht
--   titel, kategorie, verlag, jahr hängen nur von der isbn ab:
--     buch(isbn PK, titel, kategorie, verlagsname, verlagsort, erscheinungsjahr)
--     buchexemplar(isbn PK FK, exemplar_nr PK, regalstandort, zustand, verfuegbar)
--     buchexemplar_autor -> buch_autor(isbn PK FK, autor_id PK FK)
--   abteilung hängt nur vom Bearbeiter ab:
--     mitarbeiter(mitarbeiter_id PK, vorname, nachname, abteilung)
--     ausleihe_bearbeiter -> ausleihe_mitarbeiter(ausleihe_id PK FK, mitarbeiter_id PK FK)
--   reservierung verweist auf buch statt auf ein Exemplar
--
-- 3NF: keine transitiven Abhängigkeiten
--   plz -> ort:              ort(plz PK, ort), mitglied bekommt plz FK
--   verlagsname -> verlagsort: verlag(verlag_id PK, name, ort), buch bekommt verlag_id FK
--   verfuegbar und offene_gebuehren entfernt (berechenbar), dafür gebuehr_bezahlt
--   buchexemplar bekommt exemplar_id als PK, (isbn, exemplar_nr) bleibt UNIQUE

PRAGMA foreign_keys = ON;

-- Tabellen aus dem Entwurf

-- index entfernt, Ort in eigene Tabelle, offene Gebühren entfernt
CREATE TABLE mitglied (
    mitglied_id   INTEGER PRIMARY KEY,
    vorname       TEXT NOT NULL,
    nachname      TEXT NOT NULL,
    strasse       TEXT,
    hausnummer    TEXT,
    plz           TEXT REFERENCES ort(plz),
    telefon       TEXT,
    email         TEXT,
    mitglied_seit TEXT,
    status        TEXT
);

-- Buchdaten in Tabelle buch, verfügbar entfernt
CREATE TABLE buchexemplar (
    exemplar_id   INTEGER PRIMARY KEY,
    isbn          TEXT    NOT NULL REFERENCES buch(isbn),
    exemplar_nr   INTEGER NOT NULL,
    regalstandort TEXT,
    zustand       TEXT,
    UNIQUE (isbn, exemplar_nr)
);

-- Bearbeiter in eigene Tabelle
CREATE TABLE ausleihe (
    ausleihe_id       INTEGER PRIMARY KEY,
    mitglied_id       INTEGER NOT NULL REFERENCES mitglied(mitglied_id),
    exemplar_id       INTEGER NOT NULL REFERENCES buchexemplar(exemplar_id),
    ausleihdatum      TEXT NOT NULL,
    faelligkeitsdatum TEXT NOT NULL,
    rueckgabedatum    TEXT,
    mahngebuehr       REAL,
    gebuehr_bezahlt   INTEGER
);

-- reserviert wird ein Buch, nicht ein Exemplar
CREATE TABLE reservierung (
    reservierung_id INTEGER PRIMARY KEY,
    mitglied_id     INTEGER NOT NULL REFERENCES mitglied(mitglied_id),
    isbn            TEXT    NOT NULL REFERENCES buch(isbn),
    reserviert_am   TEXT NOT NULL,
    gueltig_bis     TEXT,
    status          TEXT
);

-- keine Fremdschlüssel, damit das Protokoll bleibt
CREATE TABLE t_auditlog (
    log_id       INTEGER PRIMARY KEY,
    tabelle      TEXT NOT NULL,
    aktion       TEXT NOT NULL,
    datensatz_id TEXT,
    alter_wert   TEXT,
    neuer_wert   TEXT,
    zeitstempel  TEXT NOT NULL,
    benutzer     TEXT
);

-- 1NF

-- Autoren waren mehrere Namen in einem Feld
CREATE TABLE autor (
    autor_id INTEGER PRIMARY KEY,
    vorname  TEXT,
    nachname TEXT NOT NULL
);

-- 2NF

-- Titel, Verlag usw. hängen nur von der ISBN ab
CREATE TABLE buch (
    isbn             TEXT PRIMARY KEY,
    titel            TEXT NOT NULL,
    kategorie        TEXT,
    erscheinungsjahr INTEGER,
    verlag_id        INTEGER REFERENCES verlag(verlag_id)
);

-- Autoren gehören zum Buch, nicht zum Exemplar
CREATE TABLE buch_autor (
    isbn     TEXT    NOT NULL REFERENCES buch(isbn),
    autor_id INTEGER NOT NULL REFERENCES autor(autor_id),
    PRIMARY KEY (isbn, autor_id)
);

-- Abteilung hängt nur vom Mitarbeiter ab
CREATE TABLE mitarbeiter (
    mitarbeiter_id INTEGER PRIMARY KEY,
    vorname        TEXT NOT NULL,
    nachname       TEXT NOT NULL,
    abteilung      TEXT
);

-- eine Ausleihe kann mehrere Mitarbeiter haben
CREATE TABLE ausleihe_mitarbeiter (
    ausleihe_id    INTEGER NOT NULL REFERENCES ausleihe(ausleihe_id),
    mitarbeiter_id INTEGER NOT NULL REFERENCES mitarbeiter(mitarbeiter_id),
    PRIMARY KEY (ausleihe_id, mitarbeiter_id)
);

-- 3NF

-- Ort hängt von der PLZ ab
CREATE TABLE ort (
    plz TEXT PRIMARY KEY,
    ort TEXT NOT NULL
);

-- Verlagsort hängt vom Verlag ab
CREATE TABLE verlag (
    verlag_id INTEGER PRIMARY KEY,
    name      TEXT NOT NULL,
    ort       TEXT
);
