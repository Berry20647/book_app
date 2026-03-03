const request = require('supertest');
const app = require('../app');
const { createTestUser, createTestBook, authHeader } = require('./helpers');

require('./setup');

describe('Cart Routes', () => {
  let token;
  let book;

  beforeEach(async () => {
    const testUser = await createTestUser();
    token = testUser.token;
    book = await createTestBook();
  });

  describe('GET /api/cart', () => {
    it('should return empty cart for new user', async () => {
      const res = await request(app)
        .get('/api/cart')
        .set(authHeader(token));

      expect(res.status).toBe(200);
      expect(res.body.items).toEqual([]);
    });

    it('should return 401 without auth', async () => {
      const res = await request(app).get('/api/cart');
      expect(res.status).toBe(401);
    });
  });

  describe('POST /api/cart', () => {
    it('should add item to cart', async () => {
      const res = await request(app)
        .post('/api/cart')
        .set(authHeader(token))
        .send({ bookId: book._id.toString() });

      expect(res.status).toBe(200);
      expect(res.body.items).toHaveLength(1);
      expect(res.body.items[0].quantity).toBe(1);
      expect(res.body.items[0].book.title).toBe('Test Book');
    });

    it('should increment quantity if book already in cart', async () => {
      await request(app)
        .post('/api/cart')
        .set(authHeader(token))
        .send({ bookId: book._id.toString() });

      const res = await request(app)
        .post('/api/cart')
        .set(authHeader(token))
        .send({ bookId: book._id.toString() });

      expect(res.status).toBe(200);
      expect(res.body.items).toHaveLength(1);
      expect(res.body.items[0].quantity).toBe(2);
    });

    it('should add multiple different books', async () => {
      const book2 = await createTestBook({ title: 'Book 2', openLibraryKey: '/works/OL999W' });

      await request(app)
        .post('/api/cart')
        .set(authHeader(token))
        .send({ bookId: book._id.toString() });

      const res = await request(app)
        .post('/api/cart')
        .set(authHeader(token))
        .send({ bookId: book2._id.toString() });

      expect(res.status).toBe(200);
      expect(res.body.items).toHaveLength(2);
    });
  });

  describe('PUT /api/cart/:bookId', () => {
    it('should update item quantity', async () => {
      await request(app)
        .post('/api/cart')
        .set(authHeader(token))
        .send({ bookId: book._id.toString() });

      const res = await request(app)
        .put(`/api/cart/${book._id}`)
        .set(authHeader(token))
        .send({ quantity: 5 });

      expect(res.status).toBe(200);
      expect(res.body.items[0].quantity).toBe(5);
    });

    it('should remove item when quantity is 0', async () => {
      await request(app)
        .post('/api/cart')
        .set(authHeader(token))
        .send({ bookId: book._id.toString() });

      const res = await request(app)
        .put(`/api/cart/${book._id}`)
        .set(authHeader(token))
        .send({ quantity: 0 });

      expect(res.status).toBe(200);
      expect(res.body.items).toHaveLength(0);
    });
  });

  describe('DELETE /api/cart/:bookId', () => {
    it('should remove item from cart', async () => {
      await request(app)
        .post('/api/cart')
        .set(authHeader(token))
        .send({ bookId: book._id.toString() });

      const res = await request(app)
        .delete(`/api/cart/${book._id}`)
        .set(authHeader(token));

      expect(res.status).toBe(200);
      expect(res.body.items).toHaveLength(0);
    });
  });

  describe('DELETE /api/cart', () => {
    it('should clear all items from cart', async () => {
      const book2 = await createTestBook({ title: 'Book 2', openLibraryKey: '/works/OL999W' });

      await request(app).post('/api/cart').set(authHeader(token)).send({ bookId: book._id.toString() });
      await request(app).post('/api/cart').set(authHeader(token)).send({ bookId: book2._id.toString() });

      const res = await request(app)
        .delete('/api/cart')
        .set(authHeader(token));

      expect(res.status).toBe(200);
      expect(res.body.message).toBe('Cart cleared');

      const cartRes = await request(app).get('/api/cart').set(authHeader(token));
      expect(cartRes.body.items).toHaveLength(0);
    });
  });
});
