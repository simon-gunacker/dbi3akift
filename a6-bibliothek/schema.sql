/* Probleme mit dem Lösungsvorschlag der Angabe:
1. Jede Tabelle beinhaltet eine "zweite ID" namens Index, was bedeutet, dass jeder Primärschlüssel zusammengesetzt ist.
Dieser Index hat überhaupt keinen nutzen, da er die gleiche Aufgabe wie ID erfüllt.
2. Bearbeiter, Autoren, etc. brauchen eine eigene Tabelle

*/

PRAGMA foreign_keys = ON;


-- 3NF: PLZ -> Ort ist eine transitive Abhängigkeit, daher eigene Tabelle
CREATE TABLE ort (
    plz TEXT PRIMARY KEY,
    ort TEXT NOT NULL
);

CREATE TABLE mitglied (
    mitglied_id      INTEGER PRIMARY KEY AUTOINCREMENT,
    vorname          TEXT NOT NULL,
    nachname         TEXT NOT NULL,
    email            TEXT UNIQUE,
    telefon          TEXT,
    strasse          TEXT,
    plz              TEXT,
    mitglied_seit    TEXT NOT NULL DEFAULT (DATE('now')),
    status           TEXT NOT NULL DEFAULT 'aktiv',
    offene_gebuehren REAL NOT NULL DEFAULT 0,
    FOREIGN KEY (plz) REFERENCES ort(plz)
);

-- 3NF: Name/Abteilung hängen vom Bearbeiter ab, nicht von der Ausleihe
CREATE TABLE bearbeiter (
    bearbeiter_id INTEGER PRIMARY KEY AUTOINCREMENT,
    vorname       TEXT NOT NULL,
    nachname      TEXT NOT NULL,
    abteilung     TEXT,
    email         TEXT UNIQUE,
    telefon       TEXT,
    strasse       TEXT,
    plz           TEXT,
    FOREIGN KEY (plz) REFERENCES ort(plz)
);

-- 3NF: Verlagsname -> Verlagsort, daher eigene Tabelle
CREATE TABLE verlag (
    verlag_id   INTEGER PRIMARY KEY AUTOINCREMENT,
    verlagsname TEXT NOT NULL,
    verlagsort  TEXT
);

-- 1NF: "Autoren" war mehrwertig, daher eigene Tabelle + Zwischentabelle buch_autor
CREATE TABLE autor (
    autor_id     INTEGER PRIMARY KEY AUTOINCREMENT,
    vorname      TEXT,
    nachname     TEXT NOT NULL,
    geburtsdatum TEXT
);

-- 2NF: nur Attribute, die von der ISBN abhängen (Titel, nicht das einzelne Exemplar)
CREATE TABLE buch (
    isbn             TEXT PRIMARY KEY,
    titel            TEXT NOT NULL,
    erscheinungsjahr INTEGER CHECK (erscheinungsjahr > 0),
    kategorie        TEXT,
    verlag_id        INTEGER,
    FOREIGN KEY (verlag_id) REFERENCES verlag(verlag_id)
);

-- n:m zwischen Buch und Autor
CREATE TABLE buch_autor (
    isbn     TEXT    NOT NULL,
    autor_id INTEGER NOT NULL,
    PRIMARY KEY (isbn, autor_id),
    FOREIGN KEY (isbn) REFERENCES buch(isbn),
    FOREIGN KEY (autor_id) REFERENCES autor(autor_id)
);

-- 2NF: Zustand, Verfügbarkeit, Standort hängen vom Exemplar ab, nicht von der ISBN
CREATE TABLE buchexemplar (
    exemplar_id   INTEGER PRIMARY KEY AUTOINCREMENT,
    isbn          TEXT    NOT NULL,
    exemplar_nr   INTEGER NOT NULL CHECK (exemplar_nr > 0),
    regalstandort TEXT,
    zustand       TEXT NOT NULL DEFAULT 'gut'
                  CHECK (zustand IN ('neu', 'gut', 'abgenutzt', 'beschaedigt')),
    verfuegbar    INTEGER NOT NULL DEFAULT 1,
    FOREIGN KEY (isbn) REFERENCES buch(isbn)
);

CREATE TABLE ausleihe (
    ausleihe_id       INTEGER PRIMARY KEY AUTOINCREMENT,
    mitglied_id       INTEGER NOT NULL,
    exemplar_id       INTEGER NOT NULL,
    ausleihdatum      TEXT NOT NULL DEFAULT (DATE('now')),
    faelligkeitsdatum TEXT NOT NULL DEFAULT (DATE('now', '+14 day')),
    rueckgabedatum    TEXT DEFAULT NULL,
    mahngebuehr       REAL NOT NULL DEFAULT 0,
    FOREIGN KEY (mitglied_id) REFERENCES mitglied(mitglied_id),
    FOREIGN KEY (exemplar_id) REFERENCES buchexemplar(exemplar_id)
);

-- n:m: eine Ausleihe kann von mehreren Bearbeitern bearbeitet werden
CREATE TABLE ausleihe_bearbeiter (
    ausleihe_id   INTEGER NOT NULL,
    bearbeiter_id INTEGER NOT NULL,
    PRIMARY KEY (ausleihe_id, bearbeiter_id),
    FOREIGN KEY (ausleihe_id) REFERENCES ausleihe(ausleihe_id),
    FOREIGN KEY (bearbeiter_id) REFERENCES bearbeiter(bearbeiter_id)
);

-- Reservierung bezieht sich auf ein Buch (Titel), nicht auf ein bestimmtes Exemplar
CREATE TABLE reservierung (
    reservierung_id INTEGER PRIMARY KEY AUTOINCREMENT,
    mitglied_id     INTEGER NOT NULL,
    isbn            TEXT    NOT NULL,
    reserviert_am   TEXT NOT NULL DEFAULT (DATE('now')),
    gueltig_bis     TEXT NOT NULL DEFAULT (DATE('now', '+14 day')),
    status          TEXT NOT NULL DEFAULT 'aktiv',
    FOREIGN KEY (mitglied_id) REFERENCES mitglied(mitglied_id),
    FOREIGN KEY (isbn) REFERENCES buch(isbn)
);

-- Keine Beziehungen, wird nur von Triggern befüllt (Name laut Aufgabe 9)
CREATE TABLE t_auditlog (
    log_id       INTEGER PRIMARY KEY AUTOINCREMENT,
    tabelle      TEXT NOT NULL,
    aktion       TEXT NOT NULL,
    datensatz_id INTEGER,
    alter_wert   TEXT,
    neuer_wert   TEXT,
    zeitstempel  TEXT NOT NULL DEFAULT (DATETIME('now')),
    benutzer     TEXT
);
