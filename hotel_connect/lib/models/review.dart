// lib/models/review.dart

class Review {
  final String id;
  final String roomId;
  final String userEmail;
  final String userName;
  final int rating; // 1 à 5
  final String comment;
  final DateTime date;

  Review({
    required this.id,
    required this.roomId,
    required this.userEmail,
    required this.userName,
    required this.rating,
    required this.comment,
    required this.date,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'roomId': roomId,
    'userEmail': userEmail,
    'userName': userName,
    'rating': rating,
    'comment': comment,
    'date': date.toIso8601String(),
  };

  factory Review.fromJson(Map<String, dynamic> json) => Review(
    id: json['id'],
    roomId: json['roomId'],
    userEmail: json['userEmail'],
    userName: json['userName'],
    rating: json['rating'],
    comment: json['comment'],
    date: DateTime.parse(json['date']),
  );
}