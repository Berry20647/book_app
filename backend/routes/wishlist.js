const express = require('express');
const Wishlist = require('../models/Wishlist');
const auth = require('../middleware/auth');
const router = express.Router();

router.get('/', auth, async (req, res) => {
  try {
    let wishlist = await Wishlist.findOne({ user: req.user._id }).populate('books');
    if (!wishlist) {
      wishlist = await Wishlist.create({ user: req.user._id, books: [] });
    }
    res.json(wishlist);
  } catch (error) {
    res.status(500).json({ message: error.message });
  }
});

router.post('/', auth, async (req, res) => {
  try {
    const { bookId } = req.body;
    let wishlist = await Wishlist.findOne({ user: req.user._id });

    if (!wishlist) {
      wishlist = await Wishlist.create({ user: req.user._id, books: [] });
    }

    const exists = wishlist.books.some((b) => b.toString() === bookId);
    if (exists) {
      wishlist.books = wishlist.books.filter((b) => b.toString() !== bookId);
    } else {
      wishlist.books.push(bookId);
    }

    await wishlist.save();
    wishlist = await Wishlist.findOne({ user: req.user._id }).populate('books');
    res.json(wishlist);
  } catch (error) {
    res.status(500).json({ message: error.message });
  }
});

router.delete('/:bookId', auth, async (req, res) => {
  try {
    let wishlist = await Wishlist.findOne({ user: req.user._id });
    if (!wishlist) return res.status(404).json({ message: 'Wishlist not found' });

    wishlist.books = wishlist.books.filter(
      (b) => b.toString() !== req.params.bookId
    );

    await wishlist.save();
    wishlist = await Wishlist.findOne({ user: req.user._id }).populate('books');
    res.json(wishlist);
  } catch (error) {
    res.status(500).json({ message: error.message });
  }
});

module.exports = router;
