class Product {
  final String id;
  final String name;
  final String categoryId;
  final String shelterId;
  final String description;
  final String imagePath;
  final int priceMinor;
  final double unitAmount;
  final String unit;
  final String unitLabel;
  final double goalAmount;
  final double initialFulfilledAmount;
  final bool isUrgent;
  final List<String> animalTypes;
  Product({
    required this.id,
    required this.name,
    required this.categoryId,
    required this.shelterId,
    this.description = '',
    required this.imagePath,
    required this.priceMinor,
    required this.unitAmount,
    required this.unit,
    required this.unitLabel,
    required this.goalAmount,
    required this.initialFulfilledAmount,
    this.isUrgent = false,
    List<String> animalTypes = const [],
  }) : animalTypes = List.unmodifiable(animalTypes);

  /// Returns a new immutable need with the supplied changes.
  Product copyWith({
    String? id,
    String? name,
    String? categoryId,
    String? shelterId,
    String? description,
    String? imagePath,
    int? priceMinor,
    double? unitAmount,
    String? unit,
    String? unitLabel,
    double? goalAmount,
    double? initialFulfilledAmount,
    bool? isUrgent,
    List<String>? animalTypes,
  }) => Product(
    id: id ?? this.id,
    name: name ?? this.name,
    categoryId: categoryId ?? this.categoryId,
    shelterId: shelterId ?? this.shelterId,
    description: description ?? this.description,
    imagePath: imagePath ?? this.imagePath,
    priceMinor: priceMinor ?? this.priceMinor,
    unitAmount: unitAmount ?? this.unitAmount,
    unit: unit ?? this.unit,
    unitLabel: unitLabel ?? this.unitLabel,
    goalAmount: goalAmount ?? this.goalAmount,
    initialFulfilledAmount:
        initialFulfilledAmount ?? this.initialFulfilledAmount,
    isUrgent: isUrgent ?? this.isUrgent,
    animalTypes: animalTypes ?? this.animalTypes,
  );

  factory Product.fromJson(Map<String, dynamic> json) => Product(
    id: json['id'] as String,
    name: json['name'] as String,
    categoryId: json['categoryId'] as String,
    shelterId: json['shelterId'] as String,
    description: json['description'] as String? ?? '',
    imagePath: json['imagePath'] as String,
    priceMinor: (json['priceMinor'] as num).toInt(),
    unitAmount: (json['unitAmount'] as num).toDouble(),
    unit: json['unit'] as String,
    unitLabel: json['unitLabel'] as String,
    goalAmount: (json['goalAmount'] as num).toDouble(),
    initialFulfilledAmount: (json['initialFulfilledAmount'] as num).toDouble(),
    isUrgent: json['isUrgent'] as bool? ?? false,
    animalTypes: List<String>.from(json['animalTypes'] as List? ?? const []),
  );
  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'categoryId': categoryId,
    'shelterId': shelterId,
    'description': description,
    'imagePath': imagePath,
    'priceMinor': priceMinor,
    'unitAmount': unitAmount,
    'unit': unit,
    'unitLabel': unitLabel,
    'goalAmount': goalAmount,
    'initialFulfilledAmount': initialFulfilledAmount,
    'isUrgent': isUrgent,
    'animalTypes': animalTypes,
  };
}
