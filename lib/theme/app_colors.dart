import 'package:flutter/material.dart';

@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  final Brightness brightness;
  final Color scaffoldBg;
  final Color cardBg;
  final Color subtleBg;
  final Color borderSubtle;
  final Color divider;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;

  final Color primary;
  final Color primaryDark;
  final Color primarySoftBg;
  final Color primarySoftBorder;

  final Color sosRed;
  final Color sosRedHalo;
  final Color sosBannerBg;
  final Color sosBannerBorder;
  final Color sosBannerText;

  final Color amberBg;
  final Color amberBorder;
  final Color amberText;
  final Color amberAction;

  final Color offlineBg;
  final Color offlineBorder;
  final Color offlineText;

  final Color trustedAccent;
  final Color messengerAccent;
  final Color cancelBg;
  final Color cancelText;

  const AppPalette({
    required this.brightness,
    required this.scaffoldBg,
    required this.cardBg,
    required this.subtleBg,
    required this.borderSubtle,
    required this.divider,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.primary,
    required this.primaryDark,
    required this.primarySoftBg,
    required this.primarySoftBorder,
    required this.sosRed,
    required this.sosRedHalo,
    required this.sosBannerBg,
    required this.sosBannerBorder,
    required this.sosBannerText,
    required this.amberBg,
    required this.amberBorder,
    required this.amberText,
    required this.amberAction,
    required this.offlineBg,
    required this.offlineBorder,
    required this.offlineText,
    required this.trustedAccent,
    required this.messengerAccent,
    required this.cancelBg,
    required this.cancelText,
  });

  static const AppPalette light = AppPalette(
    brightness: Brightness.light,
    scaffoldBg: Color(0xFFF1F5F9),
    cardBg: Color(0xFFFFFFFF),
    subtleBg: Color(0xFFF8FAFC),
    borderSubtle: Color(0xFFCBD5E1),
    divider: Color(0xFFE2E8F0),
    textPrimary: Color(0xFF0F172A),
    textSecondary: Color(0xFF334155),
    textMuted: Color(0xFF475569),
    primary: Color(0xFF1D4ED8),
    primaryDark: Color(0xFF1E3A8A),
    primarySoftBg: Color(0xFFDBEAFE),
    primarySoftBorder: Color(0xFF60A5FA),
    sosRed: Color(0xFFB91C1C),
    sosRedHalo: Color(0xFFFEE2E2),
    sosBannerBg: Color(0xFFFEF2F2),
    sosBannerBorder: Color(0xFFB91C1C),
    sosBannerText: Color(0xFF991B1B),
    amberBg: Color(0xFFFFFBEB),
    amberBorder: Color(0xFFD97706),
    amberText: Color(0xFF78350F),
    amberAction: Color(0xFFB45309),
    offlineBg: Color(0xFFDCFCE7),
    offlineBorder: Color(0xFF16A34A),
    offlineText: Color(0xFF14532D),
    trustedAccent: Color(0xFF15803D),
    messengerAccent: Color(0xFF0369A1),
    cancelBg: Color(0xFF1E293B),
    cancelText: Color(0xFFFFFFFF),
  );

  static const AppPalette dark = AppPalette(
    brightness: Brightness.dark,
    scaffoldBg: Color(0xFF0B1120),
    cardBg: Color(0xFF151F32),
    subtleBg: Color(0xFF0F172A),
    borderSubtle: Color(0xFF334155),
    divider: Color(0xFF1E293B),
    textPrimary: Color(0xFFF8FAFC),
    textSecondary: Color(0xFFCBD5E1),
    textMuted: Color(0xFF94A3B8),
    primary: Color(0xFF3B82F6),
    primaryDark: Color(0xFFDBEAFE),
    primarySoftBg: Color(0xFF172554),
    primarySoftBorder: Color(0xFF60A5FA),
    sosRed: Color(0xFFDC2626),
    sosRedHalo: Color(0xFF450A0A),
    sosBannerBg: Color(0xFF3B0D11),
    sosBannerBorder: Color(0xFFF87171),
    sosBannerText: Color(0xFFFECACA),
    amberBg: Color(0xFF332206),
    amberBorder: Color(0xFFFBBF24),
    amberText: Color(0xFFFDE68A),
    amberAction: Color(0xFFD97706),
    offlineBg: Color(0xFF064E3B),
    offlineBorder: Color(0xFF34D399),
    offlineText: Color(0xFFA7F3D0),
    trustedAccent: Color(0xFF4ADE80),
    messengerAccent: Color(0xFF38BDF8),
    cancelBg: Color(0xFF334155),
    cancelText: Color(0xFFF8FAFC),
  );

  static AppPalette of(BuildContext context) {
    final ext = Theme.of(context).extension<AppPalette>();
    if (ext != null) return ext;
    return Theme.of(context).brightness == Brightness.dark ? dark : light;
  }

  @override
  AppPalette copyWith({Brightness? brightness}) => this;

  @override
  AppPalette lerp(ThemeExtension<AppPalette>? other, double t) {
    if (other is! AppPalette) return this;
    return t < 0.5 ? this : other;
  }
}

/// Backward-compatible color constants for any screen not using AppPalette.of(context)
class AppColors {
  static const Color primaryBlue = Color(0xFF1D4ED8);
  static const Color primaryBlueDark = Color(0xFF1E3A8A);
  static const Color primaryBlueLight = Color(0xFFDBEAFE);

  static const Color sosRedDark = Color(0xFFB91C1C);
  static const Color sosRedHalo = Color(0xFFFEE2E2);
  static const Color sosBannerBg = Color(0xFFFEF2F2);
  static const Color sosBannerBorder = Color(0xFFB91C1C);

  static const Color amberBg = Color(0xFFFFFBEB);
  static const Color amberBorder = Color(0xFFD97706);
  static const Color amberText = Color(0xFF78350F);
  static const Color amberDark = Color(0xFFB45309);

  static const Color surfaceWhite = Color(0xFFFFFFFF);
  static const Color bgLight = Color(0xFFF1F5F9);
  static const Color borderSubtle = Color(0xFFCBD5E1);
  static const Color dividerLight = Color(0xFFE2E8F0);

  static const Color textPrimary = Color(0xFF0F172A);
  static const Color textSecondary = Color(0xFF334155);
  static const Color textMuted = Color(0xFF475569);
  static const Color cancelDark = Color(0xFF1E293B);
}