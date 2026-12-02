import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mac_clean/core/folders/folder_list.dart';
import 'package:mac_clean/core/folders/folders_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/pump_app.dart';

class MockFoldersBloc extends MockBloc<FoldersEvent, FoldersState>
    implements FoldersBloc {}

void main() {
  testBothThemes('the X sits in the middle of its hover', (t, dark) async {
    final bloc = MockFoldersBloc();
    whenListen(
      bloc,
      const Stream<FoldersState>.empty(),
      initialState: const FoldersState(projects: ['/Users/ana/Projects']),
    );
    await pumpApp(
      t,
      BlocProvider<FoldersBloc>.value(
        value: bloc,
        child: const FolderListEditor(FolderList.projects),
      ),
      dark: dark,
    );
    final button = find.byKey(
      FolderListEditor.removeKey('/Users/ana/Projects'),
    );
    final hover = find.descendant(
      of: button,
      matching: find.bySubtype<InkResponse>(),
    );
    expect(
      t.getCenter(find.byIcon(Icons.close)),
      offsetMoreOrLessEquals(t.getCenter(hover.first), epsilon: .5),
    );
    await t.tap(button);
    verify(
      () => bloc.add(
        const FolderRemoved(FolderList.projects, '/Users/ana/Projects'),
      ),
    ).called(1);
  });
}
