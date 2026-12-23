import 'package:material_ui/material_ui.dart';

class MaterialTheme {
  final TextTheme textTheme;

  const MaterialTheme(this.textTheme);

  static ColorScheme lightScheme() {
    return const ColorScheme(
      brightness: Brightness.light,
      primary: Color(0xff8e4958),
      surfaceTint: Color(0xff8e4958),
      onPrimary: Color(0xffffffff),
      primaryContainer: Color(0xffffd9de),
      onPrimaryContainer: Color(0xff713340),
      secondary: Color(0xff765a0b),
      onSecondary: Color(0xffffffff),
      secondaryContainer: Color(0xffffdf98),
      onSecondaryContainer: Color(0xff5a4300),
      tertiary: Color(0xff026b5d),
      onTertiary: Color(0xffffffff),
      tertiaryContainer: Color(0xff9ff2e0),
      onTertiaryContainer: Color(0xff005045),
      error: Color(0xffba1a1a),
      onError: Color(0xffffffff),
      errorContainer: Color(0xffffdad6),
      onErrorContainer: Color(0xff93000a),
      surface: Color(0xfffff8f1),
      onSurface: Color(0xff1f1b13),
      onSurfaceVariant: Color(0xff524345),
      outline: Color(0xff847375),
      outlineVariant: Color(0xffd6c2c4),
      shadow: Color(0xff000000),
      scrim: Color(0xff000000),
      inverseSurface: Color(0xff343027),
      inversePrimary: Color(0xffffb2bf),
      primaryFixed: Color(0xffffd9de),
      onPrimaryFixed: Color(0xff3a0716),
      primaryFixedDim: Color(0xffffb2bf),
      onPrimaryFixedVariant: Color(0xff713340),
      secondaryFixed: Color(0xffffdf98),
      onSecondaryFixed: Color(0xff251a00),
      secondaryFixedDim: Color(0xffe7c26c),
      onSecondaryFixedVariant: Color(0xff5a4300),
      tertiaryFixed: Color(0xff9ff2e0),
      onTertiaryFixed: Color(0xff00201b),
      tertiaryFixedDim: Color(0xff83d5c4),
      onTertiaryFixedVariant: Color(0xff005045),
      surfaceDim: Color(0xffe2d9cc),
      surfaceBright: Color(0xfffff8f1),
      surfaceContainerLowest: Color(0xffffffff),
      surfaceContainerLow: Color(0xfffcf2e5),
      surfaceContainer: Color(0xfff6eddf),
      surfaceContainerHigh: Color(0xfff0e7d9),
      surfaceContainerHighest: Color(0xffeae1d4),
    );
  }

  ThemeData light() {
    return theme(lightScheme());
  }

  static ColorScheme lightMediumContrastScheme() {
    return const ColorScheme(
      brightness: Brightness.light,
      primary: Color(0xff5d2230),
      surfaceTint: Color(0xff8e4958),
      onPrimary: Color(0xffffffff),
      primaryContainer: Color(0xff9f5866),
      onPrimaryContainer: Color(0xffffffff),
      secondary: Color(0xff463300),
      onSecondary: Color(0xffffffff),
      secondaryContainer: Color(0xff86691c),
      onSecondaryContainer: Color(0xffffffff),
      tertiary: Color(0xff003e35),
      onTertiary: Color(0xffffffff),
      tertiaryContainer: Color(0xff217a6b),
      onTertiaryContainer: Color(0xffffffff),
      error: Color(0xff740006),
      onError: Color(0xffffffff),
      errorContainer: Color(0xffcf2c27),
      onErrorContainer: Color(0xffffffff),
      surface: Color(0xfffff8f1),
      onSurface: Color(0xff141109),
      onSurfaceVariant: Color(0xff403335),
      outline: Color(0xff5e4f51),
      outlineVariant: Color(0xff7a696b),
      shadow: Color(0xff000000),
      scrim: Color(0xff000000),
      inverseSurface: Color(0xff343027),
      inversePrimary: Color(0xffffb2bf),
      primaryFixed: Color(0xff9f5866),
      onPrimaryFixed: Color(0xffffffff),
      primaryFixedDim: Color(0xff82404e),
      onPrimaryFixedVariant: Color(0xffffffff),
      secondaryFixed: Color(0xff86691c),
      onSecondaryFixed: Color(0xffffffff),
      secondaryFixedDim: Color(0xff6b5100),
      onSecondaryFixedVariant: Color(0xffffffff),
      tertiaryFixed: Color(0xff217a6b),
      onTertiaryFixed: Color(0xffffffff),
      tertiaryFixedDim: Color(0xff006053),
      onTertiaryFixedVariant: Color(0xffffffff),
      surfaceDim: Color(0xffcec5b8),
      surfaceBright: Color(0xfffff8f1),
      surfaceContainerLowest: Color(0xffffffff),
      surfaceContainerLow: Color(0xfffcf2e5),
      surfaceContainer: Color(0xfff0e7d9),
      surfaceContainerHigh: Color(0xffe5dcce),
      surfaceContainerHighest: Color(0xffd9d0c3),
    );
  }

  ThemeData lightMediumContrast() {
    return theme(lightMediumContrastScheme());
  }

  static ColorScheme lightHighContrastScheme() {
    return const ColorScheme(
      brightness: Brightness.light,
      primary: Color(0xff501827),
      surfaceTint: Color(0xff8e4958),
      onPrimary: Color(0xffffffff),
      primaryContainer: Color(0xff743543),
      onPrimaryContainer: Color(0xffffffff),
      secondary: Color(0xff392a00),
      onSecondary: Color(0xffffffff),
      secondaryContainer: Color(0xff5d4600),
      onSecondaryContainer: Color(0xffffffff),
      tertiary: Color(0xff00332b),
      onTertiary: Color(0xffffffff),
      tertiaryContainer: Color(0xff005348),
      onTertiaryContainer: Color(0xffffffff),
      error: Color(0xff600004),
      onError: Color(0xffffffff),
      errorContainer: Color(0xff98000a),
      onErrorContainer: Color(0xffffffff),
      surface: Color(0xfffff8f1),
      onSurface: Color(0xff000000),
      onSurfaceVariant: Color(0xff000000),
      outline: Color(0xff36292b),
      outlineVariant: Color(0xff544547),
      shadow: Color(0xff000000),
      scrim: Color(0xff000000),
      inverseSurface: Color(0xff343027),
      inversePrimary: Color(0xffffb2bf),
      primaryFixed: Color(0xff743543),
      onPrimaryFixed: Color(0xffffffff),
      primaryFixedDim: Color(0xff581f2d),
      onPrimaryFixedVariant: Color(0xffffffff),
      secondaryFixed: Color(0xff5d4600),
      onSecondaryFixed: Color(0xffffffff),
      secondaryFixedDim: Color(0xff413000),
      onSecondaryFixedVariant: Color(0xffffffff),
      tertiaryFixed: Color(0xff005348),
      onTertiaryFixed: Color(0xffffffff),
      tertiaryFixedDim: Color(0xff003a32),
      onTertiaryFixedVariant: Color(0xffffffff),
      surfaceDim: Color(0xffc0b8ab),
      surfaceBright: Color(0xfffff8f1),
      surfaceContainerLowest: Color(0xffffffff),
      surfaceContainerLow: Color(0xfff9efe2),
      surfaceContainer: Color(0xffeae1d4),
      surfaceContainerHigh: Color(0xffdcd3c6),
      surfaceContainerHighest: Color(0xffcec5b8),
    );
  }

  ThemeData lightHighContrast() {
    return theme(lightHighContrastScheme());
  }

  static ColorScheme darkScheme() {
    return const ColorScheme(
      brightness: Brightness.dark,
      primary: Color(0xffffb2bf),
      surfaceTint: Color(0xffffb2bf),
      onPrimary: Color(0xff561d2b),
      primaryContainer: Color(0xff713340),
      onPrimaryContainer: Color(0xffffd9de),
      secondary: Color(0xffe7c26c),
      onSecondary: Color(0xff3f2e00),
      secondaryContainer: Color(0xff5a4300),
      onSecondaryContainer: Color(0xffffdf98),
      tertiary: Color(0xff83d5c4),
      onTertiary: Color(0xff00382f),
      tertiaryContainer: Color(0xff005045),
      onTertiaryContainer: Color(0xff9ff2e0),
      error: Color(0xffffb4ab),
      onError: Color(0xff690005),
      errorContainer: Color(0xff93000a),
      onErrorContainer: Color(0xffffdad6),
      surface: Color(0xff17130b),
      onSurface: Color(0xffeae1d4),
      onSurfaceVariant: Color(0xffd6c2c4),
      outline: Color(0xff9f8c8e),
      outlineVariant: Color(0xff524345),
      shadow: Color(0xff000000),
      scrim: Color(0xff000000),
      inverseSurface: Color(0xffeae1d4),
      inversePrimary: Color(0xff8e4958),
      primaryFixed: Color(0xffffd9de),
      onPrimaryFixed: Color(0xff3a0716),
      primaryFixedDim: Color(0xffffb2bf),
      onPrimaryFixedVariant: Color(0xff713340),
      secondaryFixed: Color(0xffffdf98),
      onSecondaryFixed: Color(0xff251a00),
      secondaryFixedDim: Color(0xffe7c26c),
      onSecondaryFixedVariant: Color(0xff5a4300),
      tertiaryFixed: Color(0xff9ff2e0),
      onTertiaryFixed: Color(0xff00201b),
      tertiaryFixedDim: Color(0xff83d5c4),
      onTertiaryFixedVariant: Color(0xff005045),
      surfaceDim: Color(0xff17130b),
      surfaceBright: Color(0xff3d392f),
      surfaceContainerLowest: Color(0xff110e07),
      surfaceContainerLow: Color(0xff1f1b13),
      surfaceContainer: Color(0xff231f17),
      surfaceContainerHigh: Color(0xff2e2921),
      surfaceContainerHighest: Color(0xff39342b),
    );
  }

  ThemeData dark() {
    return theme(darkScheme());
  }

  static ColorScheme darkMediumContrastScheme() {
    return const ColorScheme(
      brightness: Brightness.dark,
      primary: Color(0xffffd1d7),
      surfaceTint: Color(0xffffb2bf),
      onPrimary: Color(0xff481220),
      primaryContainer: Color(0xffc87a89),
      onPrimaryContainer: Color(0xff000000),
      secondary: Color(0xfffed87f),
      onSecondary: Color(0xff312400),
      secondaryContainer: Color(0xffad8d3d),
      onSecondaryContainer: Color(0xff000000),
      tertiary: Color(0xff99ecda),
      onTertiary: Color(0xff002c25),
      tertiaryContainer: Color(0xff4c9e8f),
      onTertiaryContainer: Color(0xff000000),
      error: Color(0xffffd2cc),
      onError: Color(0xff540003),
      errorContainer: Color(0xffff5449),
      onErrorContainer: Color(0xff000000),
      surface: Color(0xff17130b),
      onSurface: Color(0xffffffff),
      onSurfaceVariant: Color(0xffedd7d9),
      outline: Color(0xffc1adaf),
      outlineVariant: Color(0xff9e8c8e),
      shadow: Color(0xff000000),
      scrim: Color(0xff000000),
      inverseSurface: Color(0xffeae1d4),
      inversePrimary: Color(0xff733442),
      primaryFixed: Color(0xffffd9de),
      onPrimaryFixed: Color(0xff2c000c),
      primaryFixedDim: Color(0xffffb2bf),
      onPrimaryFixedVariant: Color(0xff5d2230),
      secondaryFixed: Color(0xffffdf98),
      onSecondaryFixed: Color(0xff181000),
      secondaryFixedDim: Color(0xffe7c26c),
      onSecondaryFixedVariant: Color(0xff463300),
      tertiaryFixed: Color(0xff9ff2e0),
      onTertiaryFixed: Color(0xff001511),
      tertiaryFixedDim: Color(0xff83d5c4),
      onTertiaryFixedVariant: Color(0xff003e35),
      surfaceDim: Color(0xff17130b),
      surfaceBright: Color(0xff49443a),
      surfaceContainerLowest: Color(0xff0a0703),
      surfaceContainerLow: Color(0xff211d15),
      surfaceContainer: Color(0xff2c271f),
      surfaceContainerHigh: Color(0xff373229),
      surfaceContainerHighest: Color(0xff423d34),
    );
  }

  ThemeData darkMediumContrast() {
    return theme(darkMediumContrastScheme());
  }

  static ColorScheme darkHighContrastScheme() {
    return const ColorScheme(
      brightness: Brightness.dark,
      primary: Color(0xffffebed),
      surfaceTint: Color(0xffffb2bf),
      onPrimary: Color(0xff000000),
      primaryContainer: Color(0xffffacba),
      onPrimaryContainer: Color(0xff210008),
      secondary: Color(0xffffeecf),
      onSecondary: Color(0xff000000),
      secondaryContainer: Color(0xffe3be69),
      onSecondaryContainer: Color(0xff110a00),
      tertiary: Color(0xffb1ffed),
      onTertiary: Color(0xff000000),
      tertiaryContainer: Color(0xff80d2c0),
      onTertiaryContainer: Color(0xff000e0b),
      error: Color(0xffffece9),
      onError: Color(0xff000000),
      errorContainer: Color(0xffffaea4),
      onErrorContainer: Color(0xff220001),
      surface: Color(0xff17130b),
      onSurface: Color(0xffffffff),
      onSurfaceVariant: Color(0xffffffff),
      outline: Color(0xffffebed),
      outlineVariant: Color(0xffd2bec0),
      shadow: Color(0xff000000),
      scrim: Color(0xff000000),
      inverseSurface: Color(0xffeae1d4),
      inversePrimary: Color(0xff733442),
      primaryFixed: Color(0xffffd9de),
      onPrimaryFixed: Color(0xff000000),
      primaryFixedDim: Color(0xffffb2bf),
      onPrimaryFixedVariant: Color(0xff2c000c),
      secondaryFixed: Color(0xffffdf98),
      onSecondaryFixed: Color(0xff000000),
      secondaryFixedDim: Color(0xffe7c26c),
      onSecondaryFixedVariant: Color(0xff181000),
      tertiaryFixed: Color(0xff9ff2e0),
      onTertiaryFixed: Color(0xff000000),
      tertiaryFixedDim: Color(0xff83d5c4),
      onTertiaryFixedVariant: Color(0xff001511),
      surfaceDim: Color(0xff17130b),
      surfaceBright: Color(0xff554f45),
      surfaceContainerLowest: Color(0xff000000),
      surfaceContainerLow: Color(0xff231f17),
      surfaceContainer: Color(0xff343027),
      surfaceContainerHigh: Color(0xff403b31),
      surfaceContainerHighest: Color(0xff4b463c),
    );
  }

  ThemeData darkHighContrast() {
    return theme(darkHighContrastScheme());
  }

  ThemeData theme(ColorScheme colorScheme) => ThemeData(
    useMaterial3: true,
    brightness: colorScheme.brightness,
    colorScheme: colorScheme,
    textTheme: textTheme.apply(
      bodyColor: colorScheme.onSurface,
      displayColor: colorScheme.onSurface,
    ),
    scaffoldBackgroundColor: colorScheme.surface,
    canvasColor: colorScheme.surface,
  );

  List<ExtendedColor> get extendedColors => [];
}

class ExtendedColor {
  final Color seed, value;
  final ColorFamily light;
  final ColorFamily lightHighContrast;
  final ColorFamily lightMediumContrast;
  final ColorFamily dark;
  final ColorFamily darkHighContrast;
  final ColorFamily darkMediumContrast;

  const ExtendedColor({
    required this.seed,
    required this.value,
    required this.light,
    required this.lightHighContrast,
    required this.lightMediumContrast,
    required this.dark,
    required this.darkHighContrast,
    required this.darkMediumContrast,
  });
}

class ColorFamily {
  const ColorFamily({
    required this.color,
    required this.onColor,
    required this.colorContainer,
    required this.onColorContainer,
  });

  final Color color;
  final Color onColor;
  final Color colorContainer;
  final Color onColorContainer;
}
