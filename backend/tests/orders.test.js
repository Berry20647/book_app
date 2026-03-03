const request = require('supertest');
const app = require('../app');
const { createTestUser, createTestBook, authHeader } = require('./helpers');

require('./setup');

describe('Orders Routes', () => {
  let token;
  let book;

  beforeEach(async () => {
    const testUser = await createTestUser();
    token = testUser.token;
    book = await createTestBook();
  });

  describe('GET /api/orders', () => {
    it('should return empty orders for new user', async () => {
      const res = await request(app)
        .get('/api/orders')
        .set(authHeader(token));

      expect(res.status).toBe(200);
      expect(res.body).toEqual([]);
    });

    it('should return 401 without auth', async () => {
      const res = await request(app).get('/api/orders');
      expect(res.status).toBe(401);
    });
  });

  describe('POST /api/orders', () => {
    it('should place an order with eSewa', async () => {
      const orderData = {
        items: [{ book: book._id, title: book.title, quantity: 1, price: book.price }],
        total: book.price + 100,
        payment: 'eSewa',
      };

      const res = await request(app)
        .post('/api/orders')
        .set(authHeader(token))
        .send(orderData);

      expect(res.status).toBe(201);
      expect(res.body.payment).toBe('eSewa');
      expect(res.body.total).toBe(book.price + 100);
      expect(res.body.items).toHaveLength(1);
    });

    it('should place a COD order with location and phone', async () => {
      const orderData = {
        items: [{ book: book._id, title: book.title, quantity: 2, price: book.price }],
        total: book.price * 2 + 100,
        payment: 'Cash On Delivery',
        location: 'Kathmandu, Thamel',
        phone: '9841234567',
      };

      const res = await request(app)
        .post('/api/orders')
        .set(authHeader(token))
        .send(orderData);

      expect(res.status).toBe(201);
      expect(res.body.payment).toBe('Cash On Delivery');
      expect(res.body.location).toBe('Kathmandu, Thamel');
      expect(res.body.phone).toBe('9841234567');
      expect(res.body.status).toBe('placed');
    });

    it('should return 400 if required fields missing', async () => {
      const res = await request(app)
        .post('/api/orders')
        .set(authHeader(token))
        .send({ items: [] });

      expect(res.status).toBe(400);
      expect(res.body.message).toContain('required');
    });

    it('should return 400 for COD without location/phone', async () => {
      const orderData = {
        items: [{ book: book._id, title: book.title, quantity: 1, price: book.price }],
        total: book.price + 100,
        payment: 'Cash On Delivery',
      };

      const res = await request(app)
        .post('/api/orders')
        .set(authHeader(token))
        .send(orderData);

      expect(res.status).toBe(400);
      expect(res.body.message).toContain('Location and phone');
    });

    it('should clear cart after placing order', async () => {
      await request(app)
        .post('/api/cart')
        .set(authHeader(token))
        .send({ bookId: book._id.toString() });

      await request(app)
        .post('/api/orders')
        .set(authHeader(token))
        .send({
          items: [{ book: book._id, title: book.title, quantity: 1, price: book.price }],
          total: book.price + 100,
          payment: 'eSewa',
        });

      const cartRes = await request(app)
        .get('/api/cart')
        .set(authHeader(token));

      expect(cartRes.body.items).toHaveLength(0);
    });

    it('should return orders sorted by newest first', async () => {
      for (let i = 0; i < 3; i++) {
        await request(app)
          .post('/api/orders')
          .set(authHeader(token))
          .send({
            items: [{ book: book._id, title: `Order ${i}`, quantity: 1, price: 100 }],
            total: 200,
            payment: 'eSewa',
          });
      }

      const res = await request(app)
        .get('/api/orders')
        .set(authHeader(token));

      expect(res.status).toBe(200);
      expect(res.body).toHaveLength(3);
      const dates = res.body.map(o => new Date(o.createdAt).getTime());
      expect(dates[0]).toBeGreaterThanOrEqual(dates[1]);
    });
  });
});
