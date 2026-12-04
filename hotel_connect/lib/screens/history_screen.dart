// lib/screens/history_screen.dart
import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';
import 'package:google_fonts/google_fonts.dart';
import '../data/auth_service.dart';
import '../data/history_service.dart';
import '../models/history_item.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  HistoryType? _filter;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final email = AuthService.currentUser!.email;
    final allItems = HistoryService.getUserHistory(email);
    final filteredItems = _filter == null
        ? allItems
        : allItems.where((i) => i.type == _filter).toList();

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: const Color(0xFF203A43),
        title: Text(
          "Mon Historique",
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ),
      body: Column(
        children: [
          _buildFilters(isDark),
          Expanded(
            child: filteredItems.isEmpty
                ? _buildEmptyState(isDark)
                : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: filteredItems.length,
              itemBuilder: (context, index) {
                final item = filteredItems[index];
                return FadeInUp(
                  duration: Duration(milliseconds: 300 + (index * 80)),
                  child: _buildTimelineItem(item, index == filteredItems.length - 1, isDark),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilters(bool isDark) {
    return Container(
      color: isDark ? const Color(0xFF203A43) : Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            _buildChip("Tout", null, isDark),
            _buildChip("🏨 Réservations", HistoryType.reservation, isDark),
            _buildChip("🛎️ Services", HistoryType.service, isDark),
            _buildChip("🎯 Activités", HistoryType.activity, isDark),
            _buildChip("⚠️ Réclamations", HistoryType.complaint, isDark),
          ],
        ),
      ),
    );
  }

  Widget _buildChip(String label, HistoryType? type, bool isDark) {
    final isSelected = _filter == type;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: isSelected,
        onSelected: (_) => setState(() => _filter = type),
        selectedColor: Colors.amber,
        backgroundColor: isDark ? Colors.white10 : Colors.grey.shade200,
        labelStyle: TextStyle(
          color: isSelected
              ? Colors.black
              : (isDark ? Colors.white70 : Colors.black87),
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        ),
      ),
    );
  }

  Widget _buildTimelineItem(HistoryItem item, bool isLast, bool isDark) {
    final color = _getColor(item.type);
    final icon = _getIcon(item.type);

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.2),
                  shape: BoxShape.circle,
                  border: Border.all(color: color, width: 2),
                ),
                child: Icon(icon, color: color, size: 20),
              ),
              if (!isLast)
                Expanded(
                  child: Container(
                    width: 2,
                    color: isDark ? Colors.white24 : Colors.black12,
                  ),
                ),
            ],
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Container(
              margin: const EdgeInsets.only(bottom: 16),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF203A43) : Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: color.withOpacity(0.3)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          item.title,
                          style: GoogleFonts.poppins(
                            color: isDark ? Colors.white : Colors.black,
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                      ),
                      if (item.amount != null)
                        Text(
                          "${item.amount!.toStringAsFixed(0)} DT",
                          style: const TextStyle(
                            color: Colors.amber,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    item.subtitle,
                    style: TextStyle(
                      color: isDark ? Colors.white70 : Colors.black54,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "${item.date.day}/${item.date.month}/${item.date.year}",
                        style: TextStyle(
                          color: isDark ? Colors.white38 : Colors.black38,
                          fontSize: 11,
                        ),
                      ),
                      if (item.status != null)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: color.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            item.status!,
                            style: TextStyle(color: color, fontSize: 10),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(bool isDark) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.history, size: 80,
              color: isDark ? Colors.white24 : Colors.black26),
          const SizedBox(height: 16),
          Text(
            "Aucune activité pour le moment.",
            style: TextStyle(
              color: isDark ? Colors.white54 : Colors.black54,
            ),
          ),
        ],
      ),
    );
  }

  Color _getColor(HistoryType type) {
    switch (type) {
      case HistoryType.reservation:
        return Colors.blueAccent;
      case HistoryType.service:
        return Colors.greenAccent;
      case HistoryType.activity:
        return Colors.orangeAccent;
      case HistoryType.complaint:
        return Colors.redAccent;
    }
  }

  IconData _getIcon(HistoryType type) {
    switch (type) {
      case HistoryType.reservation:
        return Icons.bed;
      case HistoryType.service:
        return Icons.room_service;
      case HistoryType.activity:
        return Icons.event;
      case HistoryType.complaint:
        return Icons.report_problem;
    }
  }
}