import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:book_haven/features/home/domain/entity/book_entity.dart';
import 'package:book_haven/features/profile/data/data_source/remote_datasource/profile_remote_datasource.dart';
import 'package:book_haven/features/profile/presentation/view_model/profile_view_model/profile_view_model.dart';

class MockProfileRemoteDataSource extends Mock
    implements ProfileRemoteDataSource {}

void main() {
  late MockProfileRemoteDataSource mockDataSource;

  const testBook = BookEntity(
    id: '1',
    title: 'The Godfather',
    author: 'Mario Puzo',
    price: 509,
    category: 'Fiction',
    rating: 4.5,
  );

  const testBook2 = BookEntity(
    id: '2',
    title: 'Beloved',
    author: 'Toni Morrison',
    price: 210,
    category: 'Fiction',
    rating: 3.7,
  );

  final testOrder = {
    'items': [
      {'bookId': '1', 'title': 'The Godfather', 'quantity': 1, 'price': 509}
    ],
    'total': 609.0,
    'paymentMethod': 'Cash On Delivery',
  };

  setUp(() {
    mockDataSource = MockProfileRemoteDataSource();
  });

  setUpAll(() {
    registerFallbackValue(testBook);
    registerFallbackValue(<String, dynamic>{});
  });

  ProfileViewModel buildViewModel() =>
      ProfileViewModel(remoteDataSource: mockDataSource);

  group('ProfileViewModel - ProfileLoadRequested', () {
    blocTest<ProfileViewModel, ProfileState>(
      'initial state is ProfileInitial',
      build: buildViewModel,
      verify: (vm) => expect(vm.state, isA<ProfileInitial>()),
    );

    blocTest<ProfileViewModel, ProfileState>(
      'emits [ProfileLoading, ProfileLoaded] on successful load',
      build: () {
        when(() => mockDataSource.getWishlist())
            .thenAnswer((_) async => [testBook]);
        when(() => mockDataSource.getOrders())
            .thenAnswer((_) async => [testOrder]);
        return buildViewModel();
      },
      act: (vm) => vm.add(ProfileLoadRequested()),
      expect: () => [isA<ProfileLoading>(), isA<ProfileLoaded>()],
    );

    blocTest<ProfileViewModel, ProfileState>(
      'ProfileLoaded contains correct wishlist and orders',
      build: () {
        when(() => mockDataSource.getWishlist())
            .thenAnswer((_) async => [testBook, testBook2]);
        when(() => mockDataSource.getOrders())
            .thenAnswer((_) async => [testOrder]);
        return buildViewModel();
      },
      act: (vm) => vm.add(ProfileLoadRequested()),
      verify: (vm) {
        final state = vm.state as ProfileLoaded;
        expect(state.wishlist, hasLength(2));
        expect(state.wishlist.first.title, 'The Godfather');
        expect(state.orders, hasLength(1));
      },
    );

    blocTest<ProfileViewModel, ProfileState>(
      'ProfileLoaded with empty wishlist and orders',
      build: () {
        when(() => mockDataSource.getWishlist())
            .thenAnswer((_) async => []);
        when(() => mockDataSource.getOrders())
            .thenAnswer((_) async => []);
        return buildViewModel();
      },
      act: (vm) => vm.add(ProfileLoadRequested()),
      verify: (vm) {
        final state = vm.state as ProfileLoaded;
        expect(state.wishlist, isEmpty);
        expect(state.orders, isEmpty);
      },
    );

    blocTest<ProfileViewModel, ProfileState>(
      'emits [ProfileLoading, ProfileError] on failure',
      build: () {
        when(() => mockDataSource.getWishlist())
            .thenThrow(Exception('Network error'));
        return buildViewModel();
      },
      act: (vm) => vm.add(ProfileLoadRequested()),
      expect: () => [isA<ProfileLoading>(), isA<ProfileError>()],
    );

    blocTest<ProfileViewModel, ProfileState>(
      'ProfileError contains error message',
      build: () {
        when(() => mockDataSource.getWishlist())
            .thenThrow(Exception('Failed to fetch'));
        return buildViewModel();
      },
      act: (vm) => vm.add(ProfileLoadRequested()),
      verify: (vm) {
        final state = vm.state as ProfileError;
        expect(state.message, contains('Failed to fetch'));
      },
    );
  });

  group('ProfileViewModel - ProfileWishlistToggled', () {
    blocTest<ProfileViewModel, ProfileState>(
      'emits [ProfileLoaded] after toggling wishlist',
      build: () {
        when(() => mockDataSource.toggleWishlist('1'))
            .thenAnswer((_) async {});
        when(() => mockDataSource.getWishlist())
            .thenAnswer((_) async => [testBook]);
        when(() => mockDataSource.getOrders())
            .thenAnswer((_) async => []);
        return buildViewModel();
      },
      act: (vm) => vm.add(const ProfileWishlistToggled(testBook)),
      expect: () => [isA<ProfileLoaded>()],
      verify: (_) {
        verify(() => mockDataSource.toggleWishlist('1')).called(1);
      },
    );

    blocTest<ProfileViewModel, ProfileState>(
      'emits [ProfileError] when wishlist toggle fails',
      build: () {
        when(() => mockDataSource.toggleWishlist('1'))
            .thenThrow(Exception('Toggle failed'));
        return buildViewModel();
      },
      act: (vm) => vm.add(const ProfileWishlistToggled(testBook)),
      expect: () => [isA<ProfileError>()],
    );
  });

  group('ProfileViewModel - ProfileOrderAdded', () {
    blocTest<ProfileViewModel, ProfileState>(
      'emits [ProfileLoaded] after placing order',
      build: () {
        when(() => mockDataSource.placeOrder(any()))
            .thenAnswer((_) async {});
        when(() => mockDataSource.getWishlist())
            .thenAnswer((_) async => []);
        when(() => mockDataSource.getOrders())
            .thenAnswer((_) async => [testOrder]);
        return buildViewModel();
      },
      act: (vm) => vm.add(ProfileOrderAdded(testOrder)),
      expect: () => [isA<ProfileLoaded>()],
      verify: (vm) {
        final state = vm.state as ProfileLoaded;
        expect(state.orders, hasLength(1));
        verify(() => mockDataSource.placeOrder(any())).called(1);
      },
    );

    blocTest<ProfileViewModel, ProfileState>(
      'emits [ProfileError] when order placement fails',
      build: () {
        when(() => mockDataSource.placeOrder(any()))
            .thenThrow(Exception('Order failed'));
        return buildViewModel();
      },
      act: (vm) => vm.add(ProfileOrderAdded(testOrder)),
      expect: () => [isA<ProfileError>()],
    );
  });
}
