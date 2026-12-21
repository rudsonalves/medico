import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:medico/app/medico_app.dart';

void main() {
  testWidgets('shows the Medico theme preview', (tester) async {
    await tester.pumpWidget(const MedicoApp());

    expect(find.text('Medico'), findsNWidgets(2));
    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.theme?.colorScheme.primary, const Color(0xff8e4958));
    expect(app.darkTheme?.colorScheme.primary, const Color(0xffffb2bf));
  });
}
