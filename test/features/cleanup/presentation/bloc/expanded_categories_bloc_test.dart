import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_app_template/features/cleanup/domain/entities/clean_category.dart';
import 'package:flutter_app_template/features/cleanup/presentation/bloc/expanded_categories_bloc.dart';

void main() {
  blocTest<ExpandedCategoriesBloc, ExpandedCategoriesState>(
    'opens and closes a category',
    build: ExpandedCategoriesBloc.new,
    act: (b) => b
      ..add(const CategoryExpansionToggled(CleanCategory.logs))
      ..add(const CategoryExpansionToggled(CleanCategory.logs)),
    expect: () => const [
      ExpandedCategoriesState({CleanCategory.logs}),
      ExpandedCategoriesState(),
    ],
  );
}
