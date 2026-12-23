import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:medico/app/medico_app.dart';

void main() {
  testWidgets('opens after the emblem, landscape, and glass animation', (
    tester,
  ) async {
    await tester.pumpWidget(const MedicoApp());

    expect(find.text('Medico'), findsNothing);
    expect(find.byType(Image), findsNWidgets(2));
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));
    expect(find.text('Medico'), findsNothing);
    await tester.pumpAndSettle();

    expect(find.text('Medico'), findsOneWidget);
    expect(find.byType(BackdropFilter), findsOneWidget);
    expect(
      (tester.widget<Image>(find.byType(Image)).image as AssetImage).assetName,
      'assets/ui/splash_art.png',
    );
    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.theme?.colorScheme.primary, const Color(0xff8e4958));
    expect(app.darkTheme?.colorScheme.primary, const Color(0xffffb2bf));
  });
}
