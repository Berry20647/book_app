import 'package:equatable/equatable.dart';

class BookEntity extends Equatable {
  final String id;
  final String title;
  final String author;
  final int? coverId;
  final double price;
  final String category;
  final double rating;
  final String? description;
  final int? firstPublishYear;

  const BookEntity({
    required this.id, required this.title, required this.author,
    this.coverId, required this.price, required this.category,
    required this.rating, this.description, this.firstPublishYear,
  });

  String get coverUrl => coverId != null ? 'https://covers.openlibrary.org/b/id/$coverId-M.jpg' : '';
  String get coverUrlLarge => coverId != null ? 'https://covers.openlibrary.org/b/id/$coverId-L.jpg' : '';
  bool get hasCover => coverId != null;

  BookEntity copyWith({String? description}) {
    return BookEntity(id: id, title: title, author: author, coverId: coverId, price: price, category: category, rating: rating, description: description ?? this.description, firstPublishYear: firstPublishYear);
  }

  @override
  List<Object?> get props => [id, title, author, coverId, price, category, rating, description, firstPublishYear];
}
