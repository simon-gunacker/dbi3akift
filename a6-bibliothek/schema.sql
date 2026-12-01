CREATE TABLE mitglied (
    mitglied_id INTEGER PRIMARY KEY AUTOINCREMENT,
    vorname TEXT,
    nachname TEXT,
    email VARCHAR,
    telefon VARCHAR,
    strasse VARCHAR,
    plz INTEGER,
    ort TEXT,
    mitglied_seit DATE DEFAULT (DATE('now')),
    status TEXT DEFAULT 'aktiv',  -- aktiv, beendet, gemahnt, gesperrt
    offene_gebuehren DECIMAL(10,2),
);

CREATE TABLE reservierung (
    reservierung_id INTEGER PRIMARY KEY AUTOINCREMENT,
    mitglied_id INTEGER,
    isbn TEXT,
    reserviert_am DATE DEFAULT (DATE('now')),
    gueltig_bis DATE DEFAULT (DATE('now', '+14 day')),
    status TEXT DEFAULT 'aktiv',  -- aktiv, beendet, gemahnt, gesperrt
    FOREIGN KEY (mitglied_id) REFERENCES mitglied(mitglied_id),
);

CREATE TABLE ausleihe (
    ausleihe_id INTEGER PRIMARY KEY AUTOINCREMENT,
    mitglied_id INTEGER,
    buchexemplar_id INTEGER,
    rueckgabedatum DATE DEFAULT (DATE('now', '+14 day')),
    ausleihdatum DATE DEFAULT (DATE('now')),
    faelligkeitsdatum DATE DEFAULT (DATE('now', '+14 day')),
    mahngebühr DECIMAL(10,2),
    bearbeiter_name TEXT,
    bearbeiter_abteilung VARCHAR,
    FOREIGN KEY (mitglied_id) REFERENCES mitglied(mitglied_id),
    FOREIGN KEY (buchexemplar_id) REFERENCES buchexemplar(isbn)
);

CREATE TABLE ausleihe_bearbeiter (
    bearbeiter_id INTEGER PRIMARY KEY,
    ausleihe_id INTEGER PRIMARY KEY,
    FOREIGN KEY (bearbeiter_id) REFERENCES bearbeiter(bearbeiter_id),
    FOREIGN KEY (ausleihe_id) REFERENCES ausleihe(ausleihe_id)
);

CREATE TABLE bearbeiter (
    bearbeiter_id INTEGER PRIMARY KEY AUTOINCREMENT,
    abteilung TEXT,
    vorname TEXT,
    nachname TEXT,
    email VARCHAR,
    telefon VARCHAR,
    strasse VARCHAR,
    plz INTEGER,
    ort TEXT,
);

CREATE TABLE buchexemplar (
    exemplarnummer INTEGER PRIMARY KEY AUTOINCREMENT,
    buch_id TEXT PRIMARY KEY,
    zustand VARCHAR,
    verfuegbar BOOLEAN
    FOREIGN KEY (buch_id) REFERENCES buch(isbn),
);

CREATE TABLE buch (
    isbn TEXT PRIMARY KEY,
    autor_id INTEGER,
    verlag_id INTEGER,
    exemplarnummer INTEGER PRIMARY KEY AUTOINCREMENT,
    erscheinungsjahr INTEGER,
    titel VARCHAR,
    kategorie TEXT,
    regalstandort VARCHAR,
    zustand VARCHAR,
    verfuegbar BOOLEAN
    FOREIGN KEY (autor_id) REFERENCES autor(autor_id),
    FOREIGN KEY (verlag_id) REFERENCES verlag(verlag_id),
);

CREATE TABLE buch_autor (
    buch_id INTEGER PRIMARY KEY,
    autor_id INTEGER PRIMARY KEY,
    FOREIGN KEY (autor_id) REFERENCES autor(autor_id),
    FOREIGN KEY (buch_id) REFERENCES buch(buch_id)
);


CREATE TABLE autor (
    autor_id INTEGER PRIMARY KEY,
    geburtsdatum DATETIME,
);

CREATE TABLE verlag (
    verlag_id INTEGER PRIMARY KEY,
    verlagsname TEXT,
    verlagsort TEXT,
);


CREATE TABLE audit_log (
    log_id INTEGER PRIMARY KEY AUTOINCREMENT,
    tabelle TEXT,
    aktion TEXT,
    datensatz_id INTEGER,
    alter_wert TEXT,
    neuer_wert TEXT,
    zeitstempel DATETIME,
    benutzer TEXT
);