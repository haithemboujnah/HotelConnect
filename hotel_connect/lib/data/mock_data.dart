
import '../models/models.dart';

class MockData {
  // ==================== CHAMBRES ====================
  static List<Room> rooms = [
    Room(id: '1', number: '101', type: 'Simple', pricePerNight: 80.0),
    Room(id: '2', number: '102', type: 'Double', pricePerNight: 120.0),
    Room(id: '3', number: '103', type: 'Deluxe', pricePerNight: 180.0),

    Room(id: '4', number: '201', type: 'Simple', pricePerNight: 80.0),
    Room(id: '5', number: '202', type: 'Double', pricePerNight: 120.0),
    Room(id: '6', number: '203', type: 'Suite', pricePerNight: 250.0),

    Room(id: '7', number: '301', type: 'Double', pricePerNight: 120.0),
    Room(id: '8', number: '302', type: 'Deluxe', pricePerNight: 180.0),
    Room(id: '9', number: '303', type: 'Presidential', pricePerNight: 400.0),
  ];

  // ==================== SERVICES ====================
  static List<ServiceItem> services = [
    // Room Service
    ServiceItem(
      id: 's1',
      name: 'Petit Déjeuner',
      price: 15.0,
      category: 'room_service',
    ),
    ServiceItem(
      id: 's2',
      name: 'Dîner Gourmet',
      price: 45.0,
      category: 'room_service',
    ),
    ServiceItem(
      id: 's3',
      name: 'Boissons Fraîches',
      price: 10.0,
      category: 'room_service',
    ),
    ServiceItem(
      id: 's4',
      name: 'Ménage Express',
      price: 20.0,
      category: 'room_service',
    ),
    ServiceItem(
      id: 's5',
      name: 'Déjeuner en Chambre',
      price: 35.0,
      category: 'room_service',
    ),
    ServiceItem(
      id: 's6',
      name: 'Plateau de Fruits',
      price: 18.0,
      category: 'room_service',
    ),
    ServiceItem(
      id: 's7',
      name: 'Service de Blanchisserie',
      price: 25.0,
      category: 'room_service',
    ),
    ServiceItem(
      id: 's8',
      name: 'Transport Aéroport',
      price: 40.0,
      category: 'room_service',
    ),

    // Activités
    ServiceItem(
      id: 'a1',
      name: 'Accès Spa',
      price: 30.0,
      category: 'activity',
      maxCapacity: 10,
    ),
    ServiceItem(
      id: 'a2',
      name: 'Excursion Medina',
      price: 50.0,
      category: 'activity',
      maxCapacity: 5,
    ),
    ServiceItem(
      id: 'a3',
      name: 'Cours de Yoga',
      price: 25.0,
      category: 'activity',
      maxCapacity: 8,
    ),
    ServiceItem(
      id: 'a4',
      name: 'Dîner Spectacle',
      price: 60.0,
      category: 'activity',
      maxCapacity: 20,
    ),
    ServiceItem(
      id: 'a5',
      name: 'Piscine Chauffée',
      price: 15.0,
      category: 'activity',
      maxCapacity: 15,
    ),
    ServiceItem(
      id: 'a6',
      name: 'Massage Relaxant',
      price: 45.0,
      category: 'activity',
      maxCapacity: 5,
    ),
    ServiceItem(
      id: 'a7',
      name: 'Salle de Fitness',
      price: 10.0,
      category: 'activity',
      maxCapacity: 12,
    ),
  ];

  // ==================== FACTURE ACTUELLE ====================
  static Invoice currentInvoice = Invoice(
    id: 'INV-001',
    lines: [
      InvoiceLine(
        description: 'Réservation Chambre 101 (2 nuits)',
        amount: 160.0,
      ),
      InvoiceLine(
        description: 'Petit Déjeuner (2 personnes)',
        amount: 30.0,
      ),
      InvoiceLine(
        description: 'Accès Spa',
        amount: 30.0,
      ),
      InvoiceLine(
        description: 'Dîner Gourmet',
        amount: 45.0,
      ),
      InvoiceLine(
        description: 'Transport Aéroport',
        amount: 40.0,
      ),
    ],
  );

  // ==================== STATISTIQUES ====================
  static int get totalRooms => rooms.length;

  static int get totalServices => services.length;

  static int get totalActivities =>
      services.where((s) => s.category == 'activity').length;

  static int get totalRoomServices =>
      services.where((s) => s.category == 'room_service').length;

  static double get invoiceTotal =>
      currentInvoice.lines.fold(0.0, (sum, line) => sum + line.amount);
}
