class Shelter {
  final String id;
  final String name;
  final String city;
  final String region;
  final String description;
  final String imagePath;
  final String coverImagePath;
  final int dogCount;
  final int catCount;
  final int foundedYear;
  final bool isFictional;
  const Shelter({
    required this.id,
    required this.name,
    required this.city,
    required this.region,
    this.description = '',
    required this.imagePath,
    required this.coverImagePath,
    required this.dogCount,
    required this.catCount,
    required this.foundedYear,
    this.isFictional = true,
  });
  factory Shelter.fromJson(Map<String, dynamic> json) => Shelter(
    id: json['id'] as String,
    name: json['name'] as String,
    city: json['city'] as String,
    region: json['region'] as String,
    description: json['description'] as String? ?? '',
    imagePath: json['imagePath'] as String,
    coverImagePath: json['coverImagePath'] as String,
    dogCount: (json['dogCount'] as num).toInt(),
    catCount: (json['catCount'] as num).toInt(),
    foundedYear: (json['foundedYear'] as num).toInt(),
    isFictional: json['isFictional'] as bool? ?? true,
  );
  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'city': city,
    'region': region,
    'description': description,
    'imagePath': imagePath,
    'coverImagePath': coverImagePath,
    'dogCount': dogCount,
    'catCount': catCount,
    'foundedYear': foundedYear,
    'isFictional': isFictional,
  };
  int get animalCount => dogCount + catCount;
}
