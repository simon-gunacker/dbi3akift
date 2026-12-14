const { sequelize, Sequelize } = require('sequelize');
const initModels = require('./models/init-models');

// connection to DB
const sequelize = new Sequelize({
    storage: 'db.sqlite',
    dialect: 'sqlite'
});

// Models "register"
const { person: Person } = initModels(sequelize);

module.exports = { sequelize, Person };


// Testing
async function main() { // Async returns a Promis
    await Person.create({ first: 'Max', last: 'Mustermann' });
    console.table(await Person.findALL({ raw: true }));
}

if (require.main === module) {
    main()
        .finally(() => sequelize.close())
        .catch(error => {
            console.error(error);
            process.exitCode = -1;
        });
}
