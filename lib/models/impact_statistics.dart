import 'support_transaction.dart';

class Achievement {
  final String id;
  final String title;
  final String description;
  final bool isUnlocked;
  const Achievement({
    required this.id,
    required this.title,
    required this.description,
    required this.isUnlocked,
  });
  factory Achievement.fromJson(Map<String, dynamic> json) => Achievement(
    id: json['id'] as String,
    title: json['title'] as String,
    description: json['description'] as String,
    isUnlocked: json['isUnlocked'] as bool? ?? false,
  );
  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'description': description,
    'isUnlocked': isUnlocked,
  };
}

class ImpactStatistics {
  final int totalAmountMinor;
  final double foodProvidedKg;
  final int sheltersSupported;
  final int totalItems;
  final int completedTransactions;
  final Map<DateTime, int> monthlyTotalsMinor;
  final List<Achievement> achievements;
  bool get hasSupport => completedTransactions > 0;
  ImpactStatistics._({
    required this.totalAmountMinor,
    required this.foodProvidedKg,
    required this.sheltersSupported,
    required this.totalItems,
    required this.completedTransactions,
    required Map<DateTime, int> monthlyTotalsMinor,
    required List<Achievement> achievements,
  }) : monthlyTotalsMinor = Map.unmodifiable(monthlyTotalsMinor),
       achievements = List.unmodifiable(achievements);

  factory ImpactStatistics.fromTransactions(
    List<SupportTransaction> transactions,
    DateTime now,
  ) {
    final months = <DateTime, int>{};
    // DateTime normalizes month numbers across year boundaries.
    for (var offset = 5; offset >= 0; offset--) {
      months[DateTime(now.year, now.month - offset)] = 0;
    }
    var amount = 0;
    var food = 0.0;
    var items = 0;
    final shelters = <String>{};
    for (final transaction in transactions) {
      amount += transaction.totalMinor;
      food += transaction.foodKg;
      items += transaction.totalItems;
      shelters.addAll(transaction.shelterIds);
      final date = transaction.createdAt;
      final month = DateTime(date.year, date.month);
      if (months.containsKey(month)) {
        months[month] = months[month]! + transaction.totalMinor;
      }
    }
    return ImpactStatistics._(
      totalAmountMinor: amount,
      foodProvidedKg: food,
      sheltersSupported: shelters.length,
      totalItems: items,
      completedTransactions: transactions.length,
      monthlyTotalsMinor: months,
      achievements: [
        Achievement(
          id: 'first_paw',
          title: 'First Paw',
          description: 'Complete your first support.',
          isUnlocked: transactions.isNotEmpty,
        ),
        Achievement(
          id: 'food_hero',
          title: 'Food Hero',
          description: 'Provide at least 25 kg of food.',
          isUnlocked: food >= 25,
        ),
        Achievement(
          id: 'shelter_friend',
          title: 'Shelter Friend',
          description: 'Support at least two shelters.',
          isUnlocked: shelters.length >= 2,
        ),
        Achievement(
          id: 'island_guardian',
          title: 'Island Guardian',
          description: 'Support all four shelters.',
          isUnlocked: shelters.length >= 4,
        ),
        Achievement(
          id: 'generous_heart',
          title: 'Generous Heart',
          description: 'Support at least ten items.',
          isUnlocked: items >= 10,
        ),
      ],
    );
  }
}
