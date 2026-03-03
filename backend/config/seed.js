const axios = require('axios');
const Book = require('../models/Book');

const seedBooks = async () => {
  const count = await Book.countDocuments();
  if (count > 0) {
    console.log(`Database already has ${count} books. Skipping seed.`);
    return;
  }

  console.log('No books found. Seeding database from Open Library...');

  const queryMap = [
    { query: 'fiction bestseller', defaultCategory: 'Fiction' },
    { query: 'biography memoir', defaultCategory: 'Biography' },
    { query: 'comics graphic novel manga', defaultCategory: 'Comics' },
    { query: 'mystery detective thriller', defaultCategory: 'Mystery' },
    { query: 'anime manga japanese light novel', defaultCategory: 'Anime' },
    { query: 'nepal nepali books', defaultCategory: 'Fiction' },
  ];

  let totalSeeded = 0;

  for (const { query, defaultCategory } of queryMap) {
    try {
      const response = await axios.get(
        `https://openlibrary.org/search.json?q=${encodeURIComponent(query)}&limit=15`
      );

      const docs = response.data.docs || [];

      for (const doc of docs) {
        const existing = await Book.findOne({ openLibraryKey: doc.key });
        if (existing) continue;

        let category = defaultCategory;
        const subjects = (doc.subject || []).map(s => s.toLowerCase());
        for (const lower of subjects) {
          if (lower.includes('biography') || lower.includes('memoir') || lower.includes('autobiography')) { category = 'Biography'; break; }
          if (lower.includes('comics') || lower.includes('comic') || lower.includes('graphic novel')) { category = 'Comics'; break; }
          if (lower.includes('mystery') || lower.includes('detective') || lower.includes('thriller')) { category = 'Mystery'; break; }
          if (lower.includes('anime') || lower.includes('manga')) { category = 'Anime'; break; }
        }

        const rating = doc.ratings_average
          ? Math.min(5, Math.max(1, doc.ratings_average))
          : 3.0 + (Math.random() * 2);

        const price = Math.round(199 + Math.random() * 2301);

        await Book.create({
          title: doc.title || 'Unknown Title',
          author: (doc.author_name && doc.author_name[0]) || 'Unknown Author',
          coverId: doc.cover_i || null,
          price,
          category,
          rating: parseFloat(rating.toFixed(1)),
          description: Array.isArray(doc.first_sentence) ? doc.first_sentence[0] : (doc.first_sentence || ''),
          firstPublishYear: doc.first_publish_year || null,
          openLibraryKey: doc.key || '',
        });
        totalSeeded++;
      }
    } catch (err) {
      console.error(`Failed to seed query "${query}": ${err.message}`);
    }
  }

  const total = await Book.countDocuments();
  console.log(`Seeded ${totalSeeded} books. Total books in database: ${total}`);
};

module.exports = seedBooks;
