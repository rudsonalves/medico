import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:medico/ui/pages/game/widgets/instrument_choice.dart';
import 'package:medico/ui/pages/game/widgets/instrument_collection.dart';

void main() {
  testWidgets('instrument dialog selects an icon and collection shows copies', (
    tester,
  ) async {
    int? chosen;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Column(
            children: [
              InstrumentChoice(
                label: 'Instrumento obtido',
                value: null,
                onChanged: (value) => chosen = value,
                enabled: true,
              ),
              const InstrumentCollection(instruments: [1, 2, 2, 3, 4, 4, 4]),
            ],
          ),
        ),
      ),
    );
    expect(find.byType(DropdownButton<int>), findsNothing);
    expect(
      find.descendant(
        of: find.byType(InstrumentCollection),
        matching: find.byType(GridView),
      ),
      findsOneWidget,
    );
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is Image &&
            widget.image is AssetImage &&
            (widget.image as AssetImage).assetName ==
                'assets/instruments/tool-00.png',
      ),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const ValueKey('instrument-choice')));
    await tester.pumpAndSettle();
    expect(find.byType(ChoiceChip), findsNWidgets(7));
    await tester.tap(find.byKey(const ValueKey('instrument-type-4')));
    await tester.pumpAndSettle();
    expect(chosen, 4);
    expect(find.text('3'), findsOneWidget);
    expect(find.byIcon(Icons.add_circle_outline), findsNothing);
    expect(
      find.ancestor(of: find.text('3'), matching: find.byType(CircleAvatar)),
      findsOneWidget,
    );
  });
}
