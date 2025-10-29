const Joi = require('joi');

// Product validation schemas
const productCreateSchema = Joi.object({
  name: Joi.string().min(1).max(255).required(),
  description: Joi.string().allow(null, ''),
  price: Joi.number().positive().required(),
  stock_quantity: Joi.number().integer().min(0).default(0),
  category: Joi.string().allow(null, ''),
  is_active: Joi.boolean().default(true),
});

const productUpdateSchema = Joi.object({
  name: Joi.string().min(1).max(255),
  description: Joi.string().allow(null, ''),
  price: Joi.number().positive(),
  stock_quantity: Joi.number().integer().min(0),
  category: Joi.string().allow(null, ''),
  is_active: Joi.boolean(),
});

// Category validation schemas
const categorySchema = Joi.object({
  name: Joi.string().min(1).max(255).required(),
  description: Joi.string().allow(null, ''),
  is_active: Joi.boolean().default(true),
});

// User validation schemas
const userCreateSchema = Joi.object({
  email: Joi.string().email().required(),
  username: Joi.string().min(3).max(50).required(),
  hashed_password: Joi.string().min(6).required(),
  full_name: Joi.string().allow(null, ''),
  is_active: Joi.boolean().default(true),
});

const userUpdateSchema = Joi.object({
  email: Joi.string().email(),
  username: Joi.string().min(3).max(50),
  hashed_password: Joi.string().min(6),
  full_name: Joi.string().allow(null, ''),
  is_active: Joi.boolean(),
});

// Cart validation schemas
const cartItemSchema = Joi.object({
  user_id: Joi.number().integer().positive().required(),
  product_id: Joi.number().integer().positive().required(),
  quantity: Joi.number().integer().min(1).default(1),
});

// Validation middleware functions
const validateProduct = (req, res, next) => {
  const { error, value } = productCreateSchema.validate(req.body);
  if (error) {
    return res.status(400).json({
      error: 'Validation Error',
      details: error.details.map(detail => ({
        field: detail.path.join('.'),
        message: detail.message,
      })),
    });
  }
  req.body = value;
  next();
};

const validateProductUpdate = (req, res, next) => {
  const { error, value } = productUpdateSchema.validate(req.body);
  if (error) {
    return res.status(400).json({
      error: 'Validation Error',
      details: error.details.map(detail => ({
        field: detail.path.join('.'),
        message: detail.message,
      })),
    });
  }
  req.body = value;
  next();
};

const validateCategory = (req, res, next) => {
  const { error, value } = categorySchema.validate(req.body);
  if (error) {
    return res.status(400).json({
      error: 'Validation Error',
      details: error.details.map(detail => ({
        field: detail.path.join('.'),
        message: detail.message,
      })),
    });
  }
  req.body = value;
  next();
};

const validateUser = (req, res, next) => {
  const { error, value } = userCreateSchema.validate(req.body);
  if (error) {
    return res.status(400).json({
      error: 'Validation Error',
      details: error.details.map(detail => ({
        field: detail.path.join('.'),
        message: detail.message,
      })),
    });
  }
  req.body = value;
  next();
};

const validateUserUpdate = (req, res, next) => {
  const { error, value } = userUpdateSchema.validate(req.body);
  if (error) {
    return res.status(400).json({
      error: 'Validation Error',
      details: error.details.map(detail => ({
        field: detail.path.join('.'),
        message: detail.message,
      })),
    });
  }
  req.body = value;
  next();
};

const validateCartItem = (req, res, next) => {
  const { error, value } = cartItemSchema.validate(req.body);
  if (error) {
    return res.status(400).json({
      error: 'Validation Error',
      details: error.details.map(detail => ({
        field: detail.path.join('.'),
        message: detail.message,
      })),
    });
  }
  req.body = value;
  next();
};

module.exports = {
  validateProduct,
  validateProductUpdate,
  validateCategory,
  validateUser,
  validateUserUpdate,
  validateCartItem,
};