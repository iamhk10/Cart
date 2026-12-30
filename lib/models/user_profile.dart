class UserProfile {
  const UserProfile({
    this.name = 'Guest Shopper',
    this.phone = '',
    this.email = '',
  });

  final String name;
  final String phone;
  final String email;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'name': name,
        'phone': phone,
        'email': email,
      };

  factory UserProfile.fromJson(Map<String, dynamic> json) => UserProfile(
        name: json['name'] as String? ?? 'Guest Shopper',
        phone: json['phone'] as String? ?? '',
        email: json['email'] as String? ?? '',
      );
}

class CoinTransaction {
  const CoinTransaction({
    required this.date,
    required this.amount,
    required this.note,
  });

  final DateTime date;

  /// Positive when earned or refunded, negative when redeemed.
  final int amount;
  final String note;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'date': date.toIso8601String(),
        'amount': amount,
        'note': note,
      };

  factory CoinTransaction.fromJson(Map<String, dynamic> json) => CoinTransaction(
        date: DateTime.parse(json['date'] as String),
        amount: json['amount'] as int,
        note: json['note'] as String,
      );
}
