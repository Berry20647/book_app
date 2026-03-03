import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:book_haven/core/common/error/failure.dart';
import 'package:book_haven/features/home/domain/entity/book_entity.dart';
import 'package:book_haven/features/home/domain/repository/book_repository.dart';
import 'package:book_haven/features/book_detail/presentation/view_model/book_detail_view_model/book_detail_view_model.dart';

class MockBookRepository extends Mock implements BookRepository {}

void main() {
  late MockBookRepository mockBookRepository;

  const testBook = BookEntity(
    id: '1',
    title: 'The Godfather',
    author: 'Mario Puzo',
    price: 509,
    category: 'Fiction',
    rating: 4.5,
    description: 'A classic crime novel',
    coverId: 6507069,
    firstPublishYear: 1969,
  );

  const similarBook1 = BookEntity(
    id: '2',
    title: 'Beloved',
    author: 'Toni Morrison',
    price: 210,
    category: 'Fiction',
    rating: 3.7,
  );

  const similarBook2 = BookEntity(
    id: '3',
    title: 'Babbitt',
    author: 'Sinclair Lewis',
    price: 2458,
    category: 'Fiction',
    rating: 4.3,
  );

  setUp(() {
    mockBookRepository = MockBookRepository();
  });

  BookDetailViewModel buildViewModel() =>
      BookDetailViewModel(bookRepository: mockBookRepository);

  group('BookDetailViewModel - BookDetailLoadRequested', () {
    blocTest<BookDetailViewModel, BookDetailState>(
      'initial state is BookDetailInitial',
      build: buildViewModel,
      verify: (vm) => expect(vm.state, isA<BookDetailInitial>()),
    );

    blocTest<BookDetailViewModel, BookDetailState>(
      'emits [BookDetailLoading, BookDetailLoaded] on successful load by ID',
      build: () {
        when(() => mockBookRepository.getBookDetail('1'))
            .thenAnswer((_) async => const Right(testBook));
        when(() => mockBookRepository.getBooksByCategory('Fiction'))
            .thenAnswer((_) async => const Right([testBook, similarBook1, similarBook2]));
        return buildViewModel();
      },
      act: (vm) => vm.add(const BookDetailLoadRequested('1')),
      expect: () => [isA<BookDetailLoading>(), isA<BookDetailLoaded>()],
    );

    blocTest<BookDetailViewModel, BookDetailState>(
      'BookDetailLoaded excludes current book from similar books',
      build: () {
        when(() => mockBookRepository.getBookDetail('1'))
            .thenAnswer((_) async => const Right(testBook));
        when(() => mockBookRepository.getBooksByCategory('Fiction'))
            .thenAnswer((_) async => const Right([testBook, similarBook1, similarBook2]));
        return buildViewModel();
      },
      act: (vm) => vm.add(const BookDetailLoadRequested('1')),
      verify: (vm) {
        final state = vm.state as BookDetailLoaded;
        expect(state.book.id, '1');
        expect(state.similarBooks, hasLength(2));
        expect(state.similarBooks.any((b) => b.id == '1'), false);
      },
    );

    blocTest<BookDetailViewModel, BookDetailState>(
      'emits [BookDetailLoading, BookDetailError] when book not found',
      build: () {
        when(() => mockBookRepository.getBookDetail('999'))
            .thenAnswer((_) async => const Left(ServerFailure('Book not found')));
        return buildViewModel();
      },
      act: (vm) => vm.add(const BookDetailLoadRequested('999')),
      expect: () => [isA<BookDetailLoading>(), isA<BookDetailError>()],
    );

    blocTest<BookDetailViewModel, BookDetailState>(
      'BookDetailError contains correct error message',
      build: () {
        when(() => mockBookRepository.getBookDetail('999'))
            .thenAnswer((_) async => const Left(ServerFailure('Book not found')));
        return buildViewModel();
      },
      act: (vm) => vm.add(const BookDetailLoadRequested('999')),
      verify: (vm) {
        final state = vm.state as BookDetailError;
        expect(state.message, 'Book not found');
      },
    );

    blocTest<BookDetailViewModel, BookDetailState>(
      'limits similar books to 6',
      build: () {
        final manyBooks = List.generate(
          10,
          (i) => BookEntity(
            id: '${i + 10}',
            title: 'Book $i',
            author: 'Author',
            price: 500,
            category: 'Fiction',
            rating: 4.0,
          ),
        );
        when(() => mockBookRepository.getBookDetail('1'))
            .thenAnswer((_) async => const Right(testBook));
        when(() => mockBookRepository.getBooksByCategory('Fiction'))
            .thenAnswer((_) async => Right(manyBooks));
        return buildViewModel();
      },
      act: (vm) => vm.add(const BookDetailLoadRequested('1')),
      verify: (vm) {
        final state = vm.state as BookDetailLoaded;
        expect(state.similarBooks.length, lessThanOrEqualTo(6));
      },
    );
  });

  group('BookDetailViewModel - BookDetailLoadWithEntity', () {
    blocTest<BookDetailViewModel, BookDetailState>(
      'emits [BookDetailLoaded] with entity and similar books',
      build: () {
        when(() => mockBookRepository.getBooksByCategory('Fiction'))
            .thenAnswer((_) async => const Right([testBook, similarBook1, similarBook2]));
        return buildViewModel();
      },
      act: (vm) => vm.add(const BookDetailLoadWithEntity(testBook)),
      expect: () => [isA<BookDetailLoaded>()],
    );

    blocTest<BookDetailViewModel, BookDetailState>(
      'BookDetailLoaded has correct book entity passed directly',
      build: () {
        when(() => mockBookRepository.getBooksByCategory('Fiction'))
            .thenAnswer((_) async => const Right([similarBook1, similarBook2]));
        return buildViewModel();
      },
      act: (vm) => vm.add(const BookDetailLoadWithEntity(testBook)),
      verify: (vm) {
        final state = vm.state as BookDetailLoaded;
        expect(state.book.title, 'The Godfather');
        expect(state.book.author, 'Mario Puzo');
        expect(state.book.price, 509);
      },
    );

    blocTest<BookDetailViewModel, BookDetailState>(
      'emits BookDetailLoaded with empty similar when fetch fails',
      build: () {
        when(() => mockBookRepository.getBooksByCategory('Fiction'))
            .thenAnswer((_) async => const Left(ServerFailure('Failed')));
        return buildViewModel();
      },
      act: (vm) => vm.add(const BookDetailLoadWithEntity(testBook)),
      verify: (vm) {
        final state = vm.state as BookDetailLoaded;
        expect(state.book.title, 'The Godfather');
        expect(state.similarBooks, isEmpty);
      },
    );
  });
}
