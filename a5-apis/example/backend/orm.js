const { Sequelize } = require('sequelize');
const initModels = require('./models/init-models');

// Verbindung zur DB
const sequelize = new Sequelize({
    storage: 'db.sqlite',
    dialect: 'sqlite'
});

// Models "registrieren"
const { person: Person } = initModels(sequelize);

module.exports = { sequelize, Person }

// Testen
async function main() {
    await Person.create({ first: 'Max', last: 'Mustermann' });
    console.table(await Person.findAll({ raw: true }));
}

if (require.main === module) {
    main()
        .finally(() => sequelize.close())
        .catch(error => {
            console.error(error);
            process.exitCode = -1;
        });
}