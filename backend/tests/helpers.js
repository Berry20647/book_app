const request = require('supertest');
const app = require('../app');
const User = require('../models/User');
const Book = require('../models/Book');

async function createTestUser(overrides = {}) {
  const userData = {
    name: 'Test User',
    email: 'test@test.com',
    password: 'password123',
    ...overrides,
  };

  const res = await request(app)
    .post('/api/auth/register')
    .send(userData);

  return { user: res.body, token: res.body.token, password: userData.password };
}

async function createTestBook(overrides = {}) {
  const bookData = {
    title: 'Test Book',
    author: 'Test Author',
    price: 500,
    category: 'Fiction',
    rating: 4.0,
    coverId: 12345,
    description: 'A test book description',
    firstPublishYear: 2020,
    openLibraryKey: '/works/OL123W',
    ...overrides,
  };

  return await Book.create(bookData);
}

function authHeader(token) {
  return { Authorization: `Bearer ${token}` };
}

module.exports = { createTestUser, createTestBook, authHeader };
