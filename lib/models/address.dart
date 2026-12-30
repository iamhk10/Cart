class Address {
  const Address({
    required this.id,
    required this.name,
    required this.phone,
    required this.street,
    required this.city,
    required this.state,
    required this.pincode,
    required this.tag,
  });

  static const List<String> tags = <String>['Home', 'Hostel', 'Work'];

  final String id;
  final String name;
  final String phone;
  final String street;
  final String city;
  final String state;
  final String pincode;
  final String tag;

  String get singleLine => '$street, $city, $state - $pincode';

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'name': name,
        'phone': phone,
        'street': street,
        'city': city,
        'state': state,
        'pincode': pincode,
        'tag': tag,
      };

  factory Address.fromJson(Map<String, dynamic> json) => Address(
        id: json['id'] as String,
        name: json['name'] as String,
        phone: json['phone'] as String,
        street: json['street'] as String,
        city: json['city'] as String,
        state: json['state'] as String,
        pincode: json['pincode'] as String,
        tag: json['tag'] as String,
      );
}
