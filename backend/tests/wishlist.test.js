const request = require('supertest');
const app = require('../app');
const { createTestUser, createTestBook, authHeader } = require('./helpers');

require('./setup');

describe('Wishlist Routes', () => {
  let token;
  let book;

  beforeEach(async () => {
    const testUser = await createTestUser();
    token = testUser.token;
    book = await createTestBook();
  });

  describe('GET /api/wishlist', () => {
    it('should return empty wishlist for new user', async () => {
      const res = await request(app)
        .get('/api/wishlist')
        .set(authHeader(token));

      expect(res.status).toBe(200);
      expect(res.body.books).toEqual([]);
    });

    it('should return 401 without auth', async () => {
      const res = await request(app).get('/api/wishlist');
      expect(res.status).toBe(401);
    });
  });

  describe('POST /api/wishlist (toggle)', () => {
    it('should add book to wishlist', async () => {
      const res = await request(app)
        .post('/api/wishlist')
        .set(authHeader(token))
        .send({ bookId: book._id.toString() });

      expect(res.status).toBe(200);
      expect(res.body.books).toHaveLength(1);
      expect(res.body.books[0].title).toBe('Test Book');
    });

    it('should remove book from wishlist if already present (toggle)', async () => {
      await request(app)
        .post('/api/wishlist')
        .set(authHeader(token))
        .send({ bookId: book._id.toString() });

      const res = await request(app)
        .post('/api/wishlist')
        .set(authHeader(token))
        .send({ bookId: book._id.toString() });

      expect(res.status).toBe(200);
      expect(res.body.books).toHaveLength(0);
    });

    it('should handle multiple books in wishlist', async () => {
      const book2 = await createTestBook({ title: 'Book 2', openLibraryKey: '/works/OL999W' });

      await request(app)
        .post('/api/wishlist')
        .set(authHeader(token))
        .send({ bookId: book._id.toString() });

      const res = await request(app)
        .post('/api/wishlist')
        .set(authHeader(token))
        .send({ bookId: book2._id.toString() });

      expect(res.status).toBe(200);
      expect(res.body.books).toHaveLength(2);
    });
  });

  describe('DELETE /api/wishlist/:bookId', () => {
    it('should remove specific book from wishlist', async () => {
      const book2 = await createTestBook({ title: 'Book 2', openLibraryKey: '/works/OL999W' });

      await request(app)
        .post('/api/wishlist')
        .set(authHeader(token))
        .send({ bookId: book._id.toString() });

      await request(app)
        .post('/api/wishlist')
        .set(authHeader(token))
        .send({ bookId: book2._id.toString() });

      const res = await request(app)
        .delete(`/api/wishlist/${book._id}`)
        .set(authHeader(token));

      expect(res.status).toBe(200);
      expect(res.body.books).toHaveLength(1);
      expect(res.body.books[0].title).toBe('Book 2');
    });

    it('should return 404 if wishlist not found', async () => {
      const res = await request(app)
        .delete(`/api/wishlist/${book._id}`)
        .set(authHeader(token));

      expect(res.status).toBe(404);
    });
  });
});
