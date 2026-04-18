class Supplier {
  final int? id;
  final String name;
  final String code;
  final String address;
  final String phone;

  Supplier({
    this.id,
    required this.name,
    required this.code,
    required this.address,
    required this.phone,
  });

  factory Supplier.fromJson(Map<String, dynamic> json) {
    return Supplier(
      id: json['id'] is int ? json['id'] : int.parse(json['id'].toString()),
      name: json['name'] ?? '',
      code: json['code'] ?? '',
      address: json['address'] ?? '',
      phone: json['phone'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'name': name,
      'code': code,
      'address': address,
      'phone': phone,
    };
  }
}
