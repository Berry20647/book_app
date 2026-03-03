const mongoose = require('mongoose');

const orderSchema = new mongoose.Schema({
  user: { type: mongoose.Schema.Types.ObjectId, ref: 'User', required: true },
  items: [{
    book: { type: mongoose.Schema.Types.ObjectId, ref: 'Book' },
    title: String,
    quantity: Number,
    price: Number,
  }],
  total: { type: Number, required: true },
  payment: { type: String, enum: ['Cash On Delivery', 'eSewa'], required: true },
  location: { type: String, default: '' },
  phone: { type: String, default: '' },
  status: { type: String, default: 'placed' },
}, { timestamps: true });

module.exports = mongoose.model('Order', orderSchema);
