// lib/models/history_item.dart

enum HistoryType { reservation, service, activity, complaint }

class HistoryItem {
  final String id;
  final HistoryType type;
  final String title;
  final String subtitle;
  final DateTime date;
  final double? amount;
  final String? status;

  HistoryItem({
    required this.id,
    required this.type,
    required this.title,
    required this.subtitle,
    required this.date,
    this.amount,
    this.status,
  });

  // Icône selon le type
  String get iconName {
    switch (type) {
      case HistoryType.reservation:
        return 'bed';
      case HistoryType.service:
        return 'room_service';
      case HistoryType.activity:
        return 'event';
      case HistoryType.complaint:
        return 'report_problem';
    }
  }
}