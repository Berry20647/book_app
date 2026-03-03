import 'package:dio/dio.dart';
import '../../../../../app/constant/api_endpoints.dart';
import '../../../../../core/common/error/exceptions.dart';
import '../../dto/model/book_api_model.dart';

abstract class BookRemoteDataSource {
  Future<List<BookApiModel>> getRecommendedBooks();
  Future<List<BookApiModel>> getBooksByCategory(String category);
  Future<List<BookApiModel>> searchBooks(String query, {int limit = 20});
  Future<BookApiModel> getBookDetail(String bookId);
}

class BookRemoteDataSourceImpl implements BookRemoteDataSource {
  final Dio dio;
  BookRemoteDataSourceImpl({required this.dio});

  @override
  Future<List<BookApiModel>> getRecommendedBooks() async {
    try {
      final response = await dio.get(ApiEndpoints.recommendedBooks);
      return (response.data as List).map((j) => BookApiModel.fromJson(j)).toList();
    } on DioException catch (e) {
      throw ServerException(e.response?.data?['message'] ?? 'Failed to fetch recommended books');
    }
  }

  @override
  Future<List<BookApiModel>> getBooksByCategory(String category) async {
    try {
      final response = await dio.get(ApiEndpoints.books, queryParameters: {'category': category, 'limit': 20});
      return (response.data as List).map((j) => BookApiModel.fromJson(j)).toList();
    } on DioException catch (e) {
      throw ServerException(e.response?.data?['message'] ?? 'Failed to fetch books');
    }
  }

  @override
  Future<List<BookApiModel>> searchBooks(String query, {int limit = 20}) async {
    try {
      final response = await dio.get(ApiEndpoints.searchBooks, queryParameters: {'q': query, 'limit': limit});
      return (response.data as List).map((j) => BookApiModel.fromJson(j)).toList();
    } on DioException catch (e) {
      throw ServerException(e.response?.data?['message'] ?? 'Failed to search books');
    }
  }

  @override
  Future<BookApiModel> getBookDetail(String bookId) async {
    try {
      final response = await dio.get('${ApiEndpoints.books}/$bookId');
      return BookApiModel.fromJson(response.data);
    } on DioException catch (e) {
      throw ServerException(e.response?.data?['message'] ?? 'Failed to get book detail');
    }
  }
}
