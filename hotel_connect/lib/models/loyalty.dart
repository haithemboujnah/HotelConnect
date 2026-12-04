// lib/models/loyalty.dart

class LoyaltyAccount {
  final String userEmail;
  int points;

  LoyaltyAccount({
    required this.userEmail,
    this.points = 0,
  });

  Map<String, dynamic> toJson() => {
    'userEmail': userEmail,
    'points': points,
  };

  factory LoyaltyAccount.fromJson(Map<String, dynamic> json) => LoyaltyAccount(
    userEmail: json['userEmail'],
    points: json['points'],
  );
}