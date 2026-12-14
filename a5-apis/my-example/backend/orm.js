const Sequelize = require('sequelize');
const initModels = require('./models/init-models');

// Connect to db
const sequelize = new Sequelize({
    storage: 'db.sqlite',
    dialect: 'sqlite'
});

// models registrieren
const { person: Person } = initModels(sequelize);

module.exports = { sequelize, Person }

// test
// async function returns Promise, which has methods like
// catch, finally
async function main() {
    await Person.create(
        { first_name: 'Max', last_name: 'Mustermann' }
    );
    // console.table geht, es muss aber raw: true übergeben werden
    // (macht dass daten in json ausgegeben werden)
    console.table(await Person.findAll({ raw: true }));
}

// if __name__ == "__main__" in JS
if (require.main === module) {
    main()
        .finally(() => sequelize.close())
        // catch kümmert sich, falls ein fehler auftritt
        .catch(error => {
            console.log(error);
            process.exitCode = -1;
        });
}
