const request = require('supertest');
const app = require('../app');
const { createTestUser, createTestBook, authHeader } = require('./helpers');

require('./setup');

describe('Books Routes', () => {
  let token;

  beforeEach(async () => {
    const testUser = await createTestUser();
    token = testUser.token;
  });

  describe('GET /api/books', () => {
    it('should return all books', async () => {
      await createTestBook({ title: 'Book 1' });
      await createTestBook({ title: 'Book 2', openLibraryKey: '/works/OL456W' });

      const res = await request(app)
        .get('/api/books')
        .set(authHeader(token));

      expect(res.status).toBe(200);
      expect(res.body).toHaveLength(2);
    });

    it('should filter books by category', async () => {
      await createTestBook({ title: 'Fiction Book', category: 'Fiction' });
      await createTestBook({ title: 'Mystery Book', category: 'Mystery', openLibraryKey: '/works/OL456W' });

      const res = await request(app)
        .get('/api/books?category=Mystery')
        .set(authHeader(token));

      expect(res.status).toBe(200);
      expect(res.body).toHaveLength(1);
      expect(res.body[0].category).toBe('Mystery');
    });

    it('should limit results', async () => {
      for (let i = 0; i < 5; i++) {
        await createTestBook({ title: `Book ${i}`, openLibraryKey: `/works/OL${i}W` });
      }

      const res = await request(app)
        .get('/api/books?limit=3')
        .set(authHeader(token));

      expect(res.status).toBe(200);
      expect(res.body).toHaveLength(3);
    });

    it('should return 401 without auth', async () => {
      const res = await request(app).get('/api/books');
      expect(res.status).toBe(401);
    });
  });

  describe('GET /api/books/recommended', () => {
    it('should return books sorted by rating', async () => {
      await createTestBook({ title: 'Low Rated', rating: 2.0, openLibraryKey: '/works/OL1W' });
      await createTestBook({ title: 'High Rated', rating: 5.0, openLibraryKey: '/works/OL2W' });
      await createTestBook({ title: 'Mid Rated', rating: 3.5, openLibraryKey: '/works/OL3W' });

      const res = await request(app)
        .get('/api/books/recommended')
        .set(authHeader(token));

      expect(res.status).toBe(200);
      expect(res.body[0].title).toBe('High Rated');
      expect(res.body[0].rating).toBe(5.0);
    });

    it('should limit to 10 books', async () => {
      for (let i = 0; i < 15; i++) {
        await createTestBook({ title: `Book ${i}`, openLibraryKey: `/works/OL${i}W` });
      }

      const res = await request(app)
        .get('/api/books/recommended')
        .set(authHeader(token));

      expect(res.status).toBe(200);
      expect(res.body.length).toBeLessThanOrEqual(10);
    });
  });

  describe('GET /api/books/search', () => {
    it('should search books by title', async () => {
      await createTestBook({ title: 'The Godfather', openLibraryKey: '/works/OL1W' });
      await createTestBook({ title: 'Beloved', openLibraryKey: '/works/OL2W' });

      const res = await request(app)
        .get('/api/books/search?q=Godfather')
        .set(authHeader(token));

      expect(res.status).toBe(200);
      expect(res.body).toHaveLength(1);
      expect(res.body[0].title).toBe('The Godfather');
    });

    it('should search books by author', async () => {
      await createTestBook({ title: 'Book 1', author: 'Mario Puzo', openLibraryKey: '/works/OL1W' });
      await createTestBook({ title: 'Book 2', author: 'Toni Morrison', openLibraryKey: '/works/OL2W' });

      const res = await request(app)
        .get('/api/books/search?q=Mario')
        .set(authHeader(token));

      expect(res.status).toBe(200);
      expect(res.body).toHaveLength(1);
      expect(res.body[0].author).toBe('Mario Puzo');
    });

    it('should return empty array for no query', async () => {
      const res = await request(app)
        .get('/api/books/search')
        .set(authHeader(token));

      expect(res.status).toBe(200);
      expect(res.body).toEqual([]);
    });

    it('should be case insensitive', async () => {
      await createTestBook({ title: 'The Godfather' });

      const res = await request(app)
        .get('/api/books/search?q=godfather')
        .set(authHeader(token));

      expect(res.status).toBe(200);
      expect(res.body).toHaveLength(1);
    });
  });

  describe('GET /api/books/:id', () => {
    it('should return a book by ID', async () => {
      const book = await createTestBook({ title: 'Specific Book' });

      const res = await request(app)
        .get(`/api/books/${book._id}`)
        .set(authHeader(token));

      expect(res.status).toBe(200);
      expect(res.body.title).toBe('Specific Book');
    });

    it('should return 404 for non-existent book', async () => {
      const fakeId = '507f1f77bcf86cd799439011';
      const res = await request(app)
        .get(`/api/books/${fakeId}`)
        .set(authHeader(token));

      expect(res.status).toBe(404);
      expect(res.body.message).toBe('Book not found');
    });
  });
});
