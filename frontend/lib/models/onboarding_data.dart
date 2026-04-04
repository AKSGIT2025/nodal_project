/// Payload collected during sign-up onboarding; passed to [MainShell] / Home / Profile.
class OnboardingData {
  const OnboardingData({
    required this.lifeStage,
    required this.incomeStyle,
    required this.monthlyIncome,
    required this.monthlySavingsGoal,
    required this.topCategories,
    required this.mainGoal,
    required this.aiSettings,
  });

  final String lifeStage;
  final String incomeStyle;

  /// Gross monthly inflow (setup).
  final double monthlyIncome;

  /// Portion allocated to savings before spend budget (setup).
  final double monthlySavingsGoal;

  final List<String> topCategories;
  final String mainGoal;

  /// Keys e.g. `smartSuggestions`, `autoSavingsTracking`.
  final Map<String, bool> aiSettings;

  static OnboardingData initialDraft() {
    return OnboardingData(
      lifeStage: '',
      incomeStyle: '',
      monthlyIncome: 60000,
      monthlySavingsGoal: 8000,
      topCategories: [],
      mainGoal: '',
      aiSettings: {
        'smartSuggestions': true,
        'autoSavingsTracking': true,
      },
    );
  }
}
