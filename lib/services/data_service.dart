import '../models/models.dart';

/// Servicio para gestionar datos (franjas, reservas, servicios extras)
class DataService {
  static final DataService _instance = DataService._internal();

  // En memoria para demo rápida
  final List<TimeSlot> _timeSlots = [];
  final List<ExtraService> _extraServices = [];
  final List<Reservation> _reservations = [];
  final List<PreparationChecklist> _checklists = [];
  final List<Refund> _refunds = [];

  DataService._internal();

  factory DataService() {
    return _instance;
  }

  Future<void> init() async {
    _initializeSampleData();
  }

  /// Inicializa datos de ejemplo
  void _initializeSampleData() {
    // Generar franjas para los próximos 30 días
    final now = DateTime.now();
    for (int day = 1; day <= 30; day++) {
      final date = now.add(Duration(days: day));
      // 3 franjas por día: mañana, tarde, noche
      _timeSlots.add(
        TimeSlot(
          startTime: DateTime(date.year, date.month, date.day, 10, 0),
          endTime: DateTime(date.year, date.month, date.day, 13, 0),
          price: 80.0,
          isAvailable: true,
        ),
      );
      _timeSlots.add(
        TimeSlot(
          startTime: DateTime(date.year, date.month, date.day, 14, 0),
          endTime: DateTime(date.year, date.month, date.day, 17, 0),
          price: 100.0,
          isAvailable: true,
        ),
      );
      _timeSlots.add(
        TimeSlot(
          startTime: DateTime(date.year, date.month, date.day, 18, 0),
          endTime: DateTime(date.year, date.month, date.day, 21, 0),
          price: 120.0,
          isAvailable: true,
        ),
      );
    }

    // Servicios extras
    _extraServices.addAll([
      ExtraService(
        name: 'Animador Profesional',
        description: 'Animador para niños de 2-12 años',
        price: 60.0,
        category: 'animation',
      ),
      ExtraService(
        name: 'Catering Básico',
        description: 'Sándwiches, refrescos, dulces',
        price: 30.0,
        category: 'catering',
      ),
      ExtraService(
        name: 'Catering Completo',
        description: 'Comida completa, bebidas, postres',
        price: 75.0,
        category: 'catering',
      ),
      ExtraService(
        name: 'Decoración Temática',
        description: 'Globos, banners, luces temáticas',
        price: 50.0,
        category: 'decoration',
      ),
      ExtraService(
        name: 'Pastel Personalizado',
        description: 'Pastel hecho a medida',
        price: 40.0,
        category: 'catering',
      ),
      ExtraService(
        name: 'Música y DJ',
        description: 'Servicio de DJ con equipo completo',
        price: 80.0,
        category: 'animation',
      ),
    ]);
  }

  // ============ FRANJAS HORARIAS ============
  List<TimeSlot> getTimeSlots(DateTime date) {
    return _timeSlots
        .where((slot) =>
            slot.startTime.year == date.year &&
            slot.startTime.month == date.month &&
            slot.startTime.day == date.day)
        .toList();
  }

  TimeSlot? getTimeSlotById(String id) {
    try {
      return _timeSlots.firstWhere((slot) => slot.id == id);
    } catch (e) {
      return null;
    }
  }

  /// Bloquear una franja (Admin)
  Future<bool> blockTimeSlot(String timeSlotId, String reason) async {
    final index = _timeSlots.indexWhere((slot) => slot.id == timeSlotId);
    if (index != -1) {
      final slot = _timeSlots[index];
      _timeSlots[index] = TimeSlot(
        id: slot.id,
        startTime: slot.startTime,
        endTime: slot.endTime,
        price: slot.price,
        isAvailable: false,
        blockedReason: reason,
      );
      return true;
    }
    return false;
  }

  /// Desbloquear una franja (Admin)
  Future<bool> unblockTimeSlot(String timeSlotId) async {
    final index = _timeSlots.indexWhere((slot) => slot.id == timeSlotId);
    if (index != -1) {
      final slot = _timeSlots[index];
      _timeSlots[index] = TimeSlot(
        id: slot.id,
        startTime: slot.startTime,
        endTime: slot.endTime,
        price: slot.price,
        isAvailable: true,
      );
      return true;
    }
    return false;
  }

  // ============ SERVICIOS EXTRAS ============
  List<ExtraService> getAllExtraServices() => _extraServices;

  List<ExtraService> getServicesByCategory(String category) {
    return _extraServices.where((s) => s.category == category).toList();
  }

  // ============ RESERVAS ============
  Future<bool> createReservation(Reservation reservation) async {
    _reservations.add(reservation);
    // Marcar la franja como no disponible
    final index = _timeSlots.indexWhere((s) => s.id == reservation.timeSlotId);
    if (index != -1) {
      final slot = _timeSlots[index];
      _timeSlots[index] = TimeSlot(
        id: slot.id,
        startTime: slot.startTime,
        endTime: slot.endTime,
        price: slot.price,
        isAvailable: false,
        blockedReason: 'Reservado',
      );
    }
    return true;
  }

  Reservation? getReservationById(String id) {
    try {
      return _reservations.firstWhere((r) => r.id == id);
    } catch (e) {
      return null;
    }
  }

  List<Reservation> getReservationsByCustomerId(String customerId) {
    return _reservations.where((r) => r.customerId == customerId).toList();
  }

  List<Reservation> getAllReservations() => _reservations;

  Future<bool> updateReservation(Reservation reservation) async {
    final index = _reservations.indexWhere((r) => r.id == reservation.id);
    if (index != -1) {
      _reservations[index] = reservation;
      return true;
    }
    return false;
  }

  /// Cancelar reserva y liberar franja
  Future<bool> cancelReservation(String reservationId, String reason) async {
    final index = _reservations.indexWhere((r) => r.id == reservationId);
    if (index != -1) {
      final reservation = _reservations[index];
      _reservations[index] = Reservation(
        id: reservation.id,
        customerId: reservation.customerId,
        timeSlotId: reservation.timeSlotId,
        date: reservation.date,
        extraServices: reservation.extraServices,
        signalAmount: reservation.signalAmount,
        status: ReservationStatus.cancelled,
        paymentStatus: reservation.paymentStatus,
        childName: reservation.childName,
        childAge: reservation.childAge,
        guestCount: reservation.guestCount,
        notes: reservation.notes,
        createdAt: reservation.createdAt,
        modifiedAt: DateTime.now(),
        contractUrl: reservation.contractUrl,
      );

      // Liberar franja
      final slotIndex =
          _timeSlots.indexWhere((s) => s.id == reservation.timeSlotId);
      if (slotIndex != -1) {
        final slot = _timeSlots[slotIndex];
        _timeSlots[slotIndex] = TimeSlot(
          id: slot.id,
          startTime: slot.startTime,
          endTime: slot.endTime,
          price: slot.price,
          isAvailable: true,
        );
      }

      return true;
    }
    return false;
  }

  // ============ CHECKLIST ============
  Future<bool> createChecklist(PreparationChecklist checklist) async {
    _checklists.add(checklist);
    return true;
  }

  PreparationChecklist? getChecklistByReservationId(String reservationId) {
    try {
      return _checklists
          .firstWhere((c) => c.reservationId == reservationId);
    } catch (e) {
      return null;
    }
  }

  List<PreparationChecklist> getAllChecklists() => _checklists;

  Future<bool> updateChecklist(PreparationChecklist checklist) async {
    final index =
        _checklists.indexWhere((c) => c.id == checklist.id);
    if (index != -1) {
      _checklists[index] = checklist;
      return true;
    }
    return false;
  }

  // ============ REEMBOLSOS ============
  Future<bool> createRefund(Refund refund) async {
    _refunds.add(refund);
    return true;
  }

  List<Refund> getRefundsByReservationId(String reservationId) {
    return _refunds.where((r) => r.reservationId == reservationId).toList();
  }

  List<Refund> getAllRefunds() => _refunds;
}
