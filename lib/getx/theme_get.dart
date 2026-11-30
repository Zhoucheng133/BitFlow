import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeGet extends GetxController {
  static const accents = [
    Color(0xffce591b),
    Color(0xff326fd2),
    Color(0xff288054),
    Color(0xff8256bb),
    Color(0xffbd4873),
    Color(0xff197d85),
  ];
  static const accentNames = [
    'accentOrange',
    'accentBlue',
    'accentGreen',
    'accentViolet',
    'accentRose',
    'accentTeal',
  ];

  final accentIndex = 0.obs;
  final darkMode = false.obs;
  final autoDark = true.obs;
  late final SharedPreferences prefs;

  ThemeMode get mode => autoDark.value
      ? ThemeMode.system
      : darkMode.value
      ? ThemeMode.dark
      : ThemeMode.light;

  Future<void> init() async {
    prefs = await SharedPreferences.getInstance();
    darkMode.value = prefs.getBool('darkMode') ?? false;
    autoDark.value = prefs.getBool('autoDark') ?? true;
    final saved = prefs.getInt('accentIndex') ?? 0;
    accentIndex.value = saved >= 0 && saved < accents.length ? saved : 0;
  }

  Future<void> setAccent(int index) async {
    accentIndex.value = index;
    await prefs.setInt('accentIndex', index);
  }

  Future<void> setMode(ThemeMode value) async {
    autoDark.value = value == ThemeMode.system;
    if (!autoDark.value) darkMode.value = value == ThemeMode.dark;
    await Future.wait([
      prefs.setBool('autoDark', autoDark.value),
      prefs.setBool('darkMode', darkMode.value),
    ]);
  }
}

ThemeData buildAppTheme(Color accent, Brightness brightness) {
  final dark = brightness == Brightness.dark;
  final paper = dark ? const Color(0xff232426) : Colors.white;
  final ink = dark ? const Color(0xfff3efea) : const Color(0xff29262a);
  final canvas = Color.alphaBlend(
    accent.withAlpha(dark ? 6 : 9),
    dark ? const Color(0xff19191b) : const Color(0xfffcfbfa),
  );
  final line = dark ? const Color(0xff424144) : const Color(0xffe8e5e2);
  final base = ColorScheme.fromSeed(seedColor: accent, brightness: brightness);
  final scheme = base.copyWith(
    primary: dark ? Color.lerp(accent, Colors.white, .48) : accent,
    onPrimary: dark ? const Color(0xff231e20) : Colors.white,
    surface: paper,
    surfaceContainerLowest: dark ? const Color(0xff202123) : Colors.white,
    surfaceContainerLow: canvas,
    surfaceContainer: Color.alphaBlend(accent.withAlpha(dark ? 18 : 13), paper),
    primaryContainer: Color.alphaBlend(accent.withAlpha(dark ? 50 : 29), paper),
    onSurface: ink,
    onSurfaceVariant: dark ? const Color(0xffc2bdb9) : const Color(0xff686369),
    outlineVariant: line,
  );
  final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(14));
  final fieldBorder = OutlineInputBorder(
    borderRadius: BorderRadius.circular(12),
    borderSide: BorderSide(color: line),
  );
  return ThemeData(
    useMaterial3: true,
    fontFamily: 'PuHui',
    brightness: brightness,
    colorScheme: scheme,
    scaffoldBackgroundColor: canvas,
    dividerColor: line,
    dividerTheme: DividerThemeData(color: line, thickness: 1, space: 1),
    dialogTheme: DialogThemeData(
      backgroundColor: paper,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      elevation: 4,
    ),
    popupMenuTheme: PopupMenuThemeData(
      color: paper,
      surfaceTintColor: Colors.transparent,
      shape: shape,
      elevation: 3,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: paper,
      hoverColor: Colors.transparent,
      border: fieldBorder,
      enabledBorder: fieldBorder,
      focusedBorder: fieldBorder.copyWith(
        borderSide: BorderSide(color: scheme.primary, width: 1.5),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        elevation: 0,
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
      ),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: scheme.primary,
      foregroundColor: scheme.onPrimary,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      elevation: 2,
    ),
    navigationBarTheme: NavigationBarThemeData(
      height: 68,
      elevation: 0,
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      indicatorColor: scheme.primaryContainer,
      iconTheme: WidgetStateProperty.resolveWith(
        (states) => IconThemeData(
          size: 22,
          color: states.contains(WidgetState.selected)
              ? scheme.primary
              : scheme.onSurfaceVariant,
        ),
      ),
      labelTextStyle: WidgetStateProperty.resolveWith(
        (states) => TextStyle(
          fontSize: 12,
          fontWeight: states.contains(WidgetState.selected)
              ? FontWeight.bold
              : FontWeight.normal,
          color: states.contains(WidgetState.selected)
              ? scheme.primary
              : scheme.onSurfaceVariant,
        ),
      ),
    ),
  );
}
