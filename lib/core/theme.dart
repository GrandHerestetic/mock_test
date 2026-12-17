import 'package:material_ui/material_ui.dart';

ThemeData buildAppTheme() {
  const seed = Color(0xFF6B3F2A);
  return ThemeData(
    colorScheme: ColorScheme.fromSeed(
      seedColor: seed,
      brightness: Brightness.dark,
    ),
    useMaterial3: true,
  );
}
