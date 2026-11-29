import sqlite3
import datetime





db = sqlite3.connect("mydb.db")
cur = db.cursor()


def test_func(sql_statement, expected, test_case):
    executed_statement = cur.execute(sql_statement).fetchall()[0]
    if expected in str(executed_statement):
        print(f"\n{test_case}:\n PASSED\n")
    else:
        print(f"\n{test_case}:\n FAILED\n {executed_statement} != {expected}\n")

cur_date =  datetime.date.today()

nutzer_id = 1
medium_id = 1
dauer = 1
mahnung_nutzer = 2
mahnung_medium = 2

if __name__ == "__main__":
    [cur.execute(instruction) for instruction in open("database.sql", "r").read().split(";")]
    cur.executescript(open("triggers.sql", "r").read())
    cur.execute(open("user_handling.sql","r").read().split(";")[0])

    # Ausleihe
    cur.execute(open("user_handling.sql","r").read().split(";")[1],(nutzer_id, "", medium_id, "", dauer))
    cur.executescript(open("ausleihen.sql","r").read())
    test_func(f"SELECT * FROM ausleihe WHERE nutzer_id = {nutzer_id} AND medium_id = {medium_id}", f"(1, {nutzer_id}, {medium_id}, '{cur_date}', '{cur_date + datetime.timedelta(days=14)}', 'aktiv')", "Ausleihe")
    test_func("SELECT * FROM system_log WHERE aktion = 'Ausleihe'", f"1, 'Ausleihe', 'Nutzer mit ID: {nutzer_id} leiht Medium mit ID: {medium_id} aus bis zum {cur_date + datetime.timedelta(days=14)}.'", "Ausleihe-Log")

    # Rückgabe
    cur.executescript(open("rueckgabe.sql","r").read())
    test_func(f"SELECT * FROM ausleihe WHERE nutzer_id = {nutzer_id} AND medium_id = {medium_id}", f"(1, {nutzer_id}, {medium_id}, '{cur_date}', '{cur_date + datetime.timedelta(days=14)}', 'beendet')", "Rückgabe")
    test_func("SELECT * FROM system_log WHERE aktion = 'Rueckgabe'", f"2, 'Rueckgabe', 'Nutzer mit ID: {nutzer_id} gab Medium mit ID: {medium_id} zurück.'", "Rückgabe-Log")

    # Mahnung
    cur.execute("INSERT INTO ausleihe(nutzer_id, medium_id, rueckgabedatum) VALUES(?, ?, (DATE('now', '-' || ? || ' days'))) ", (mahnung_nutzer, mahnung_medium, 1))
    test_func(f"SELECT * FROM ausleihe WHERE nutzer_id = {mahnung_nutzer} AND medium_id = {mahnung_medium}", f"(2, {mahnung_nutzer}, {mahnung_medium}, '{cur_date}', '{cur_date - datetime.timedelta(days=1)}', 'aktiv')", "Test-Data Mahnung")
    cur.executescript(open("mahnung.sql","r").read())
    test_func(f"SELECT * FROM ausleihe WHERE nutzer_id = {mahnung_nutzer} AND medium_id = {mahnung_medium}", f"(2, {mahnung_nutzer}, {mahnung_medium}, '{cur_date}', '{cur_date - datetime.timedelta(days=1)}', 'gesperrt')", "Mahnung Insert Mahnung")
    test_func(f"SELECT id, konto_guthaben FROM nutzer WHERE id = {mahnung_nutzer}", f"({mahnung_nutzer}, 0)", "Mahnung Update Nutzer")
    test_func(f"SELECT * FROM ausleihe WHERE nutzer_id = {mahnung_nutzer} AND medium_id = {mahnung_medium}", f"(2, {mahnung_nutzer}, {mahnung_medium}, '{cur_date}', '{cur_date - datetime.timedelta(days=1)}', 'gesperrt')", "Mahnung Update Ausleihe")
    test_func("SELECT * FROM system_log WHERE aktion = 'Mahnung'", f"4, 'Mahnung', 'Nutzer mit ID: {mahnung_nutzer} wurde gemahnt'", "Mahnung Insert-Log")
    test_func("SELECT * FROM system_log WHERE aktion = 'Zahlung'", f"5, 'Zahlung', 'Nutzer mit ID: {mahnung_nutzer} zahlte 4€ statt 5€ für Mahnung mit ID: 1'", "Nutzer Zahlung-Log")
    test_func("SELECT * FROM system_log WHERE aktion = 'Sperrung'", f"6, 'Sperrung', 'Nutzer mit ID: {mahnung_nutzer} wurde fürs Überziehen gesperrt'", "Nutzer Sperrung-Log")

    # Nutzer-Sperrung
    try:
        cur.execute("INSERT INTO ausleihe(nutzer_id, medium_id, rueckgabedatum) VALUES(?, ?, (DATE('now', '-' || ? || ' days'))) ", (mahnung_nutzer, mahnung_medium, 1))
        print(f"\nUser Sperrung Insert:\n FAILED\n")
    except sqlite3.IntegrityError as e:
        print(f"\nUser Sperrung Insert:\n PASSED\n")

    # Delete
    cur.execute("DELETE FROM nutzer WHERE id = ?", (nutzer_id,))
    print(f'Nutzer after delete: {cur.execute("SELECT * FROM nutzer WHERE id = ?", (nutzer_id,)).fetchall()}')
    print(f'Mahnung after delete: {cur.execute("SELECT * FROM mahnung WHERE ausleihe_id = (SELECT id FROM ausleihe WHERE nutzer_id = ?)", (nutzer_id,)).fetchall()}')
    print(f'Ausleihe after delete: {cur.execute("SELECT * FROM ausleihe WHERE nutzer_id = ?", (nutzer_id,)).fetchall()}')
    print(f'System_log after delete: {cur.execute("SELECT * FROM system_log WHERE aktion = 'Loeschung'").fetchall()}')

    # Invalid Bestand
    try:
        cur.execute("UPDATE medium SET bestand = bestand - 2 WHERE id = 2 ")
        print(f"\nInvalid Bestand Update:\n FAILED\n")
    except sqlite3.IntegrityError as e:
        print(f"\nInvalid Bestand Update:\n PASSED\n")

    # Invalid Mahnbetrag
    try:
        cur.execute("INSERT INTO mahnung(ausleihe_id, betrag) VALUES(2, -3)")
        print(f"\nInvalid Mahnbetrag:\n FAILED\n")
    except sqlite3.IntegrityError as e:
        print(f"\nInvalid Mahnbetrag:\n PASSED\n")
    db.commit()
