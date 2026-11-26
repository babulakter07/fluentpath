/// App appearance. Kept independent of Flutter so the domain layer stays pure.
enum AppThemePreference { system, light, dark }

/// Language used to explain English to the learner.
enum ExplanationLanguage {
  bangla('bn', 'বাংলা'),
  english('en', 'English');

  const ExplanationLanguage(this.languageCode, this.nativeName);

  final String languageCode;

  /// Always shown in its own script so a learner can find their language even
  /// when the app is currently displayed in another one.
  final String nativeName;
}

class AppSettings {
  const AppSettings({
    this.theme = AppThemePreference.system,
    this.explanationLanguage = ExplanationLanguage.bangla,
  });

  final AppThemePreference theme;
  final ExplanationLanguage explanationLanguage;

  AppSettings copyWith({
    AppThemePreference? theme,
    ExplanationLanguage? explanationLanguage,
  }) {
    return AppSettings(
      theme: theme ?? this.theme,
      explanationLanguage: explanationLanguage ?? this.explanationLanguage,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is AppSettings &&
      other.theme == theme &&
      other.explanationLanguage == explanationLanguage;

  @override
  int get hashCode => Object.hash(theme, explanationLanguage);
}
