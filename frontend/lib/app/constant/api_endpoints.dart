class ApiEndpoints {
  ApiEndpoints._();

  static const String baseUrl = 'http://192.168.18.12:3000/api';
  static const String login = '/auth/login';
  static const String register = '/auth/register';
  static const String me = '/auth/me';
  static const String updateProfile = '/auth/profile';
  static const String books = '/books';
  static const String recommendedBooks = '/books/recommended';
  static const String searchBooks = '/books/search';
  static const String cart = '/cart';
  static const String orders = '/orders';
  static const String wishlist = '/wishlist';
  static const String seedBooks = '/books/seed';
}
