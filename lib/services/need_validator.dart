/// Shared validation for owner forms and state mutations.
class NeedValidator {
  NeedValidator._();

  static String? validate({
    required String name,
    required double unitAmount,
    required int priceMinor,
    required double goalAmount,
    double alreadyFulfilled = 0,
  }) {
    if (name.trim().isEmpty) return 'Enter a need name.';
    if (!unitAmount.isFinite || unitAmount <= 0) {
      return 'Unit amount must be greater than zero.';
    }
    if (priceMinor <= 0) return 'Price must be greater than zero.';
    if (!goalAmount.isFinite || goalAmount <= 0) {
      return 'Goal amount must be greater than zero.';
    }
    if (goalAmount < alreadyFulfilled) {
      return 'Goal cannot be less than the amount already fulfilled.';
    }
    final units = goalAmount / unitAmount;
    if (!units.isFinite || (units - units.roundToDouble()).abs() > 1e-9) {
      return 'Goal must be a multiple of the unit amount.';
    }
    return null;
  }

  /// Local product photography used for new needs and their previews.
  static String imageForCategory(String categoryId) {
    final file = switch (categoryId) {
      'food' => 'dog_food_adult',
      'shelter' => 'warm_blanket',
      'health' => 'first_aid_kit',
      'toys' => 'play_kit',
      'hygiene' => 'pet_shampoo',
      _ => 'dog_food_adult',
    };
    return 'assets/images/products/$file.jpg';
  }
}
