# Generate Object Related Model(ORM)
Generates a ORM automatically:
```bash
    npx sequelize-auto -d db.sqlite -e sqlite \ 
        -t persons -o models --noIndexes --singularize
```

* `-d` - database file
* `-e` - which database
* `-t` - which table
* `-o` - output file
* `--singularize` - makes 'person' out of table nae 'persons' for Person class

