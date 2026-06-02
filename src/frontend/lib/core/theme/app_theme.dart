import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

// ── Brand palette (raw tokens — do not read these directly in screens) ──────
class AppColors {
  AppColors._();

  static const Color saffron = Color(0xFFE8821E); // Primary – saffron CTA
  static const Color gold    = Color(0xFFD4AF37); // Gold accent
  static const Color navy    = Color(0xFF1C2541); // Brand navy (text on light)
  static const Color success = Color(0xFF2E9E6B); // Emerald green
  static const Color warning = Color(0xFFF2A100); // Amber warning
  static const Color danger  = Color(0xFFD7263D); // Red danger

  // Light surfaces
  static const Color lightBg      = Color(0xFFF6F7FB);
  static const Color lightCard    = Color(0xFFFFFFFF);
  static const Color lightMuted   = Color(0xFF6B7280);
  static const Color lightBorder  = Color(0xFFE7E9F0);

  // Dark surfaces
  static const Color darkBg     = Color(0xFF0F1424);
  static const Color darkCard   = Color(0xFF1B2236);
  static const Color darkMuted  = Color(0xFF9AA3B8);
  static const Color darkBorder = Color(0x1FFFFFFF);

  // Hero/brand gradient (used for headers, logos, CTAs) — works on both modes
  static const LinearGradient brandGradient = LinearGradient(
    colors: [saffron, gold],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}

// ── Theme extension: semantic tokens that adapt to brightness ───────────────
@immutable
class AppTokens extends ThemeExtension<AppTokens> {
  const AppTokens({
    required this.heroGradient,
    required this.card,
    required this.cardBorder,
    required this.muted,
    required this.chipBg,
    required this.positive,
    required this.warning,
    required this.danger,
    required this.onHero,
  });

  final LinearGradient heroGradient;
  final Color card;
  final Color cardBorder;
  final Color muted;
  final Color chipBg;
  final Color positive;
  final Color warning;
  final Color danger;
  final Color onHero;

  static const _hero = LinearGradient(
    colors: [Color(0xFFF2962F), Color(0xFFE8821E), Color(0xFFCf6f12)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const light = AppTokens(
    heroGradient: _hero,
    card: AppColors.lightCard,
    cardBorder: AppColors.lightBorder,
    muted: AppColors.lightMuted,
    chipBg: Color(0xFFF1ECFF),
    positive: AppColors.success,
    warning: AppColors.warning,
    danger: AppColors.danger,
    onHero: Colors.white,
  );

  static const dark = AppTokens(
    heroGradient: _hero,
    card: AppColors.darkCard,
    cardBorder: AppColors.darkBorder,
    muted: AppColors.darkMuted,
    chipBg: Color(0x22E8821E),
    positive: AppColors.success,
    warning: AppColors.warning,
    danger: AppColors.danger,
    onHero: Colors.white,
  );

  @override
  AppTokens copyWith({
    LinearGradient? heroGradient,
    Color? card,
    Color? cardBorder,
    Color? muted,
    Color? chipBg,
    Color? positive,
    Color? warning,
    Color? danger,
    Color? onHero,
  }) {
    return AppTokens(
      heroGradient: heroGradient ?? this.heroGradient,
      card: card ?? this.card,
      cardBorder: cardBorder ?? this.cardBorder,
      muted: muted ?? this.muted,
      chipBg: chipBg ?? this.chipBg,
      positive: positive ?? this.positive,
      warning: warning ?? this.warning,
      danger: danger ?? this.danger,
      onHero: onHero ?? this.onHero,
    );
  }

  @override
  AppTokens lerp(ThemeExtension<AppTokens>? other, double t) {
    if (other is! AppTokens) return this;
    return AppTokens(
      heroGradient: LinearGradient.lerp(heroGradient, other.heroGradient, t)!,
      card: Color.lerp(card, other.card, t)!,
      cardBorder: Color.lerp(cardBorder, other.cardBorder, t)!,
      muted: Color.lerp(muted, other.muted, t)!,
      chipBg: Color.lerp(chipBg, other.chipBg, t)!,
      positive: Color.lerp(positive, other.positive, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      onHero: Color.lerp(onHero, other.onHero, t)!,
    );
  }
}

/// Convenience accessor: `context.tokens.card`, `context.tokens.muted`, …
extension AppTokensX on BuildContext {
  AppTokens get tokens => Theme.of(this).extension<AppTokens>()!;
  ColorScheme get scheme => Theme.of(this).colorScheme;
}

// ── Theme builder ───────────────────────────────────────────────────────────
class AppTheme {
  AppTheme._();

  static ThemeData get dark  => _buildTheme(Brightness.dark);
  static ThemeData get light => _buildTheme(Brightness.light);

  static ThemeData _buildTheme(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final tokens = isDark ? AppTokens.dark : AppTokens.light;

    final bg      = isDark ? AppColors.darkBg : AppColors.lightBg;
    final onBg    = isDark ? Colors.white     : AppColors.navy;

    final colorScheme = ColorScheme.fromSeed(
      seedColor: AppColors.saffron,
      brightness: brightness,
      primary:       AppColors.saffron,
      onPrimary:     Colors.white,
      secondary:     AppColors.gold,
      onSecondary:   AppColors.navy,
      surface:       tokens.card,
      onSurface:     onBg,
      surfaceContainerHighest: isDark ? AppColors.darkCard : AppColors.lightCard,
      error:         AppColors.danger,
    );

    final base = GoogleFonts.notoSansTextTheme(
      ThemeData(brightness: brightness).textTheme,
    ).apply(bodyColor: onBg, displayColor: onBg);

    final serif = GoogleFonts.notoSerif().fontFamily;

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: bg,
      extensions: [tokens],
      textTheme: base.copyWith(
        displayLarge:   base.displayLarge?.copyWith(fontFamily: serif, fontWeight: FontWeight.bold),
        displayMedium:  base.displayMedium?.copyWith(fontFamily: serif, fontWeight: FontWeight.bold),
        headlineLarge:  base.headlineLarge?.copyWith(fontFamily: serif, fontWeight: FontWeight.bold),
        headlineMedium: base.headlineMedium?.copyWith(fontFamily: serif, fontWeight: FontWeight.w600),
        titleLarge:     base.titleLarge?.copyWith(fontWeight: FontWeight.w700),
        titleMedium:    base.titleMedium?.copyWith(fontWeight: FontWeight.w600),
        bodyMedium:     base.bodyMedium?.copyWith(color: tokens.muted),
        labelLarge:     base.labelLarge?.copyWith(fontWeight: FontWeight.w600),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: bg,
        foregroundColor: onBg,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: GoogleFonts.notoSerif(
          fontSize: 20, fontWeight: FontWeight.bold, color: onBg,
        ),
      ),
      cardTheme: CardThemeData(
        color: tokens.card,
        elevation: 0,
        shadowColor: Colors.black.withValues(alpha: 0.06),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: tokens.cardBorder),
        ),
        margin: EdgeInsets.zero,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.saffron,
          foregroundColor: Colors.white,
          minimumSize: const Size(double.infinity, 52),
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.saffron,
          side: const BorderSide(color: AppColors.saffron, width: 1.5),
          minimumSize: const Size(double.infinity, 52),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: AppColors.saffron),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isDark ? Colors.white.withValues(alpha: 0.04) : const Color(0xFFF2F3F8),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: tokens.cardBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: tokens.cardBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.saffron, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.danger),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        labelStyle: TextStyle(color: tokens.muted),
        hintStyle: TextStyle(color: tokens.muted.withValues(alpha: 0.7)),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: AppColors.saffron,
        foregroundColor: Colors.white,
        elevation: 3,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: tokens.chipBg,
        selectedColor: AppColors.saffron.withValues(alpha: 0.18),
        labelStyle: TextStyle(color: onBg, fontWeight: FontWeight.w500),
        side: BorderSide(color: tokens.cardBorder),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      ),
      dividerTheme: DividerThemeData(color: tokens.cardBorder, thickness: 1),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: bg,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: tokens.card,
        indicatorColor: AppColors.saffron.withValues(alpha: 0.16),
        elevation: 0,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return GoogleFonts.notoSans(
            fontSize: 11,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? AppColors.saffron : tokens.muted,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(color: selected ? AppColors.saffron : tokens.muted);
        }),
      ),
    );
  }
}
