// lib/screens/invoice_screen.dart
import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hotel_connect/models/reservation.dart';
import 'package:hotel_connect/models/service_booking.dart';
import '../data/reservation_service.dart';
import '../data/auth_service.dart';
import '../data/service_booking_service.dart';
import '../data/complaint_service.dart';
import '../widgets/stat_card.dart';
import 'qr_screen.dart';

class InvoiceScreen extends StatefulWidget {
  const InvoiceScreen({super.key});

  @override
  State<InvoiceScreen> createState() => _InvoiceScreenState();
}

class _InvoiceScreenState extends State<InvoiceScreen> {
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        appBar: AppBar(
          backgroundColor: const Color(0xFF203A43),
          title: Text(
            "Facture & Réclamations",
            style: GoogleFonts.poppins(
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          bottom: const TabBar(
            indicatorColor: Colors.amber,
            labelColor: Colors.amber,
            unselectedLabelColor: Colors.white70,
            tabs: [
              Tab(icon: Icon(Icons.receipt_long), text: "Facture"),
              Tab(icon: Icon(Icons.report_problem), text: "Réclamations"),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _buildInvoiceTab(isDark),
            _buildComplaintsTab(isDark),
          ],
        ),
      ),
    );
  }

  // --- ONGLET FACTURE ---
  Widget _buildInvoiceTab(bool isDark) {
    final email = AuthService.currentUser!.email;
    final reservations = ReservationService.getUserReservations(email);
    final services = ServiceBookingService.getUserBookings(email);
    final total = ServiceBookingService.getTotalInvoice(email);

    final totalSavings = reservations.fold(0.0, (sum, r) => sum + r.discount);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FadeInDown(
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF203A43), Color(0xFF2C5364)],
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                children: [
                  Text("Total à payer",
                      style: GoogleFonts.poppins(color: Colors.white70)),
                  const SizedBox(height: 8),
                  Text(
                    "${total.toStringAsFixed(2)} DT",
                    style: GoogleFonts.poppins(
                      fontSize: 36,
                      fontWeight: FontWeight.bold,
                      color: Colors.amber,
                    ),
                  ),
                ],
              ),
            ),
          ),

          if (totalSavings > 0) ...[
            const SizedBox(height: 12),
            FadeInDown(
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.green.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.green.withOpacity(0.5)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.savings, color: Colors.greenAccent, size: 22),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        "Vous avez économisé ${totalSavings.toStringAsFixed(0)} DT grâce à vos points !",
                        style: GoogleFonts.poppins(
                          color: isDark ? Colors.greenAccent : Colors.green.shade800,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],

          const SizedBox(height: 24),

          Text(
            "📊 Vos statistiques",
            style: GoogleFonts.poppins(
              color: Colors.amber,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.1,
            children: [
              FadeInLeft(
                child: StatCard(
                  icon: Icons.bed,
                  label: "Réservations",
                  value: "${reservations.length}",
                  color: Colors.blueAccent,
                ),
              ),
              FadeInRight(
                child: StatCard(
                  icon: Icons.room_service,
                  label: "Services",
                  value: "${ServiceBookingService.getUserServicesCount(email)}",
                  color: Colors.greenAccent,
                ),
              ),
              FadeInLeft(
                child: StatCard(
                  icon: Icons.event,
                  label: "Activités",
                  value: "${ServiceBookingService.getUserActivitiesCount(email)}",
                  color: Colors.orangeAccent,
                ),
              ),
              FadeInRight(
                child: StatCard(
                  icon: Icons.report_problem,
                  label: "Réclamations",
                  value: "${ComplaintService.getUserComplaintsCount(email)}",
                  color: Colors.redAccent,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          if (reservations.isNotEmpty) ...[
            Text(
              "🏨 Chambres",
              style: GoogleFonts.poppins(
                color: Colors.amber,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            ...reservations.map((r) {
              final canCancel = ReservationService.canCancelReservation(r);
              final hasDiscount = r.discount > 0;
              final canCheckIn = ReservationService.canCheckIn(r);
              final canCheckOut = ReservationService.canCheckOut(r);

              // Couleur du statut
              Color statusColor;
              IconData statusIcon;
              switch (r.status) {
                case 'Check-in':
                  statusColor = Colors.green;
                  statusIcon = Icons.login;
                  break;
                case 'Check-out':
                  statusColor = Colors.grey;
                  statusIcon = Icons.logout;
                  break;
                default:
                  statusColor = Colors.blueAccent;
                  statusIcon = Icons.bookmark;
              }

              return FadeInLeft(
                child: Card(
                  color: isDark ? const Color(0xFF203A43) : Colors.white,
                  margin: const EdgeInsets.only(bottom: 12),
                  child: Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Ligne 1 : Titre + Statut + Bouton QR + Annulation
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                "Chambre réservée",
                                style: TextStyle(
                                  color: isDark ? Colors.white : Colors.black,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            // 🆕 Badge de statut
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: statusColor.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: statusColor.withOpacity(0.5)),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(statusIcon, color: statusColor, size: 14),
                                  const SizedBox(width: 4),
                                  Text(
                                    r.status,
                                    style: TextStyle(
                                      color: statusColor,
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            // Bouton QR
                            IconButton(
                              icon: const Icon(Icons.qr_code_2, color: Colors.amber, size: 20),
                              tooltip: "Ma clé de chambre",
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => QrScreen(reservation: r),
                                  ),
                                );
                              },
                            ),
                            // Bouton Annulation (seulement si 'Réservée')
                            if (r.status == 'Réservée')
                              IconButton(
                                icon: Icon(
                                  Icons.cancel,
                                  color: canCancel ? Colors.redAccent : Colors.grey,
                                  size: 20,
                                ),
                                tooltip: canCancel ? "Annuler" : "Séjour déjà commencé",
                                onPressed: canCancel ? () => _confirmCancel(r, isDark) : null,
                              ),
                          ],
                        ),

                        // Ligne 2 : Dates
                        Text(
                          "${r.checkIn.day}/${r.checkIn.month} → ${r.checkOut.day}/${r.checkOut.month}",
                          style: TextStyle(
                            color: isDark ? Colors.white70 : Colors.black54,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 8),

                        // Ligne 3 : Prix
                        if (hasDiscount) ...[
                          Row(
                            children: [
                              Text(
                                "Prix initial : ",
                                style: TextStyle(
                                  color: isDark ? Colors.white54 : Colors.black45,
                                  fontSize: 13,
                                ),
                              ),
                              Text(
                                "${r.originalPrice.toStringAsFixed(0)} DT",
                                style: TextStyle(
                                  color: isDark ? Colors.white54 : Colors.black45,
                                  fontSize: 13,
                                  decoration: TextDecoration.lineThrough,
                                  decorationColor: Colors.redAccent,
                                  decorationThickness: 2,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Text(
                                "Prix payé : ",
                                style: TextStyle(
                                  color: isDark ? Colors.white70 : Colors.black54,
                                  fontSize: 13,
                                ),
                              ),
                              Text(
                                "${r.totalPrice.toStringAsFixed(0)} DT",
                                style: const TextStyle(
                                  color: Colors.amber,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: Colors.green.withOpacity(0.2),
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(color: Colors.green),
                                ),
                                child: Text(
                                  "-${r.discount.toStringAsFixed(0)} DT",
                                  style: TextStyle(
                                    color: isDark ? Colors.greenAccent : Colors.green.shade800,
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ] else ...[
                          Row(
                            children: [
                              Text(
                                "Prix payé : ",
                                style: TextStyle(
                                  color: isDark ? Colors.white70 : Colors.black54,
                                  fontSize: 13,
                                ),
                              ),
                              Text(
                                "${r.totalPrice.toStringAsFixed(0)} DT",
                                style: const TextStyle(
                                  color: Colors.amber,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ],

                        // 🆕 BOUTONS CHECK-IN / CHECK-OUT
                        if (canCheckIn || canCheckOut) ...[
                          const SizedBox(height: 12),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              onPressed: () async {
                                final error = canCheckIn
                                    ? await ReservationService.performCheckIn(r.id)
                                    : await ReservationService.performCheckOut(r.id);

                                if (!mounted) return;

                                if (error != null) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(content: Text(error), backgroundColor: Colors.redAccent),
                                  );
                                } else {
                                  setState(() {}); // Rafraîchir
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(canCheckIn
                                          ? "✅ Check-in effectué ! Bienvenue."
                                          : "✅ Check-out effectué. Bon voyage !"),
                                      backgroundColor: Colors.green,
                                    ),
                                  );
                                }
                              },
                              icon: Icon(canCheckIn ? Icons.login : Icons.logout),
                              label: Text(canCheckIn ? "Check-in" : "Check-out"),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: canCheckIn ? Colors.green : Colors.grey.shade700,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(vertical: 10),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              );
            }),
            const SizedBox(height: 16),
          ],

          if (services.isNotEmpty) ...[
            Text(
              "🛎️ Services",
              style: GoogleFonts.poppins(
                color: Colors.amber,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            ...services.map(
                  (s) {
                final isCancelled = s.status == 'Annulé';
                // 🆕 Vérifier si l'annulation est possible
                final hoursSince = DateTime.now().difference(s.date).inHours;
                final canCancel = !isCancelled && hoursSince <= 24;

                return FadeInRight(
                  child: Card(
                    color: isDark ? const Color(0xFF203A43) : Colors.white,
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      leading: Icon(
                        isCancelled ? Icons.cancel : Icons.check_circle,
                        color: isCancelled ? Colors.redAccent : Colors.green,
                      ),
                      title: Text(
                        s.serviceName,
                        style: TextStyle(
                          color: isCancelled
                              ? (isDark ? Colors.white38 : Colors.black38)
                              : (isDark ? Colors.white : Colors.black),
                          decoration: isCancelled ? TextDecoration.lineThrough : null,
                        ),
                      ),
                      subtitle: isCancelled
                          ? Text(
                        "Annulé",
                        style: TextStyle(
                          color: Colors.redAccent,
                          fontSize: 12,
                        ),
                      )
                          : null,
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            "${s.price.toStringAsFixed(0)} DT",
                            style: TextStyle(
                              color: isCancelled
                                  ? (isDark ? Colors.white38 : Colors.black38)
                                  : Colors.amber,
                              fontWeight: FontWeight.bold,
                              decoration: isCancelled ? TextDecoration.lineThrough : null,
                            ),
                          ),
                          if (canCancel) ...[
                            const SizedBox(width: 4),
                            IconButton(
                              icon: const Icon(
                                Icons.cancel,
                                color: Colors.redAccent,
                                size: 20,
                              ),
                              tooltip: "Annuler ce service",
                              onPressed: () => _confirmCancelService(s, isDark),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 16),
          ],

          if (reservations.isEmpty && services.isEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.all(40.0),
                child: Column(
                  children: [
                    Icon(Icons.receipt_long, size: 80,
                        color: isDark ? Colors.white24 : Colors.black26),
                    const SizedBox(height: 16),
                    Text(
                      "Aucune dépense pour le moment.",
                      style: TextStyle(
                        color: isDark ? Colors.white54 : Colors.black54,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  // --- ONGLET RÉCLAMATIONS ---
  Widget _buildComplaintsTab(bool isDark) {
    final email = AuthService.currentUser!.email;
    final complaints = ComplaintService.getUserComplaints(email);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: ElevatedButton.icon(
            onPressed: () => _showComplaintDialog(isDark),
            icon: const Icon(Icons.add),
            label: const Text("Nouvelle réclamation"),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.amber,
              foregroundColor: Colors.black,
              minimumSize: const Size(double.infinity, 50),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
        ),
        Expanded(
          child: complaints.isEmpty
              ? Center(
            child: Text(
              "Aucune réclamation.",
              style: TextStyle(
                color: isDark ? Colors.white54 : Colors.black54,
              ),
            ),
          )
              : ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: complaints.length,
            itemBuilder: (context, index) {
              final c = complaints[index];
              return FadeInUp(
                child: Card(
                  color: isDark ? const Color(0xFF203A43) : Colors.white,
                  child: ListTile(
                    leading: const Icon(Icons.report_problem, color: Colors.orange),
                    title: Text(
                      c.subject,
                      style: TextStyle(
                        color: isDark ? Colors.white : Colors.black,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    subtitle: Text(
                      c.message,
                      style: TextStyle(
                        color: isDark ? Colors.white70 : Colors.black54,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    trailing: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: c.status == 'En attente'
                            ? Colors.orange.withOpacity(0.2)
                            : Colors.green.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        c.status,
                        style: TextStyle(
                          color: c.status == 'En attente' ? Colors.orange : Colors.green,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  void _showComplaintDialog(bool isDark) {
    final subjectController = TextEditingController();
    final messageController = TextEditingController();
    String? errorMessage;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setStateDialog) => AlertDialog(
          backgroundColor: isDark ? const Color(0xFF203A43) : Colors.white,
          title: const Text("Nouvelle réclamation", style: TextStyle(color: Colors.amber)),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: subjectController,
                  style: TextStyle(color: isDark ? Colors.white : Colors.black),
                  decoration: InputDecoration(
                    labelText: "Sujet",
                    labelStyle: TextStyle(color: isDark ? Colors.white70 : Colors.black54),
                    enabledBorder: UnderlineInputBorder(
                      borderSide: BorderSide(
                        color: isDark ? Colors.white54 : Colors.black38,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: messageController,
                  maxLines: 4,
                  maxLength: 500,
                  style: TextStyle(color: isDark ? Colors.white : Colors.black),
                  decoration: InputDecoration(
                    labelText: "Message",
                    labelStyle: TextStyle(color: isDark ? Colors.white70 : Colors.black54),
                    enabledBorder: UnderlineInputBorder(
                      borderSide: BorderSide(
                        color: isDark ? Colors.white54 : Colors.black38,
                      ),
                    ),
                  ),
                ),
                if (errorMessage != null)
                  Text(errorMessage!,
                      style: const TextStyle(color: Colors.redAccent, fontSize: 12)),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text("Annuler",
                  style: TextStyle(color: isDark ? Colors.white70 : Colors.black54)),
            ),
            ElevatedButton(
              onPressed: () async {
                final error = await ComplaintService.addComplaint(
                  userEmail: AuthService.currentUser!.email,
                  subject: subjectController.text,
                  message: messageController.text,
                );
                if (error != null) {
                  setStateDialog(() => errorMessage = error);
                } else {
                  Navigator.pop(context);
                  setState(() {});
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text("✅ Réclamation envoyée."),
                      backgroundColor: Colors.green,
                    ),
                  );
                }
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.amber),
              child: const Text("Envoyer", style: TextStyle(color: Colors.black)),
            ),
          ],
        ),
      ),
    );
  }

  void _confirmCancel(Reservation res, bool isDark) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: isDark ? const Color(0xFF203A43) : Colors.white,
        title: const Text("Annuler la réservation ?", style: TextStyle(color: Colors.amber)),
        content: Text(
          "Voulez-vous vraiment annuler cette réservation de ${res.totalPrice.toStringAsFixed(0)} DT ?",
          style: TextStyle(color: isDark ? Colors.white70 : Colors.black87),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text("Non",
                style: TextStyle(color: isDark ? Colors.white70 : Colors.black54)),
          ),
          ElevatedButton(
            onPressed: () async {
              final error = await ReservationService.cancelReservation(res.id);
              if (!context.mounted) return;
              Navigator.pop(context);

              if (error != null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(error), backgroundColor: Colors.redAccent),
                );
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text("✅ Réservation annulée."),
                    backgroundColor: Colors.green,
                  ),
                );
                setState(() {});
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            child: const Text("Oui, annuler", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _confirmCancelService(ServiceBooking booking, bool isDark) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: isDark ? const Color(0xFF203A43) : Colors.white,
        title: Text(
          "Annuler ce service ?",
          style: const TextStyle(color: Colors.amber),
        ),
        content: Text(
          "Voulez-vous annuler \"${booking.serviceName}\" ?\n"
              "Le montant de ${booking.price.toStringAsFixed(0)} DT sera retiré de votre facture.",
          style: TextStyle(color: isDark ? Colors.white70 : Colors.black87),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              "Non",
              style: TextStyle(color: isDark ? Colors.white70 : Colors.black54),
            ),
          ),
          ElevatedButton(
            onPressed: () async {
              final error = await ServiceBookingService.cancelBooking(
                booking.id,
                AuthService.currentUser!.email,
              );
              if (!context.mounted) return;
              Navigator.pop(context);

              if (error != null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(error), backgroundColor: Colors.redAccent),
                );
              } else {
                setState(() {}); // Rafraîchir la facture
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      "✅ Service annulé. -${booking.price.toStringAsFixed(0)} DT sur votre facture.",
                    ),
                    backgroundColor: Colors.green,
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            child: const Text("Oui, annuler", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}