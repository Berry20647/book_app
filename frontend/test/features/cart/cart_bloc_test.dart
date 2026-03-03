import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:book_haven/core/common/error/failure.dart';
import 'package:book_haven/features/cart/domain/entity/cart_item_entity.dart';
import 'package:book_haven/features/cart/domain/repository/cart_repository.dart';
import 'package:book_haven/features/cart/presentation/view_model/cart_view_model/cart_view_model.dart';
import 'package:book_haven/features/home/domain/entity/book_entity.dart';

class MockCartRepository extends Mock implements CartRepository {}

void main() {
  late MockCartRepository mockCartRepository;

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

  const testCartItem = CartItemEntity(book: testBook, quantity: 1);
  const testCartItem2 = CartItemEntity(book: testBook2, quantity: 2);

  setUp(() {
    mockCartRepository = MockCartRepository();
  });

  setUpAll(() {
    registerFallbackValue(testBook);
  });

  CartViewModel buildViewModel() =>
      CartViewModel(cartRepository: mockCartRepository);

  group('CartViewModel - CartLoadRequested', () {
    blocTest<CartViewModel, CartState>(
      'initial state is CartInitial',
      build: buildViewModel,
      verify: (vm) => expect(vm.state, isA<CartInitial>()),
    );

    blocTest<CartViewModel, CartState>(
      'emits [CartLoading, CartLoaded] on successful load',
      build: () {
        when(() => mockCartRepository.getCartItems())
            .thenAnswer((_) async => const Right([testCartItem]));
        return buildViewModel();
      },
      act: (vm) => vm.add(CartLoadRequested()),
      expect: () => [isA<CartLoading>(), isA<CartLoaded>()],
    );

    blocTest<CartViewModel, CartState>(
      'CartLoaded contains correct items',
      build: () {
        when(() => mockCartRepository.getCartItems())
            .thenAnswer((_) async => const Right([testCartItem, testCartItem2]));
        return buildViewModel();
      },
      act: (vm) => vm.add(CartLoadRequested()),
      verify: (vm) {
        final state = vm.state as CartLoaded;
        expect(state.items, hasLength(2));
        expect(state.items.first.book.title, 'The Godfather');
        expect(state.items.last.quantity, 2);
      },
    );

    blocTest<CartViewModel, CartState>(
      'CartLoaded computes correct subtotal',
      build: () {
        when(() => mockCartRepository.getCartItems())
            .thenAnswer((_) async => const Right([testCartItem, testCartItem2]));
        return buildViewModel();
      },
      act: (vm) => vm.add(CartLoadRequested()),
      verify: (vm) {
        final state = vm.state as CartLoaded;
        expect(state.subtotal, 509 * 1 + 210 * 2);
        expect(state.delivery, 100);
        expect(state.total, state.subtotal + 100);
      },
    );

    blocTest<CartViewModel, CartState>(
      'emits [CartLoading, CartLoaded] with empty items',
      build: () {
        when(() => mockCartRepository.getCartItems())
            .thenAnswer((_) async => const Right([]));
        return buildViewModel();
      },
      act: (vm) => vm.add(CartLoadRequested()),
      verify: (vm) {
        final state = vm.state as CartLoaded;
        expect(state.items, isEmpty);
        expect(state.subtotal, 0);
        expect(state.delivery, 0);
        expect(state.total, 0);
      },
    );

    blocTest<CartViewModel, CartState>(
      'emits [CartLoading, CartError] on failed load',
      build: () {
        when(() => mockCartRepository.getCartItems())
            .thenAnswer((_) async => const Left(ServerFailure('Cart error')));
        return buildViewModel();
      },
      act: (vm) => vm.add(CartLoadRequested()),
      expect: () => [isA<CartLoading>(), isA<CartError>()],
    );

    blocTest<CartViewModel, CartState>(
      'CartError contains correct error message',
      build: () {
        when(() => mockCartRepository.getCartItems())
            .thenAnswer((_) async => const Left(ServerFailure('Network error')));
        return buildViewModel();
      },
      act: (vm) => vm.add(CartLoadRequested()),
      verify: (vm) {
        final state = vm.state as CartError;
        expect(state.message, 'Network error');
      },
    );
  });

  group('CartViewModel - CartItemAdded', () {
    blocTest<CartViewModel, CartState>(
      'emits [CartLoaded] after adding item',
      build: () {
        when(() => mockCartRepository.addToCart(any()))
            .thenAnswer((_) async => const Right(null));
        when(() => mockCartRepository.getCartItems())
            .thenAnswer((_) async => const Right([testCartItem]));
        return buildViewModel();
      },
      act: (vm) => vm.add(const CartItemAdded(testBook)),
      expect: () => [isA<CartLoaded>()],
      verify: (_) {
        verify(() => mockCartRepository.addToCart(testBook)).called(1);
      },
    );
  });

  group('CartViewModel - CartItemRemoved', () {
    blocTest<CartViewModel, CartState>(
      'emits [CartLoaded] after removing item',
      build: () {
        when(() => mockCartRepository.removeFromCart('1'))
            .thenAnswer((_) async => const Right(null));
        when(() => mockCartRepository.getCartItems())
            .thenAnswer((_) async => const Right([]));
        return buildViewModel();
      },
      act: (vm) => vm.add(const CartItemRemoved('1')),
      expect: () => [isA<CartLoaded>()],
      verify: (_) {
        verify(() => mockCartRepository.removeFromCart('1')).called(1);
      },
    );
  });

  group('CartViewModel - CartItemQuantityUpdated', () {
    blocTest<CartViewModel, CartState>(
      'emits [CartLoaded] with updated quantity',
      build: () {
        when(() => mockCartRepository.updateQuantity('1', 3))
            .thenAnswer((_) async => const Right(null));
        when(() => mockCartRepository.getCartItems()).thenAnswer(
            (_) async => const Right([CartItemEntity(book: testBook, quantity: 3)]));
        return buildViewModel();
      },
      act: (vm) =>
          vm.add(const CartItemQuantityUpdated(bookId: '1', quantity: 3)),
      expect: () => [isA<CartLoaded>()],
      verify: (vm) {
        final state = vm.state as CartLoaded;
        expect(state.items.first.quantity, 3);
        verify(() => mockCartRepository.updateQuantity('1', 3)).called(1);
      },
    );
  });

  group('CartViewModel - CartCleared', () {
    blocTest<CartViewModel, CartState>(
      'emits [CartLoaded] with empty items after clear',
      build: () {
        when(() => mockCartRepository.clearCart())
            .thenAnswer((_) async => const Right(null));
        return buildViewModel();
      },
      seed: () => const CartLoaded(items: [testCartItem]),
      act: (vm) => vm.add(CartCleared()),
      expect: () => [
        isA<CartLoaded>().having((s) => s.items, 'items', isEmpty),
      ],
      verify: (_) {
        verify(() => mockCartRepository.clearCart()).called(1);
      },
    );
  });

  group('CartLoaded computed properties', () {
    test('itemCount sums all quantities', () {
      const state = CartLoaded(items: [testCartItem, testCartItem2]);
      expect(state.itemCount, 3);
    });

    test('subtotal sums all totalPrices', () {
      const state = CartLoaded(items: [testCartItem, testCartItem2]);
      expect(state.subtotal, 509 + 420);
    });

    test('delivery is 100 when items exist', () {
      const state = CartLoaded(items: [testCartItem]);
      expect(state.delivery, 100);
    });

    test('delivery is 0 when no items', () {
      const state = CartLoaded(items: []);
      expect(state.delivery, 0);
    });

    test('total is subtotal + delivery', () {
      const state = CartLoaded(items: [testCartItem]);
      expect(state.total, 509 + 100);
    });
  });
}
