const express = require('express');
const { User } = require('../models');
const { validateUser, validateUserUpdate } = require('../middleware/validation');
const router = express.Router();

// GET /users - List users (admin only - simplified for now)
router.get('/', async (req, res, next) => {
  try {
    const { skip = 0, limit = 100, is_active = true } = req.query;

    const offset = parseInt(skip);
    const pageLimit = Math.min(parseInt(limit), 1000);
    
    const whereConditions = {};
    if (is_active !== undefined) whereConditions.is_active = is_active === 'true';

    const users = await User.findAndCountAll({
      where: whereConditions,
      attributes: { exclude: ['hashed_password'] }, // Don't return passwords
      offset,
      limit: pageLimit,
      order: [['created_at', 'DESC']],
    });

    res.json({
      users: users.rows,
      total: users.count,
      skip: offset,
      limit: pageLimit,
    });
  } catch (error) {
    next(error);
  }
});

// GET /users/:id - Get single user
router.get('/:id', async (req, res, next) => {
  try {
    const { id } = req.params;
    
    const user = await User.findByPk(id, {
      attributes: { exclude: ['hashed_password'] }
    });
    
    if (!user) {
      return res.status(404).json({ 
        error: 'User not found',
        detail: `User with id ${id} does not exist`
      });
    }

    res.json(user);
  } catch (error) {
    next(error);
  }
});

// POST /users - Create new user
router.post('/', validateUser, async (req, res, next) => {
  try {
    const user = await User.create(req.body);
    
    // Remove password from response
    const userResponse = user.toJSON();
    delete userResponse.hashed_password;
    
    res.status(201).json(userResponse);
  } catch (error) {
    next(error);
  }
});

// PUT /users/:id - Update user
router.put('/:id', validateUserUpdate, async (req, res, next) => {
  try {
    const { id } = req.params;
    
    const [updatedRowsCount, [updatedUser]] = await User.update(
      req.body,
      {
        where: { id },
        returning: true,
      }
    );

    if (updatedRowsCount === 0) {
      return res.status(404).json({ 
        error: 'User not found',
        detail: `User with id ${id} does not exist`
      });
    }

    // Remove password from response
    const userResponse = updatedUser.toJSON();
    delete userResponse.hashed_password;

    res.json(userResponse);
  } catch (error) {
    next(error);
  }
});

// DELETE /users/:id - Delete user
router.delete('/:id', async (req, res, next) => {
  try {
    const { id } = req.params;
    
    const deletedRowsCount = await User.destroy({
      where: { id }
    });

    if (deletedRowsCount === 0) {
      return res.status(404).json({ 
        error: 'User not found',
        detail: `User with id ${id} does not exist`
      });
    }

    res.json({ 
      message: 'User deleted successfully',
      id: parseInt(id)
    });
  } catch (error) {
    next(error);
  }
});

module.exports = router;