## Set Up:

```bash
sqlite3 bib.db ".read model.sql" ".read data.sql" ".read bestandverwaltung.sql" ".read mahnung.sql" ".read logging.sql" ".read plausibilitaet.sql" ".read e-book.sql"
```

`model.sql` deletes and rectreates all tables (and triggers). 
This is the 'clean' database, if you want to run the tests skip to "tests results'. 

If you want to check the created data: 
```bash
sqlite3 -header -column bib.db "SELECT * FROM nutzer; SELECT * FROM medium; SELECT * FROM ausleihe; SELECT * FROM mahnung; SELECT aktion, info FROM system_log;"
```

## Changes made to given model

- `DEFAULT DATE('now')` → `DEFAULT (DATE('now'))`: Syntaxerror without brackets
- `CHECK (konto_guthaben >= 0)`: commented out, since Credit can be negative according to assignment 

## System behaviour: 

- **Ausleihe:** Bestand decreases automativally, if it is less than 0, the CHECK jumps in and the whole query will be cancelled. 
- **Ueberfaellig:** Trigger inserts a new 'mahnung' when 'ausleihe' gets updated to 'gemahnt'. When the credit gets negative, a 'before insert'-trigger blocks the user from borrowing a new book by SELECT RAISE(ABORT, ...)
- **E-Books:** A view is used as a template for the insert, to allow one to only enter 3 values that get transalted into the correct tables with the "instead of"-trigger
- **Nutzer:** 'before delete'-trigger deletes the users 'mahnungen' and 'ausleihen', since they can not be traced back to a non existant user. 
- **Logging:** 'after-delete'-trigger inserts a new row into system_log that captures the deletion
- **Plausibilitaet:** 'before insert'-trigger checks that a 'mahnung' is more than 0Eur (could also be handled with a check in the model.sql)

## Test results: 

To run the tests: 
```bash
sqlite3 bib.db ".read tests.sql"
```

Output shows that all tests behave as expected and all expected errors show. 

Run this again: 
```bash
sqlite3 -header -column bib.db "SELECT * FROM nutzer; SELECT * FROM medium; SELECT * FROM ausleihe; SELECT * FROM mahnung; SELECT aktion, info FROM system_log;"
```
to see the final results and state of the db. 