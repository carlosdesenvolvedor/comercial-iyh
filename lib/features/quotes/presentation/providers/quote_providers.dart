
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../domain/entities/quote.dart';
import '../../data/repositories/quote_repository_impl.dart';

part 'quote_providers.g.dart';

@riverpod
QuoteRepository quoteRepository(Ref ref) {
  return QuoteRepositoryImpl(FirebaseFirestore.instance);
}

@riverpod
Stream<List<Quote>> quotesStream(Ref ref) {
  ref.keepAlive();
  final repository = ref.watch(quoteRepositoryProvider);
  return repository.getQuotes();
}

@riverpod
class QuoteController extends _$QuoteController {
  @override
  FutureOr<void> build() {}

  Future<void> createQuote(Quote quote) async {
    state = const AsyncLoading();
    final repo = ref.read(quoteRepositoryProvider);
    final result = await AsyncValue.guard(() => repo.createQuote(quote));
    if (ref.mounted) state = result;
  }

  Future<void> updateQuote(Quote quote) async {
    state = const AsyncLoading();
    final repo = ref.read(quoteRepositoryProvider);
    final result = await AsyncValue.guard(() => repo.updateQuote(quote));
    if (ref.mounted) state = result;
  }

  Future<void> deleteQuote(String id) async {
     state = const AsyncLoading();
     final repo = ref.read(quoteRepositoryProvider);
     final result = await AsyncValue.guard(() => repo.deleteQuote(id));
     if (ref.mounted) state = result;
  }
}
