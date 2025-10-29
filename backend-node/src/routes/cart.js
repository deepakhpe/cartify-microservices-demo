const express = require('express');
const { Cart, User, Product } = require('../models');
const { validateCartItem } = require('../middleware/validation');
const router = express.Router();

// GET /cart/:userId - Get user's cart
router.get('/:userId', async (req, res, next) => {
  try {
    const { userId } = req.params;
    
    const cartItems = await Cart.findAll({
      where: { user_id: userId },
      include: [
        {
          model: Product,
          as: 'product',
          attributes: ['id', 'name', 'description', 'price', 'stock_quantity']
        }
      ],
      order: [['created_at', 'DESC']],
    });

    // Calculate totals
    const totalItems = cartItems.reduce((sum, item) => sum + item.quantity, 0);
    const totalAmount = cartItems.reduce((sum, item) => {
      return sum + (parseFloat(item.product.price) * item.quantity);
    }, 0);

    res.json({
      cart_items: cartItems,
      total_items: totalItems,
      total_amount: totalAmount.toFixed(2),
      user_id: parseInt(userId)
    });
  } catch (error) {
    next(error);
  }
});

// POST /cart - Add item to cart
router.post('/', validateCartItem, async (req, res, next) => {
  try {
    const { user_id, product_id, quantity = 1 } = req.body;

    // Check if product exists and has sufficient stock
    const product = await Product.findByPk(product_id);
    if (!product) {
      return res.status(404).json({ 
        error: 'Product not found',
        detail: `Product with id ${product_id} does not exist`
      });
    }

    if (product.stock_quantity < quantity) {
      return res.status(400).json({ 
        error: 'Insufficient stock',
        detail: `Only ${product.stock_quantity} items available`
      });
    }

    // Check if item already exists in cart
    const existingCartItem = await Cart.findOne({
      where: { user_id, product_id }
    });

    let cartItem;
    if (existingCartItem) {
      // Update quantity if item exists
      const newQuantity = existingCartItem.quantity + quantity;
      if (product.stock_quantity < newQuantity) {
        return res.status(400).json({ 
          error: 'Insufficient stock',
          detail: `Only ${product.stock_quantity} items available, you already have ${existingCartItem.quantity} in cart`
        });
      }
      
      cartItem = await existingCartItem.update({ quantity: newQuantity });
    } else {
      // Create new cart item
      cartItem = await Cart.create({ user_id, product_id, quantity });
    }

    // Return cart item with product details
    const cartItemWithProduct = await Cart.findByPk(cartItem.id, {
      include: [
        {
          model: Product,
          as: 'product',
          attributes: ['id', 'name', 'description', 'price', 'stock_quantity']
        }
      ]
    });

    res.status(201).json(cartItemWithProduct);
  } catch (error) {
    next(error);
  }
});

// PUT /cart/:id - Update cart item quantity
router.put('/:id', async (req, res, next) => {
  try {
    const { id } = req.params;
    const { quantity } = req.body;

    if (!quantity || quantity < 1) {
      return res.status(400).json({ 
        error: 'Invalid quantity',
        detail: 'Quantity must be at least 1'
      });
    }

    const cartItem = await Cart.findByPk(id, {
      include: [{ model: Product, as: 'product' }]
    });

    if (!cartItem) {
      return res.status(404).json({ 
        error: 'Cart item not found',
        detail: `Cart item with id ${id} does not exist`
      });
    }

    // Check stock availability
    if (cartItem.product.stock_quantity < quantity) {
      return res.status(400).json({ 
        error: 'Insufficient stock',
        detail: `Only ${cartItem.product.stock_quantity} items available`
      });
    }

    const updatedCartItem = await cartItem.update({ quantity });

    res.json(updatedCartItem);
  } catch (error) {
    next(error);
  }
});

// DELETE /cart/:id - Remove item from cart
router.delete('/:id', async (req, res, next) => {
  try {
    const { id } = req.params;
    
    const deletedRowsCount = await Cart.destroy({
      where: { id }
    });

    if (deletedRowsCount === 0) {
      return res.status(404).json({ 
        error: 'Cart item not found',
        detail: `Cart item with id ${id} does not exist`
      });
    }

    res.json({ 
      message: 'Cart item removed successfully',
      id: parseInt(id)
    });
  } catch (error) {
    next(error);
  }
});

// DELETE /cart/user/:userId - Clear user's cart
router.delete('/user/:userId', async (req, res, next) => {
  try {
    const { userId } = req.params;
    
    const deletedRowsCount = await Cart.destroy({
      where: { user_id: userId }
    });

    res.json({ 
      message: 'Cart cleared successfully',
      items_removed: deletedRowsCount,
      user_id: parseInt(userId)
    });
  } catch (error) {
    next(error);
  }
});

module.exports = router;