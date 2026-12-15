var DataTypes = require("sequelize").DataTypes;
var _personen = require("./personen");

function initModels(sequelize) {
  var personen = _personen(sequelize, DataTypes);


  return {
    personen,
  };
}
module.exports = initModels;
module.exports.initModels = initModels;
module.exports.default = initModels;
