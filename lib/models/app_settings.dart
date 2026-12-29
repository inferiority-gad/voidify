enum BackdropPreset {
  amoledVoid('AMOLED Чёрный', 'Чистый чёрный #000000'),
  starlightGrain('Звёздная пыль', 'Тёмная ночь с микрозерном'),
  violetNebula('Туманность', 'Глубокое фиалковое свечение'),
  crimsonDusk('Ночной закат', 'Тёплый бордово-чёрный градиент'),
  slateHorizon('Северный горизонт', 'Холодный графитовый отблеск');

  const BackdropPreset(this.title, this.subtitle);
  final String title;
  final String subtitle;
}

enum AccentPreset {
  lunarViolet('Лунный фиалковый', 0xFFA78BFA, 0xFF6D28D9),
  pureSilver('Серебряный иней', 0xFFE4E4E7, 0xFF71717A),
  cyanMist('Неоновый лёд', 0xFF67E8F9, 0xFF0E7490),
  amberNight('Тёплый янтарь', 0xFFFCD34D, 0xFFB45309),
  roseEclipse('Затменный алый', 0xFFFB7185, 0xFFBE123C);

  const AccentPreset(this.title, this.primaryHex, this.secondaryHex);
  final String title;
  final int primaryHex;
  final int secondaryHex;
}

class AppSettings {
  const AppSettings({
    this.backdropPreset = BackdropPreset.amoledVoid,
    this.customBackgroundPath,
    this.backgroundDim = 0.62,
    this.backgroundBlur = 8.0,
    this.accentPreset = AccentPreset.lunarViolet,
    this.usePacificoHeadings = true,
    this.displayName = 'Ночной слушатель',
  });

  final BackdropPreset backdropPreset;
  final String? customBackgroundPath;
  final double backgroundDim;
  final double backgroundBlur;
  final AccentPreset accentPreset;
  final bool usePacificoHeadings;
  final String displayName;

  AppSettings copyWith({
    BackdropPreset? backdropPreset,
    String? customBackgroundPath,
    bool clearCustomBackground = false,
    double? backgroundDim,
    double? backgroundBlur,
    AccentPreset? accentPreset,
    bool? usePacificoHeadings,
    String? displayName,
  }) {
    return AppSettings(
      backdropPreset: backdropPreset ?? this.backdropPreset,
      customBackgroundPath: clearCustomBackground
          ? null
          : (customBackgroundPath ?? this.customBackgroundPath),
      backgroundDim: backgroundDim ?? this.backgroundDim,
      backgroundBlur: backgroundBlur ?? this.backgroundBlur,
      accentPreset: accentPreset ?? this.accentPreset,
      usePacificoHeadings: usePacificoHeadings ?? this.usePacificoHeadings,
      displayName: displayName ?? this.displayName,
    );
  }
}
