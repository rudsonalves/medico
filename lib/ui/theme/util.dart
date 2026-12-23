import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

TextTheme createTextTheme(
  BuildContext context,
  String bodyFontFamily,
  String displayFontFamily,
) {
  final base = Theme.of(context).textTheme;
  final body = GoogleFonts.getTextTheme(bodyFontFamily, base);
  final display = GoogleFonts.getTextTheme(displayFontFamily, base);

  return display.copyWith(
    bodyLarge: body.bodyLarge,
    bodyMedium: body.bodyMedium,
    bodySmall: body.bodySmall,
    labelLarge: body.labelLarge,
    labelMedium: body.labelMedium,
    labelSmall: body.labelSmall,
  );
}
