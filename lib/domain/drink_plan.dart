enum ReferenceGroup { female, male, other }

enum Routine { calm, busy, active, manual }

/// Ephemeral onboarding answers. Only the final goal and cadence are saved.
class DrinkPlan {
  int page = 0;
  String nickname = '', age = '', weight = '';
  ReferenceGroup? group;
  Routine? routine;
  int? interval, editedMl;

  // EFSA Journal 2010;8(3):1459. Adequate total water in moderate conditions,
  // including food. Assume ~20% from food for this editable beverage estimate.
  int? get estimate {
    final years = int.tryParse(age);
    if (years == null ||
        years < 18 ||
        years > 120 ||
        routine == Routine.manual) {
      return null;
    }
    final total = switch (group) {
      ReferenceGroup.female => 2000,
      ReferenceGroup.male => 2500,
      _ => null,
    };
    return total == null ? null : (total * .8).round();
  }
}
