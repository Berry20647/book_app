const mongoose = require('mongoose');

const bookSchema = new mongoose.Schema({
  title: { type: String, required: true },
  author: { type: String, required: true },
  coverId: { type: Number, default: null },
  price: { type: Number, required: true },
  category: { type: String, required: true },
  rating: { type: Number, default: 3.5 },
  description: { type: String, default: '' },
  firstPublishYear: { type: Number, default: null },
  openLibraryKey: { type: String, default: '' },
}, { timestamps: true });

module.exports = mongoose.model('Book', bookSchema);
