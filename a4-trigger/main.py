from sqlite3 import connect

conn = connect("./library.db")

cursor = conn.cursor()
cursor.executescript(open("./SQL/library.sql").read())
cursor.executescript(open("./SQL/data.sql").read())
cursor.executescript(open("system/SQL/inventory_management.sql").read())
cursor.executescript(open("system/SQL/return_medium.sql").read())
cursor.executescript(open("system/SQL/overdue_fees.sql").read())
cursor.executescript(open("system/SQL/view_ebooks.sql").read())
cursor.executescript(open("system/SQL/logging_of_changes.sql").read())
cursor.executescript(open("system/SQL/fee_plausibility.sql").read())
cursor.executescript(open("system/SQL/delete_user.sql").read())
conn.commit()
conn.close()