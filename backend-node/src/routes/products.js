const express = require('express');
const { Op } = require('sequelize');
const { Product } = require('../models');
const { validateProduct, validateProductUpdate } = require('../middleware/validation');
const router = express.Router();

// GET /products - List all products with pagination
router.get('/', async (req, res, next) => {
  try {
    const { 
      skip = 0, 
      limit = 100, 
      category,
      is_active = true,
      search 
    } = req.query;

    const offset = parseInt(skip);
    const pageLimit = Math.min(parseInt(limit), 1000); // Max 1000 items per page
    
    // Build where conditions
    const whereConditions = {};
    if (category) whereConditions.category = category;
    if (is_active !== undefined) whereConditions.is_active = is_active === 'true';
    if (search) {
      whereConditions[Op.or] = [
        { name: { [Op.iLike]: `%${search}%` } },
        { description: { [Op.iLike]: `%${search}%` } }
      ];
    }

    const products = await Product.findAndCountAll({
      where: whereConditions,
      offset,
      limit: pageLimit,
      order: [['created_at', 'DESC']],
    });

    res.json({
      products: products.rows,
      total: products.count,
      skip: offset,
      limit: pageLimit,
    });
  } catch (error) {
    next(error);
  }
});

// GET /products/:id - Get single product
router.get('/:id', async (req, res, next) => {
  try {
    const { id } = req.params;
    
    const product = await Product.findByPk(id);
    
    if (!product) {
      return res.status(404).json({ 
        error: 'Product not found',
        detail: `Product with id ${id} does not exist`
      });
    }

    res.json(product);
  } catch (error) {
    next(error);
  }
});

// POST /products - Create new product
router.post('/', validateProduct, async (req, res, next) => {
  try {
    const product = await Product.create(req.body);
    res.status(201).json(product);
  } catch (error) {
    next(error);
  }
});

// PUT /products/:id - Update product
router.put('/:id', validateProductUpdate, async (req, res, next) => {
  try {
    const { id } = req.params;
    
    const [updatedRowsCount, [updatedProduct]] = await Product.update(
      req.body,
      {
        where: { id },
        returning: true,
      }
    );

    if (updatedRowsCount === 0) {
      return res.status(404).json({ 
        error: 'Product not found',
        detail: `Product with id ${id} does not exist`
      });
    }

    res.json(updatedProduct);
  } catch (error) {
    next(error);
  }
});

// DELETE /products/:id - Delete product
router.delete('/:id', async (req, res, next) => {
  try {
    const { id } = req.params;
    
    const deletedRowsCount = await Product.destroy({
      where: { id }
    });

    if (deletedRowsCount === 0) {
      return res.status(404).json({ 
        error: 'Product not found',
        detail: `Product with id ${id} does not exist`
      });
    }

    res.json({ 
      message: 'Product deleted successfully',
      id: parseInt(id)
    });
  } catch (error) {
    next(error);
  }
});

module.exports = router;