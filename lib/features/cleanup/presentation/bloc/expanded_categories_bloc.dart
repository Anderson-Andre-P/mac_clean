import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/clean_category.dart';

final class CategoryExpansionToggled extends Equatable {
  const CategoryExpansionToggled(this.category);

  final CleanCategory category;

  @override
  List<Object?> get props => [category];
}

final class ExpandedCategoriesState extends Equatable {
  const ExpandedCategoriesState([this.expanded = const {}]);

  final Set<CleanCategory> expanded;

  @override
  List<Object?> get props => [expanded];
}

/// Which categories of the review show their items.
class ExpandedCategoriesBloc
    extends Bloc<CategoryExpansionToggled, ExpandedCategoriesState> {
  ExpandedCategoriesBloc() : super(const ExpandedCategoriesState()) {
    on<CategoryExpansionToggled>((event, emit) {
      final current = state.expanded;
      emit(
        ExpandedCategoriesState(
          current.contains(event.category)
              ? current.difference({event.category})
              : {...current, event.category},
        ),
      );
    });
  }
}
