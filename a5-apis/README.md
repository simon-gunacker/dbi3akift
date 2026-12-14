## Das ORM erstellen

```bash
  npx sequelize-auto \
    -d db.sqlite \
    -e sqlite \
    -t persons \
    -o models \
    --noIndexes \
    --singularize
```

- npx (Holt sich den Befehl aus dem Internet und führt es aus)
- singularize (MAcht aus persons person)
