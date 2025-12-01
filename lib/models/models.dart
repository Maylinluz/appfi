import 'package:uuid/uuid.dart';

// Modelos principales de la aplicación

// Rol de usuario
enum UserRole { customer, adminLocal, staff, manager }

// Estado de reserva
enum ReservationStatus { pending, confirmed, cancelled, completed }

// Estado de pago
enum PaymentStatus { pending, completed, refunded }

// Usuario
class User {
  final String id;
  final String name;
  final String email;
  final String phone;
  final UserRole role;
  final DateTime createdAt;

  User({
    String? id,
    required this.name,
    required this.email,
    required this.phone,
    required this.role,
    DateTime? createdAt,
  })  : id = id ?? const Uuid().v4(),
        createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phone': phone,
      'role': role.toString(),
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory User.fromMap(Map<String, dynamic> map) {
    return User(
      id: map['id'],
      name: map['name'],
      email: map['email'],
      phone: map['phone'],
      role: UserRole.values.firstWhere(
        (e) => e.toString() == map['role'],
        orElse: () => UserRole.customer,
      ),
      createdAt: DateTime.parse(map['createdAt']),
    );
  }
}

// Franja horaria
class TimeSlot {
  final String id;
  final DateTime startTime;
  final DateTime endTime;
  final double price;
  final bool isAvailable;
  final String? blockedReason;

  TimeSlot({
    String? id,
    required this.startTime,
    required this.endTime,
    required this.price,
    this.isAvailable = true,
    this.blockedReason,
  }) : id = id ?? const Uuid().v4();

  String get displayTime {
    final startStr = '${startTime.hour.toString().padLeft(2, '0')}:${startTime.minute.toString().padLeft(2, '0')}';
    final endStr = '${endTime.hour.toString().padLeft(2, '0')}:${endTime.minute.toString().padLeft(2, '0')}';
    return '$startStr - $endStr';
  }

  Duration get duration => endTime.difference(startTime);

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'startTime': startTime.toIso8601String(),
      'endTime': endTime.toIso8601String(),
      'price': price,
      'isAvailable': isAvailable,
      'blockedReason': blockedReason,
    };
  }

  factory TimeSlot.fromMap(Map<String, dynamic> map) {
    return TimeSlot(
      id: map['id'],
      startTime: DateTime.parse(map['startTime']),
      endTime: DateTime.parse(map['endTime']),
      price: (map['price'] as num).toDouble(),
      isAvailable: map['isAvailable'] ?? true,
      blockedReason: map['blockedReason'],
    );
  }
}

// Servicio extra
class ExtraService {
  final String id;
  final String name;
  final String description;
  final double price;
  final String category; // animation, catering, decoration, etc.

  ExtraService({
    String? id,
    required this.name,
    required this.description,
    required this.price,
    required this.category,
  }) : id = id ?? const Uuid().v4();

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'price': price,
      'category': category,
    };
  }

  factory ExtraService.fromMap(Map<String, dynamic> map) {
    return ExtraService(
      id: map['id'],
      name: map['name'],
      description: map['description'],
      price: (map['price'] as num).toDouble(),
      category: map['category'],
    );
  }
}

// Reserva
class Reservation {
  final String id;
  final String customerId;
  final String timeSlotId;
  final DateTime date;
  final List<ExtraService> extraServices;
  final double signalAmount;
  final ReservationStatus status;
  final PaymentStatus paymentStatus;
  final String childName;
  final int childAge;
  final int guestCount;
  final String? notes;
  final DateTime createdAt;
  final DateTime? modifiedAt;
  final String? contractUrl;

  Reservation({
    String? id,
    required this.customerId,
    required this.timeSlotId,
    required this.date,
    this.extraServices = const [],
    this.signalAmount = 0,
    this.status = ReservationStatus.pending,
    this.paymentStatus = PaymentStatus.pending,
    required this.childName,
    required this.childAge,
    required this.guestCount,
    this.notes,
    DateTime? createdAt,
    this.modifiedAt,
    this.contractUrl,
  })  : id = id ?? const Uuid().v4(),
        createdAt = createdAt ?? DateTime.now();

  double get totalCost {
    double extra = extraServices.fold(0, (sum, service) => sum + service.price);
    return signalAmount + extra;
  }

  double get remainingPayment => totalCost - signalAmount;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'customerId': customerId,
      'timeSlotId': timeSlotId,
      'date': date.toIso8601String(),
      'extraServices': extraServices.map((s) => s.toMap()).toList(),
      'signalAmount': signalAmount,
      'status': status.toString(),
      'paymentStatus': paymentStatus.toString(),
      'childName': childName,
      'childAge': childAge,
      'guestCount': guestCount,
      'notes': notes,
      'createdAt': createdAt.toIso8601String(),
      'modifiedAt': modifiedAt?.toIso8601String(),
      'contractUrl': contractUrl,
    };
  }

  factory Reservation.fromMap(Map<String, dynamic> map) {
    return Reservation(
      id: map['id'],
      customerId: map['customerId'],
      timeSlotId: map['timeSlotId'],
      date: DateTime.parse(map['date']),
      extraServices: (map['extraServices'] as List?)
          ?.map((s) => ExtraService.fromMap(s as Map<String, dynamic>))
          .toList() ?? [],
      signalAmount: (map['signalAmount'] as num).toDouble(),
      status: ReservationStatus.values.firstWhere(
        (e) => e.toString() == map['status'],
        orElse: () => ReservationStatus.pending,
      ),
      paymentStatus: PaymentStatus.values.firstWhere(
        (e) => e.toString() == map['paymentStatus'],
        orElse: () => PaymentStatus.pending,
      ),
      childName: map['childName'],
      childAge: map['childAge'],
      guestCount: map['guestCount'],
      notes: map['notes'],
      createdAt: DateTime.parse(map['createdAt']),
      modifiedAt: map['modifiedAt'] != null ? DateTime.parse(map['modifiedAt']) : null,
      contractUrl: map['contractUrl'],
    );
  }
}

// Checklist de preparación para staff
class PreparationChecklist {
  final String id;
  final String reservationId;
  final List<ChecklistItem> items;
  final DateTime createdAt;
  final bool isCompleted;

  PreparationChecklist({
    String? id,
    required this.reservationId,
    this.items = const [],
    DateTime? createdAt,
    this.isCompleted = false,
  }) : id = id ?? const Uuid().v4(),
       createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'reservationId': reservationId,
      'items': items.map((i) => i.toMap()).toList(),
      'createdAt': createdAt.toIso8601String(),
      'isCompleted': isCompleted,
    };
  }

  factory PreparationChecklist.fromMap(Map<String, dynamic> map) {
    return PreparationChecklist(
      id: map['id'],
      reservationId: map['reservationId'],
      items: (map['items'] as List?)
          ?.map((i) => ChecklistItem.fromMap(i as Map<String, dynamic>))
          .toList() ?? [],
      createdAt: DateTime.parse(map['createdAt']),
      isCompleted: map['isCompleted'] ?? false,
    );
  }
}

// Elemento del checklist
class ChecklistItem {
  final String id;
  final String title;
  final String description;
  bool isCompleted;
  final String? assignedTo;

  ChecklistItem({
    String? id,
    required this.title,
    required this.description,
    this.isCompleted = false,
    this.assignedTo,
  }) : id = id ?? const Uuid().v4();

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'isCompleted': isCompleted,
      'assignedTo': assignedTo,
    };
  }

  factory ChecklistItem.fromMap(Map<String, dynamic> map) {
    return ChecklistItem(
      id: map['id'],
      title: map['title'],
      description: map['description'],
      isCompleted: map['isCompleted'] ?? false,
      assignedTo: map['assignedTo'],
    );
  }
}

// Reembolso
class Refund {
  final String id;
  final String reservationId;
  final double amount;
  final String reason;
  final DateTime processedAt;
  final bool isProcessed;

  Refund({
    String? id,
    required this.reservationId,
    required this.amount,
    required this.reason,
    DateTime? processedAt,
    this.isProcessed = false,
  })  : id = id ?? const Uuid().v4(),
        processedAt = processedAt ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'reservationId': reservationId,
      'amount': amount,
      'reason': reason,
      'processedAt': processedAt.toIso8601String(),
      'isProcessed': isProcessed,
    };
  }

  factory Refund.fromMap(Map<String, dynamic> map) {
    return Refund(
      id: map['id'],
      reservationId: map['reservationId'],
      amount: (map['amount'] as num).toDouble(),
      reason: map['reason'],
      processedAt: DateTime.parse(map['processedAt']),
      isProcessed: map['isProcessed'] ?? false,
    );
  }
}
