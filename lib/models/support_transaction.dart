class SupportLine {
  final String productId;
  final String productName;
  final String shelterId;
  final String categoryId;
  final int quantity;
  final double unitAmount;
  final String unit;
  final int priceMinor;
  const SupportLine({
    required this.productId,
    required this.productName,
    required this.shelterId,
    required this.categoryId,
    required this.quantity,
    required this.unitAmount,
    required this.unit,
    required this.priceMinor,
  });
  factory SupportLine.fromJson(Map<String, dynamic> json) => SupportLine(
    productId: json['productId'] as String,
    productName: json['productName'] as String,
    shelterId: json['shelterId'] as String,
    categoryId: json['categoryId'] as String,
    quantity: (json['quantity'] as num).toInt(),
    unitAmount: (json['unitAmount'] as num).toDouble(),
    unit: json['unit'] as String,
    priceMinor: (json['priceMinor'] as num).toInt(),
  );
  Map<String, dynamic> toJson() => {
    'productId': productId,
    'productName': productName,
    'shelterId': shelterId,
    'categoryId': categoryId,
    'quantity': quantity,
    'unitAmount': unitAmount,
    'unit': unit,
    'priceMinor': priceMinor,
  };
  int get totalMinor => priceMinor * quantity;
  double get totalAmount => unitAmount * quantity;
}

class SupportTransaction {
  final String id;
  final DateTime createdAt;
  final List<SupportLine> lines;
  SupportTransaction({
    required this.id,
    required this.createdAt,
    required List<SupportLine> lines,
  }) : lines = List.unmodifiable(lines);
  int get totalMinor => lines.fold(0, (sum, line) => sum + line.totalMinor);
  int get totalItems => lines.fold(0, (sum, line) => sum + line.quantity);
  double get foodKg => lines
      .where((line) => line.categoryId == 'food' && line.unit == 'kg')
      .fold(0.0, (sum, line) => sum + line.totalAmount);
  Set<String> get shelterIds =>
      Set.unmodifiable(lines.map((line) => line.shelterId));
  factory SupportTransaction.fromJson(Map<String, dynamic> json) =>
      SupportTransaction(
        id: json['id'] as String,
        createdAt: DateTime.parse(json['createdAt'] as String),
        lines: (json['lines'] as List)
            .map(
              (line) =>
                  SupportLine.fromJson(Map<String, dynamic>.from(line as Map)),
            )
            .toList(),
      );
  Map<String, dynamic> toJson() => {
    'id': id,
    'createdAt': createdAt.toIso8601String(),
    'lines': lines.map((line) => line.toJson()).toList(),
  };
}
