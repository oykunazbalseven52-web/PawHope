class Category {
  final String id;
  final String name;
  final String iconName;
  final String colorHex;
  const Category({
    required this.id,
    required this.name,
    required this.iconName,
    required this.colorHex,
  });
  factory Category.fromJson(Map<String, dynamic> json) => Category(
    id: json['id'] as String,
    name: json['name'] as String,
    iconName: json['iconName'] as String,
    colorHex: json['colorHex'] as String,
  );
  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'iconName': iconName,
    'colorHex': colorHex,
  };
}
