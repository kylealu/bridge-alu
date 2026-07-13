import 'dart:async';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../models/opportunity.dart';
import '../../repositories/opportunity_repository.dart';

class DiscoveryState extends Equatable {
  final bool loading;
  final String category; // 'All' or a category name
  final String query;
  final List<Opportunity> all; // all open, straight from the stream

  const DiscoveryState({
    this.loading = true,
    this.category = 'All',
    this.query = '',
    this.all = const [],
  });

  // Derived list: category + text filter applied client-side, newest first.
  List<Opportunity> get visible {
    var list = all;
    if (category != 'All') {
      list = list.where((o) => o.category == category).toList();
    }
    final q = query.toLowerCase().trim();
    if (q.isNotEmpty) {
      list = list
          .where((o) =>
              o.title.toLowerCase().contains(q) ||
              o.startupName.toLowerCase().contains(q) ||
              o.skillsRequired.any((s) => s.toLowerCase().contains(q)))
          .toList();
    }
    list = [...list]..sort(
        (a, b) => (b.postedAt ?? DateTime(2000)).compareTo(a.postedAt ?? DateTime(2000)));
    return list;
  }

  DiscoveryState copyWith({bool? loading, String? category, String? query, List<Opportunity>? all}) =>
      DiscoveryState(
        loading: loading ?? this.loading,
        category: category ?? this.category,
        query: query ?? this.query,
        all: all ?? this.all,
      );

  @override
  List<Object?> get props => [loading, category, query, all];
}

class DiscoveryCubit extends Cubit<DiscoveryState> {
  final OpportunityRepository _repo;
  StreamSubscription? _sub;

  DiscoveryCubit(this._repo) : super(const DiscoveryState()) {
    // Subscribe to the live open-opportunities stream once. Filters are applied
    // to the cached list, so typing or switching category never re-hits Firestore.
    _sub = _repo.openOpportunities().listen((list) {
      emit(state.copyWith(loading: false, all: list));
    });
  }

  void setCategory(String c) => emit(state.copyWith(category: c));
  void setQuery(String q) => emit(state.copyWith(query: q));

  @override
  Future<void> close() {
    _sub?.cancel();
    return super.close();
  }
}
