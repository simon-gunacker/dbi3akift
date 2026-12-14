## DB erstellen

.\sqlite3.exe db.sqlite < .\schema.sql

## sequelize installieren

npm init -y
npm install sequelize sqlite3

## models erzeugen

npm i -D sequelize-auto
npx sequelize-auto \
    -d db.sqlite \
    -e sqlite \
    -t persons \
    -o models \
    --noIndexes \
    --singularize