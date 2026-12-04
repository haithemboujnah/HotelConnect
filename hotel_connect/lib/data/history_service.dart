// lib/data/history_service.dart
import '../models/history_item.dart';
import '../models/reservation.dart';
import '../models/service_booking.dart';
import '../models/complaint.dart';
import 'reservation_service.dart';
import 'service_booking_service.dart';
import 'complaint_service.dart';

class HistoryService {
  static List<HistoryItem> getUserHistory(String email) {
    final List<HistoryItem> items = [];

    // 1. Réservations
    final reservations = ReservationService.getUserReservations(email);
    for (var r in reservations) {
      items.add(HistoryItem(
        id: r.id,
        type: HistoryType.reservation,
        title: "Réservation chambre",
        subtitle: "${r.checkIn.day}/${r.checkIn.month} → ${r.checkOut.day}/${r.checkOut.month}",
        date: r.checkIn,
        amount: r.totalPrice,
        status: "Confirmée",
      ));
    }

    // 2. Services (room service + activités)
    final services = ServiceBookingService.getUserBookings(email);
    for (var s in services) {
      final isActivity = s.serviceId.startsWith('a');
      items.add(HistoryItem(
        id: s.id,
        type: isActivity ? HistoryType.activity : HistoryType.service,
        title: s.serviceName,
        subtitle: isActivity ? "Activité réservée" : "Room service",
        date: s.date,
        amount: s.price,
        status: "Payé",
      ));
    }

    // 3. Réclamations
    final complaints = ComplaintService.getUserComplaints(email);
    for (var c in complaints) {
      items.add(HistoryItem(
        id: c.id,
        type: HistoryType.complaint,
        title: c.subject,
        subtitle: c.message.length > 40
            ? "${c.message.substring(0, 40)}..."
            : c.message,
        date: c.date,
        status: c.status,
      ));
    }

    // 4. Trier par date décroissante (le plus récent en premier)
    items.sort((a, b) => b.date.compareTo(a.date));

    return items;
  }

  // Statistiques pour l'écran
  static Map<String, int> getCounts(String email) {
    final history = getUserHistory(email);
    return {
      'total': history.length,
      'reservations': history.where((h) => h.type == HistoryType.reservation).length,
      'services': history.where((h) => h.type == HistoryType.service).length,
      'activities': history.where((h) => h.type == HistoryType.activity).length,
      'complaints': history.where((h) => h.type == HistoryType.complaint).length,
    };
  }
}