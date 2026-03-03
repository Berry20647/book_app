const express = require('express');
const Book = require('../models/Book');
const auth = require('../middleware/auth');
const router = express.Router();

router.get('/', auth, async (req, res) => {
  try {
    const { category, limit = 20 } = req.query;
    const query = category ? { category: new RegExp(category, 'i') } : {};
    const books = await Book.find(query).limit(parseInt(limit));
    res.json(books);
  } catch (error) {
    res.status(500).json({ message: error.message });
  }
});

router.get('/recommended', auth, async (req, res) => {
  try {
    const books = await Book.find().sort({ rating: -1 }).limit(10);
    res.json(books);
  } catch (error) {
    res.status(500).json({ message: error.message });
  }
});

router.get('/search', auth, async (req, res) => {
  try {
    const { q, limit = 20 } = req.query;
    if (!q) return res.json([]);

    const books = await Book.find({
      $or: [
        { title: new RegExp(q, 'i') },
        { author: new RegExp(q, 'i') },
        { category: new RegExp(q, 'i') },
      ],
    }).limit(parseInt(limit));

    res.json(books);
  } catch (error) {
    res.status(500).json({ message: error.message });
  }
});

router.get('/:id', auth, async (req, res) => {
  try {
    const book = await Book.findById(req.params.id);
    if (!book) return res.status(404).json({ message: 'Book not found' });
    res.json(book);
  } catch (error) {
    res.status(500).json({ message: error.message });
  }
});

router.delete('/reset', async (req, res) => {
  try {
    await Book.deleteMany({});
    res.json({ message: 'All books deleted' });
  } catch (error) {
    res.status(500).json({ message: error.message });
  }
});

router.post('/seed', async (req, res) => {
  try {
    const seedBooks = require('../config/seed');
    await seedBooks();
    const total = await Book.countDocuments();
    res.json({ message: `Seed complete. Total books: ${total}` });
  } catch (error) {
    res.status(500).json({ message: error.message });
  }
});

module.exports = router;
