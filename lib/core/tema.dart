import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Telefon menüsündeki ad AndroidManifest.xml'de ayrıca yazar.
const uygulamaAdi = 'Telraf';

/// Renkler specs/04, bölüm 2. Ekranlarda başka renk kodu yazılmaz.
abstract final class Renk {
  static const zemin = Color(0xFFF3F5F4);
  static const yuzey = Color(0xFFFFFFFF);
  static const cizgi = Color(0xFFDCE2DF);
  static const cizgiGuclu = Color(0xFF7C8A84);
  static const murekkep = Color(0xFF14211D);
  static const ikincil = Color(0xFF52605A);
  static const ana = Color(0xFF0B6B57);
  static const etiket = Color(0xFFF2C230);
  static const hata = Color(0xFFB3261E);
}

abstract final class Bosluk {
  static const xs = 4.0, s = 8.0, m = 12.0, l = 16.0, xl = 24.0;
}

abstract final class Yazi {
  static const _tab = [FontFeature.tabularFigures()];
  static const _t = TextStyle(
    fontFamily: 'IBMPlexSans',
    color: Renk.murekkep,
    fontFeatures: _tab,
    height: 1.35,
    letterSpacing: 0,
  );
  static final kucuk = _t.copyWith(fontSize: 13, color: Renk.ikincil);
  static final govde = _t.copyWith(fontSize: 15);
  static final ikincil = govde.copyWith(color: Renk.ikincil);
  static final guclu = _t.copyWith(fontSize: 17, fontWeight: FontWeight.w600);
  static final baslik = _t.copyWith(
    fontSize: 22,
    fontWeight: FontWeight.w600,
    height: 1.2,
  );
  static final buyuk = _t.copyWith(
    fontSize: 30,
    fontWeight: FontWeight.w700,
    height: 1.15,
  );
}

const sureKisa = Duration(milliseconds: 200);

ThemeData tema() {
  const renkler = ColorScheme(
    brightness: Brightness.light,
    primary: Renk.ana,
    onPrimary: Renk.yuzey,
    secondary: Renk.ana,
    onSecondary: Renk.yuzey,
    error: Renk.hata,
    onError: Renk.yuzey,
    surface: Renk.yuzey,
    onSurface: Renk.murekkep,
    onSurfaceVariant: Renk.ikincil,
    outline: Renk.cizgiGuclu,
    outlineVariant: Renk.cizgi,
    surfaceTint: Colors.transparent,
  );
  final dugme = RoundedRectangleBorder(borderRadius: BorderRadius.circular(10));
  OutlineInputBorder kenar(Color c, [double w = 1]) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(10),
    borderSide: BorderSide(color: c, width: w),
  );
  return ThemeData(
    colorScheme: renkler,
    fontFamily: 'IBMPlexSans',
    scaffoldBackgroundColor: Renk.zemin,
    splashFactory: InkRipple.splashFactory,
    textTheme: TextTheme(
      bodyLarge: Yazi.govde,
      bodyMedium: Yazi.govde,
      bodySmall: Yazi.kucuk,
      titleLarge: Yazi.baslik,
      titleMedium: Yazi.guclu,
      labelLarge: Yazi.guclu,
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: Renk.zemin,
      foregroundColor: Renk.murekkep,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: Yazi.guclu,
      systemOverlayStyle: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: Colors.transparent,
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(48, 52),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        shape: dugme,
        textStyle: Yazi.guclu,
        disabledBackgroundColor: Renk.cizgi,
        disabledForegroundColor: Renk.ikincil,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(48, 48),
        foregroundColor: Renk.murekkep,
        side: const BorderSide(color: Renk.cizgiGuclu),
        shape: dugme,
        textStyle: Yazi.govde.copyWith(fontWeight: FontWeight.w600),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        minimumSize: const Size(48, 48),
        foregroundColor: Renk.ana,
        shape: dugme,
        textStyle: Yazi.govde.copyWith(fontWeight: FontWeight.w600),
      ),
    ),
    inputDecorationTheme: InputDecorationThemeData(
      filled: true,
      fillColor: Renk.yuzey,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 15),
      enabledBorder: kenar(Renk.cizgiGuclu),
      focusedBorder: kenar(Renk.ana, 2),
      errorBorder: kenar(Renk.hata),
      focusedErrorBorder: kenar(Renk.hata, 2),
      errorMaxLines: 3,
      helperMaxLines: 3,
      labelStyle: Yazi.ikincil,
      helperStyle: Yazi.kucuk,
      hintStyle: Yazi.ikincil,
      errorStyle: Yazi.kucuk.copyWith(color: Renk.hata),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: Renk.yuzey,
      selectedColor: Renk.murekkep,
      side: const BorderSide(color: Renk.cizgiGuclu),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      showCheckmark: false,
      labelStyle: Yazi.govde,
      secondaryLabelStyle: Yazi.govde.copyWith(color: Renk.yuzey),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
    ),
    dividerTheme: const DividerThemeData(color: Renk.cizgi, space: 1, thickness: 1),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: Renk.murekkep,
      contentTextStyle: Yazi.govde.copyWith(color: Renk.yuzey),
      actionTextColor: Renk.etiket,
      behavior: SnackBarBehavior.floating,
      shape: dugme,
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: Renk.zemin,
      showDragHandle: true,
      dragHandleColor: Renk.cizgiGuclu,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
      ),
    ),
    switchTheme: SwitchThemeData(
      trackOutlineColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? Renk.ana : Renk.cizgiGuclu,
      ),
    ),
  );
}
