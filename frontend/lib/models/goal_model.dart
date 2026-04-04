/// Visual template for goal list cards (seed goals keep rich layouts; user-created use [standard]).
enum GoalCardLayout {
  newWatch,
  emergencyFund,
  standard,
}

class GoalModel {
  const GoalModel({
    required this.id,
    required this.name,
    required this.itemDescription,
    required this.targetAmount,
    this.savedAmount = 0,
    required this.targetDate,
    this.layout = GoalCardLayout.standard,
  });

  final String id;
  final String name;
  final String itemDescription;
  final double targetAmount;
  final double savedAmount;
  final DateTime targetDate;
  final GoalCardLayout layout;

  double get progressFraction =>
      targetAmount <= 0 ? 0 : (savedAmount / targetAmount).clamp(0.0, 1.0);

  int get progressPercent => (progressFraction * 100).round();
}
