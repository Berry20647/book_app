require('dotenv').config();
const connectDB = require('./config/db');
const seedBooks = require('./config/seed');
const app = require('./app');

connectDB().then(() => {
  seedBooks();
});

const PORT = process.env.PORT || 3000;
app.listen(PORT, () => {
  console.log(`Server running on port ${PORT}`);
});
