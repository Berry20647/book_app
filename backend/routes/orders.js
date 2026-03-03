const express = require('express');
const Order = require('../models/Order');
const Cart = require('../models/Cart');
const auth = require('../middleware/auth');
const router = express.Router();

router.get('/', auth, async (req, res) => {
  try {
    const orders = await Order.find({ user: req.user._id }).sort({ createdAt: -1 });
    res.json(orders);
  } catch (error) {
    res.status(500).json({ message: error.message });
  }
});

router.post('/', auth, async (req, res) => {
  try {
    const { items, total, payment, location, phone } = req.body;

    if (!items || !total || !payment) {
      return res.status(400).json({ message: 'Items, total, and payment method are required' });
    }

    if (payment === 'Cash On Delivery' && (!location || !phone)) {
      return res.status(400).json({ message: 'Location and phone are required for Cash On Delivery' });
    }

    const order = await Order.create({
      user: req.user._id,
      items,
      total,
      payment,
      location: location || '',
      phone: phone || '',
    });

    const cart = await Cart.findOne({ user: req.user._id });
    if (cart) {
      cart.items = [];
      await cart.save();
    }

    res.status(201).json(order);
  } catch (error) {
    res.status(500).json({ message: error.message });
  }
});

module.exports = router;
