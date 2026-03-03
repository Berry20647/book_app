import '../../../domain/entity/book_entity.dart';

class BookApiModel extends BookEntity {
  const BookApiModel({
    required super.id, required super.title, required super.author,
    super.coverId, required super.price, required super.category,
    required super.rating, super.description, super.firstPublishYear,
  });

  factory BookApiModel.fromJson(Map<String, dynamic> json) {
    return BookApiModel(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      title: json['title'] ?? 'Unknown Title',
      author: json['author'] ?? 'Unknown Author',
      coverId: json['coverId'] as int?,
      price: (json['price'] as num?)?.toDouble() ?? 0,
      category: json['category'] ?? 'Fiction',
      rating: (json['rating'] as num?)?.toDouble() ?? 3.5,
      description: json['description'] as String?,
      firstPublishYear: json['firstPublishYear'] as int?,
    );
  }

  Map<String, dynamic> toJson() {
    return {'id': id, 'title': title, 'author': author, 'coverId': coverId, 'price': price, 'category': category, 'rating': rating, 'description': description, 'firstPublishYear': firstPublishYear};
  }
}
