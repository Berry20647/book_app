import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:book_haven/app/use_case/use_case.dart';
import 'package:book_haven/core/common/error/failure.dart';
import 'package:book_haven/features/home/domain/entity/book_entity.dart';
import 'package:book_haven/features/home/domain/use_case/get_recommended_books_usecase.dart';
import 'package:book_haven/features/home/domain/use_case/get_books_by_category_usecase.dart';
import 'package:book_haven/features/home/presentation/view_model/home_view_model/home_view_model.dart';

class MockGetRecommendedBooksUseCase extends Mock
    implements GetRecommendedBooksUseCase {}

class MockGetBooksByCategoryUseCase extends Mock
    implements GetBooksByCategoryUseCase {}

void main() {
  late MockGetRecommendedBooksUseCase mockGetRecommended;
  late MockGetBooksByCategoryUseCase mockGetByCategory;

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
    title: 'Mystery Novel',
    author: 'Author 2',
    price: 800,
    category: 'Mystery',
    rating: 4.5,
  );

  setUp(() {
    mockGetRecommended = MockGetRecommendedBooksUseCase();
    mockGetByCategory = MockGetBooksByCategoryUseCase();
  });

  setUpAll(() {
    registerFallbackValue(NoParams());
    registerFallbackValue(const CategoryParams(category: ''));
  });

  HomeViewModel buildViewModel() => HomeViewModel(
        getRecommendedBooks: mockGetRecommended,
        getBooksByCategory: mockGetByCategory,
      );

  group('HomeViewModel - HomeLoadRequested', () {
    blocTest<HomeViewModel, HomeState>(
      'initial state is HomeInitial',
      build: buildViewModel,
      verify: (vm) => expect(vm.state, isA<HomeInitial>()),
    );

    blocTest<HomeViewModel, HomeState>(
      'emits [HomeLoading, HomeLoaded] on successful load',
      build: () {
        when(() => mockGetRecommended(any()))
            .thenAnswer((_) async => const Right([testBook]));
        when(() => mockGetByCategory(any()))
            .thenAnswer((_) async => const Right([testBook]));
        return buildViewModel();
      },
      act: (vm) => vm.add(HomeLoadRequested()),
      expect: () => [isA<HomeLoading>(), isA<HomeLoaded>()],
    );

    blocTest<HomeViewModel, HomeState>(
      'HomeLoaded contains recommended books and category books',
      build: () {
        when(() => mockGetRecommended(any()))
            .thenAnswer((_) async => const Right([testBook]));
        when(() => mockGetByCategory(any()))
            .thenAnswer((_) async => const Right([testBook, testBook2]));
        return buildViewModel();
      },
      act: (vm) => vm.add(HomeLoadRequested()),
      verify: (vm) {
        final state = vm.state as HomeLoaded;
        expect(state.recommended, hasLength(1));
        expect(state.recommended.first.title, 'Test Book');
        expect(state.categoryBooks, hasLength(2));
        expect(state.selectedCategory, 'Fiction');
      },
    );

    blocTest<HomeViewModel, HomeState>(
      'emits [HomeLoading, HomeError] when recommended books fail',
      build: () {
        when(() => mockGetRecommended(any()))
            .thenAnswer((_) async => const Left(ServerFailure('Failed')));
        when(() => mockGetByCategory(any()))
            .thenAnswer((_) async => const Right([testBook]));
        return buildViewModel();
      },
      act: (vm) => vm.add(HomeLoadRequested()),
      expect: () => [isA<HomeLoading>(), isA<HomeError>()],
    );

    blocTest<HomeViewModel, HomeState>(
      'emits HomeLoaded with empty categoryBooks when category fails',
      build: () {
        when(() => mockGetRecommended(any()))
            .thenAnswer((_) async => const Right([testBook]));
        when(() => mockGetByCategory(any()))
            .thenAnswer((_) async => const Left(ServerFailure('Failed')));
        return buildViewModel();
      },
      act: (vm) => vm.add(HomeLoadRequested()),
      verify: (vm) {
        final state = vm.state as HomeLoaded;
        expect(state.recommended, hasLength(1));
        expect(state.categoryBooks, isEmpty);
      },
    );

    blocTest<HomeViewModel, HomeState>(
      'calls getRecommendedBooks and getBooksByCategory with Fiction',
      build: () {
        when(() => mockGetRecommended(any()))
            .thenAnswer((_) async => const Right([testBook]));
        when(() => mockGetByCategory(any()))
            .thenAnswer((_) async => const Right([testBook]));
        return buildViewModel();
      },
      act: (vm) => vm.add(HomeLoadRequested()),
      verify: (_) {
        verify(() => mockGetRecommended(any())).called(1);
        verify(() => mockGetByCategory(
              const CategoryParams(category: 'Fiction'),
            )).called(1);
      },
    );
  });

  group('HomeViewModel - HomeCategoryChanged', () {
    blocTest<HomeViewModel, HomeState>(
      'emits updated HomeLoaded with new category books',
      build: () {
        when(() => mockGetRecommended(any()))
            .thenAnswer((_) async => const Right([testBook]));
        when(() => mockGetByCategory(any()))
            .thenAnswer((_) async => const Right([testBook2]));
        return buildViewModel();
      },
      seed: () => const HomeLoaded(
        recommended: [testBook],
        categoryBooks: [testBook],
        selectedCategory: 'Fiction',
      ),
      act: (vm) => vm.add(const HomeCategoryChanged('Mystery')),
      expect: () => [
        isA<HomeLoaded>()
            .having((s) => s.isLoadingCategory, 'isLoadingCategory', true)
            .having((s) => s.selectedCategory, 'selectedCategory', 'Mystery'),
        isA<HomeLoaded>()
            .having((s) => s.selectedCategory, 'selectedCategory', 'Mystery'),
      ],
    );

    blocTest<HomeViewModel, HomeState>(
      'preserves recommended books when changing category',
      build: () {
        when(() => mockGetByCategory(any()))
            .thenAnswer((_) async => const Right([testBook2]));
        return buildViewModel();
      },
      seed: () => const HomeLoaded(
        recommended: [testBook],
        categoryBooks: [testBook],
        selectedCategory: 'Fiction',
      ),
      act: (vm) => vm.add(const HomeCategoryChanged('Mystery')),
      verify: (vm) {
        final state = vm.state as HomeLoaded;
        expect(state.recommended, hasLength(1));
        expect(state.recommended.first.title, 'Test Book');
      },
    );

    blocTest<HomeViewModel, HomeState>(
      'emits empty categoryBooks when category fetch fails',
      build: () {
        when(() => mockGetByCategory(any()))
            .thenAnswer((_) async => const Left(ServerFailure('Failed')));
        return buildViewModel();
      },
      seed: () => const HomeLoaded(
        recommended: [testBook],
        categoryBooks: [testBook],
        selectedCategory: 'Fiction',
      ),
      act: (vm) => vm.add(const HomeCategoryChanged('Mystery')),
      verify: (vm) {
        final state = vm.state as HomeLoaded;
        expect(state.categoryBooks, isEmpty);
        expect(state.selectedCategory, 'Mystery');
      },
    );
  });
}
