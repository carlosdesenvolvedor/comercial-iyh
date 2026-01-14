import 'package:flutter_riverpod/flutter_riverpod.dart';

class ComparisonItem {
  final String platform;
  final String productName;
  final double price;
  final String? url;
  final String? observations;

  ComparisonItem({
    required this.platform,
    required this.productName,
    required this.price,
    this.url,
    this.observations,
  });
}

class ComparisonNotifier extends Notifier<List<ComparisonItem>> {
  @override
  List<ComparisonItem> build() {
    return [];
  }

  void addItem(ComparisonItem item) {
    state = [...state, item];
  }

  void clear() {
    state = [];
  }

  void removeItem(int index) {
    state = [
      for (int i = 0; i < state.length; i++)
        if (i != index) state[i]
    ];
  }
}

final comparisonProvider = NotifierProvider<ComparisonNotifier, List<ComparisonItem>>(ComparisonNotifier.new);
