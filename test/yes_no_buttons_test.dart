import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:medico/ui/components/buttons/yes_no_buttons.dart';

void main() {
  testWidgets('supports no selection before a required answer', (tester) async {
    bool? answer;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: YesNoButtons(
            value: null,
            onChanged: (value) => answer = value,
            yesTooltip: 'Sim',
            noTooltip: 'Não',
          ),
        ),
      ),
    );

    final buttons = tester.widgetList<IconButton>(find.byType(IconButton));
    expect(
      buttons.map((button) => button.style!.backgroundColor!.resolve({})!.a),
      everyElement(closeTo(0.2, 0.01)),
    );
    await tester.tap(find.byTooltip('Não'));
    expect(answer, isFalse);
  });
}
