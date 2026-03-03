import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:book_haven/core/common/error/failure.dart';
import 'package:book_haven/features/home/domain/entity/book_entity.dart';
import 'package:book_haven/features/search/domain/use_case/search_books_usecase.dart';
import 'package:book_haven/features/search/presentation/view_model/search_view_model/search_view_model.dart';

class MockSearchBooksUseCase extends Mock implements SearchBooksUseCase {}

void main() {
  late MockSearchBooksUseCase mockSearchUseCase;

  const testBook = BookEntity(
    id: '1',
    title: 'Test Book',
    author: 'Author',
    price: 500,
    category: 'Fiction',
    rating: 4.0,
  );

  const testBook2 = BookEntity(
    id: '2',
    title: 'Another Book',
    author: 'Author 2',
    price: 600,
    category: 'Mystery',
    rating: 3.5,
  );

  setUp(() {
    mockSearchUseCase = MockSearchBooksUseCase();
  });

  setUpAll(() {
    registerFallbackValue(const SearchParams(query: ''));
  });

  SearchViewModel buildViewModel() =>
      SearchViewModel(searchBooksUseCase: mockSearchUseCase);

  group('SearchViewModel - SearchSubmitted', () {
    blocTest<SearchViewModel, SearchState>(
      'initial state is SearchInitial',
      build: buildViewModel,
      verify: (vm) => expect(vm.state, isA<SearchInitial>()),
    );

    blocTest<SearchViewModel, SearchState>(
      'emits [SearchLoading, SearchLoaded] on successful search',
      build: () {
        when(() => mockSearchUseCase(any()))
            .thenAnswer((_) async => const Right([testBook]));
        return buildViewModel();
      },
      act: (vm) => vm.add(const SearchSubmitted('test')),
      expect: () => [isA<SearchLoading>(), isA<SearchLoaded>()],
    );

    blocTest<SearchViewModel, SearchState>(
      'SearchLoaded contains correct books and query',
      build: () {
        when(() => mockSearchUseCase(any()))
            .thenAnswer((_) async => const Right([testBook, testBook2]));
        return buildViewModel();
      },
      act: (vm) => vm.add(const SearchSubmitted('book')),
      verify: (vm) {
        final state = vm.state as SearchLoaded;
        expect(state.books, hasLength(2));
        expect(state.query, 'book');
        expect(state.books.first.title, 'Test Book');
      },
    );

    blocTest<SearchViewModel, SearchState>(
      'emits [SearchLoading, SearchEmpty] when no results found',
      build: () {
        when(() => mockSearchUseCase(any()))
            .thenAnswer((_) async => const Right([]));
        return buildViewModel();
      },
      act: (vm) => vm.add(const SearchSubmitted('nonexistent')),
      expect: () => [isA<SearchLoading>(), isA<SearchEmpty>()],
    );

    blocTest<SearchViewModel, SearchState>(
      'emits [SearchLoading, SearchError] on failed search',
      build: () {
        when(() => mockSearchUseCase(any()))
            .thenAnswer((_) async => const Left(ServerFailure('Search failed')));
        return buildViewModel();
      },
      act: (vm) => vm.add(const SearchSubmitted('test')),
      expect: () => [isA<SearchLoading>(), isA<SearchError>()],
    );

    blocTest<SearchViewModel, SearchState>(
      'SearchError contains correct error message',
      build: () {
        when(() => mockSearchUseCase(any()))
            .thenAnswer((_) async => const Left(ServerFailure('Network error')));
        return buildViewModel();
      },
      act: (vm) => vm.add(const SearchSubmitted('test')),
      verify: (vm) {
        final state = vm.state as SearchError;
        expect(state.message, 'Network error');
      },
    );

    blocTest<SearchViewModel, SearchState>(
      'does nothing when empty query submitted',
      build: buildViewModel,
      act: (vm) => vm.add(const SearchSubmitted('')),
      expect: () => [],
    );

    blocTest<SearchViewModel, SearchState>(
      'calls search use case with correct params',
      build: () {
        when(() => mockSearchUseCase(any()))
            .thenAnswer((_) async => const Right([testBook]));
        return buildViewModel();
      },
      act: (vm) => vm.add(const SearchSubmitted('flutter')),
      verify: (_) {
        verify(() => mockSearchUseCase(
              const SearchParams(query: 'flutter'),
            )).called(1);
      },
    );
  });

  group('SearchViewModel - SearchCleared', () {
    blocTest<SearchViewModel, SearchState>(
      'emits [SearchInitial] when cleared',
      build: buildViewModel,
      seed: () => const SearchLoaded(books: [testBook], query: 'test'),
      act: (vm) => vm.add(SearchCleared()),
      expect: () => [isA<SearchInitial>()],
    );
  });
}
