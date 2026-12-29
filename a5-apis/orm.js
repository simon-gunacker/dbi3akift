const path = require('path');
const { Sequelize } = require('sequelize');
const initModels = require('./models/init-models');

// Verbindung zur DB (Pfad relativ zu dieser Datei, nicht zum Startordner)
const sequelize = new Sequelize({
    storage: path.join(__dirname, 'db.sqlite'),
    dialect: 'sqlite',
    logging: false
});

// Models "registrieren"
const { person: Person } = initModels(sequelize);

module.exports = { sequelize, Person };
