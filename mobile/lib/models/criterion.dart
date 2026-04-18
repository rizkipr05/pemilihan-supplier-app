class Criterion {
  final int id;
  final String name;
  final String code;
  final String description;
  double weight;

  Criterion({
    required this.id,
    required this.name,
    required this.code,
    required this.description,
    this.weight = 0.0,
  });

  factory Criterion.fromJson(Map<String, dynamic> json) {
    return Criterion(
      id: json['id'] is int ? json['id'] : int.parse(json['id'].toString()),
      name: json['name'] ?? '',
      code: json['code'] ?? '',
      description: json['description'] ?? '',
      weight: double.parse((json['weight'] ?? '0.0').toString()),
    );
  }
}
