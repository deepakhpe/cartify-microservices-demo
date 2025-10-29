// Import all models and set up associations
const Product = require('./Product');
const Category = require('./Category');
const User = require('./User');
const Cart = require('./Cart');

// Export all models
module.exports = {
  Product,
  Category, 
  User,
  Cart,
};