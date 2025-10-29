const { DataTypes } = require('sequelize');
const { sequelize } = require('../config/database');
const User = require('./User');
const Product = require('./Product');

const Cart = sequelize.define('Cart', {
  id: {
    type: DataTypes.INTEGER,
    primaryKey: true,
    autoIncrement: true,
  },
  user_id: {
    type: DataTypes.INTEGER,
    allowNull: false,
    references: {
      model: User,
      key: 'id',
    },
  },
  product_id: {
    type: DataTypes.INTEGER,
    allowNull: false,
    references: {
      model: Product,
      key: 'id',
    },
  },
  quantity: {
    type: DataTypes.INTEGER,
    defaultValue: 1,
    validate: {
      min: 1,
    },
  },
}, {
  tableName: 'carts',
  indexes: [
    {
      fields: ['user_id'],
    },
    {
      fields: ['product_id'],
    },
    {
      unique: true,
      fields: ['user_id', 'product_id'],
    },
  ],
});

// Define associations
Cart.belongsTo(User, { foreignKey: 'user_id', as: 'user' });
Cart.belongsTo(Product, { foreignKey: 'product_id', as: 'product' });

User.hasMany(Cart, { foreignKey: 'user_id', as: 'cart_items' });
Product.hasMany(Cart, { foreignKey: 'product_id', as: 'cart_items' });

module.exports = Cart;