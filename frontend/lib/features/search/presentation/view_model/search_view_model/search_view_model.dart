import 'dart:async';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../home/domain/entity/book_entity.dart';
import '../../../domain/use_case/search_books_usecase.dart';

part 'search_event.dart';
part 'search_state.dart';

class SearchViewModel extends Bloc<SearchEvent, SearchState> {
  final SearchBooksUseCase searchBooksUseCase;
  Timer? _debounce;

  SearchViewModel({required this.searchBooksUseCase}) : super(const SearchInitial()) {
    on<SearchQueryChanged>(_onQueryChanged);
    on<SearchSubmitted>(_onSubmitted);
    on<SearchCleared>(_onCleared);
  }

  Future<void> _onQueryChanged(SearchQueryChanged event, Emitter<SearchState> emit) async {
    if (event.query.isEmpty) { emit(const SearchInitial()); return; }
    emit(SearchLoading());
    _debounce?.cancel();
    final completer = Completer<void>();
    _debounce = Timer(const Duration(milliseconds: 400), () async {
      final result = await searchBooksUseCase(SearchParams(query: event.query));
      result.fold(
        (failure) { if (!emit.isDone) emit(SearchError(failure.message)); },
        (books) { if (!emit.isDone) { if (books.isEmpty) emit(SearchEmpty()); else emit(SearchLoaded(books: books, query: event.query)); } },
      );
      completer.complete();
    });
    await completer.future;
  }

  Future<void> _onSubmitted(SearchSubmitted event, Emitter<SearchState> emit) async {
    if (event.query.isEmpty) return;
    emit(SearchLoading());
    final result = await searchBooksUseCase(SearchParams(query: event.query));
    result.fold(
      (failure) => emit(SearchError(failure.message)),
      (books) { if (books.isEmpty) emit(SearchEmpty()); else emit(SearchLoaded(books: books, query: event.query)); },
    );
  }

  Future<void> _onCleared(SearchCleared event, Emitter<SearchState> emit) async {
    emit(const SearchInitial());
  }

  @override
  Future<void> close() { _debounce?.cancel(); return super.close(); }
}
