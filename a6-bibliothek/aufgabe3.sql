PRAGMA foreign_keys = ON;


CREATE TABLE IF NOT EXISTS mitglied(
mitglied_id INTEGER NOT NULL PRIMARY KEY,
idx INTEGER,
vorname text,
nachname text,
email text,
telefon text,
strasse text,
plz text,
ort text,
mitglied_seit date,
status text,
offene_gebuehren real
);


--==============================
---Aufgabe 3: 2 Normaleform (2NF)
---==============================
----Ich werde die tabelle buchexemplar änder und in zwei Tabelle tailen, weil die tabelle buchexemplar verletzt die 2 NF(jede Zeile muss abhengig
---von beide PK, es ist nur gultig für mehr als zwei PK in eine Tabelle). Ich werde in zwei Tabelle Atuschen(buchexemplar, buch)
CREATE TABLE IF NOT EXISTS buchexemplar(
isbn text,
exemplar_nr INTEGER,
idx INTEGER,
regalstandort text,
zustand text,
verfuegbar INTEGER,
PRIMARY KEY(isbn, exemplar_nr),
FOREIGN KEY(isbn) REFERENCES buch(isbn)   
);

CREATE TABLE IF NOT EXISTS buch(
isbn text,
erscheinungsjahr INTEGER,
verlagsname text,
verlagsort text,
titel text,
kategorie text,
PRIMARY KEY(isbn)
);
----==========2NF hier die Falde exemplar_nr; es hat nicht zu tun mit den bucher_autor; hier brauch man isbn von dem Buch. Und das name wecrde ich aun endern
---buchexemplar_autor-> buch-autor. Den Felder name hat nicht zu tun mit dem Ferder PF isbn, den name ist schon in Tabelle autor.
CREATE TABLE IF NOT EXISTS buch_autor(
isbn text,
autor_id INTEGER,
PRIMARY KEY(isbn, autor_id),
FOREIGN KEY(isbn)REFERENCES buch(isbn),
FOREIGN KEY(autor_id) REFERENCES autor(autor_id)
);


CREATE TABLE IF NOT EXISTS autor(
autor_id INTEGER NOT NULL PRIMARY KEY,
name text
);


CREATE TABLE IF NOT EXISTS auditlog(
log_id INTEGER NOT NULL PRIMARY KEY,
idx integer,
tabelle text,
aktion text,
datensatz_id text,
alter_wert text,
neuer_wert text,
zeitstempel datetime,
benutzer text
);


CREATE TABLE IF NOT EXISTS ausleihe(
ausleih_id INTEGER NOT NULL PRIMARY KEY,
mitglied_id INTEGER,
isbn text,
exemplar_nr INTEGER,
idx INTEGER,
ausleihdatum DATE,
faelligkeitsdatum DATE,
rueckgabedatum DATE,
mahngebuehr REAL,
bearbeiter_name text,
bearbeiter_abt text,
FOREIGN KEY(mitglied_id)REFERENCES mitglied(mitglied_id),
FOREIGN KEY(isbn, exemplar_nr)REFERENCES buchexemplar(isbn, exemplar_nr)
);


CREATE TABLE IF NOT EXISTS reservierung(
reservierung_id INTEGER NOT NULL PRIMARY KEY,
mitglied_id INTEGER,
isbn text,
exemplar_nr INTEGER,
idx INTEGER,
reserviert_am DATE,
gueltig_bis DATE,
status text,
FOREIGN KEY(mitglied_id) REFERENCES mitglied(mitglied_id)
--FOREIGN KEY(isbn, exemplar_nr) REFERENCES buchexemplar(isbn, exemplar_nr)
);

