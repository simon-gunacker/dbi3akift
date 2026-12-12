from sqlite3 import connect

def main():
    DB = "bibliothek.db"
    SQL_PATH = "sql/"
    TASKS = ["1", "2", "3", "4"]

    with open(DB, "w") as db:
        pass

    inp = input("Bitte aufgabe auswählen: ")
    while inp not in TASKS:
        print("Auswahlmöglichkeiten: 1, 2, 3 oder 4")
        inp = input("Bitte aufgabe auswählen: ")

    FILE = inp + ".sql"

    with connect(DB) as con:
        # cur = con.cursor()
        with open(SQL_PATH + FILE, "r") as f:
            script = f.read()
            con.executescript(script)

if __name__ == "__main__":
    main()
