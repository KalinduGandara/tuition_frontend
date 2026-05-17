/// A physical tuition center (campus).
class TuitionCenter {
  const TuitionCenter({
    required this.id,
    required this.name,
    required this.address,
    this.phone,
  });

  final String id;
  final String name;
  final String address;
  final String? phone;

  factory TuitionCenter.fromJson(Map<String, dynamic> json) => TuitionCenter(
        id: json['id'] as String,
        name: (json['name'] ?? '') as String,
        address: (json['address'] ?? '') as String,
        phone: json['phone'] as String?,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'address': address,
        'phone': phone,
      };
}
