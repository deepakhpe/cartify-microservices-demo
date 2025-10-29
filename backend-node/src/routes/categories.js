const express = require('express');
const { Category } = require('../models');
const { validateCategory } = require('../middleware/validation');
const router = express.Router();

// GET /categories - List all categories
router.get('/', async (req, res, next) => {
  try {
    const { is_active = true } = req.query;
    
    const whereConditions = {};
    if (is_active !== undefined) whereConditions.is_active = is_active === 'true';

    const categories = await Category.findAll({
      where: whereConditions,
      order: [['name', 'ASC']],
    });

    res.json(categories);
  } catch (error) {
    next(error);
  }
});

// GET /categories/:id - Get single category
router.get('/:id', async (req, res, next) => {
  try {
    const { id } = req.params;
    
    const category = await Category.findByPk(id);
    
    if (!category) {
      return res.status(404).json({ 
        error: 'Category not found',
        detail: `Category with id ${id} does not exist`
      });
    }

    res.json(category);
  } catch (error) {
    next(error);
  }
});

// POST /categories - Create new category
router.post('/', validateCategory, async (req, res, next) => {
  try {
    const category = await Category.create(req.body);
    res.status(201).json(category);
  } catch (error) {
    next(error);
  }
});

// PUT /categories/:id - Update category
router.put('/:id', validateCategory, async (req, res, next) => {
  try {
    const { id } = req.params;
    
    const [updatedRowsCount, [updatedCategory]] = await Category.update(
      req.body,
      {
        where: { id },
        returning: true,
      }
    );

    if (updatedRowsCount === 0) {
      return res.status(404).json({ 
        error: 'Category not found',
        detail: `Category with id ${id} does not exist`
      });
    }

    res.json(updatedCategory);
  } catch (error) {
    next(error);
  }
});

// DELETE /categories/:id - Delete category
router.delete('/:id', async (req, res, next) => {
  try {
    const { id } = req.params;
    
    const deletedRowsCount = await Category.destroy({
      where: { id }
    });

    if (deletedRowsCount === 0) {
      return res.status(404).json({ 
        error: 'Category not found',
        detail: `Category with id ${id} does not exist`
      });
    }

    res.json({ 
      message: 'Category deleted successfully',
      id: parseInt(id)
    });
  } catch (error) {
    next(error);
  }
});

module.exports = router;