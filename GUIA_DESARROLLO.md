# 📱 GUÍA DE DESARROLLO - FIESTAKIDS

## 🎯 Visión General del Proyecto

**FiestaKids** es una aplicación Flutter para alquilar locales de fiestas infantiles con:
- Reserva de franjas horarias
- Servicios extras (animación, catering, decoración)
- Pago de señal (simulado)
- Gestión multirol (cliente, admin, staff, gestor)

---

## 📦 Estructura del Proyecto

```
lib/
├── main.dart                 # Entrada principal, init servicios
├── models/
│   └── models.dart          # Todos los modelos de datos
├── services/
│   ├── auth_service.dart    # Autenticación (demo)
│   └── data_service.dart    # Gestión de datos en memoria
├── screens/
│   ├── auth/
│   │   └── login_screen.dart         # Pantalla login
│   ├── customer/
│   │   ├── customer_home_screen.dart # Home cliente
│   │   ├── calendar_screen.dart      # Calendario franjas
│   │   ├── reservation_detail_screen.dart  # Detalles reserva
│   │   └── my_reservations_screen.dart     # Mis reservas
│   ├── admin/
│   │   └── admin_home_screen.dart    # Panel admin
│   ├── staff/
│   │   └── staff_home_screen.dart    # Panel staff
│   └── manager/
│       └── manager_home_screen.dart  # Panel gestor
└── widgets/                 # Componentes reutilizables
```

---

## 🔐 Roles de Usuario

| Rol | Funciones | Color |
|-----|-----------|-------|
| **Cliente** | Reservar, pagar señal, ver contrato, cancelar | Morado |
| **Admin Local** | Bloquear franjas, ver reservas | Naranja |
| **Staff** | Ver checklist de preparación, marcar tareas | Azul |
| **Gestor** | Emitir reembolsos, ver calendario consolidado | Verde Piscina |

### Demo de Login
```
Usuario cliente: usuario@example.com
Usuario admin: admin@example.com
Usuario staff: staff@example.com
Usuario gestor: manager@example.com
Contraseña: cualquiera
```

---

## 📋 Requisitos Funcionales MVP

### ✅ HU-C1: Calendario y Reserva
- [x] Seleccionar fecha
- [x] Ver franjas disponibles (3 por día: 10-13, 14-17, 18-21)
- [ ] Seleccionar franja y proceder a detalles

### ✅ HU-C2: Servicios Extras
- [x] Definidos 6 servicios (animación, catering, decoración)
- [ ] Seleccionar en pantalla de detalles

### ⏳ HU-C3: Pago Señal y Contrato
- [ ] Formulario de datos del niño
- [ ] Calculador de costos
- [ ] Pago simulado
- [ ] Generación PDF contrato
- [ ] Descarga contrato

### ⏳ HU-C4: Cancelación/Reprogramación
- [ ] Opción cancelar en "Mis Reservas"
- [ ] Validar plazo (48h antes)
- [ ] Opción reprogramar

### ⏳ HU-E1: Admin Local
- [ ] Ver todas las reservas
- [ ] Bloquear franjas
- [ ] Desbloquear franjas

### ⏳ HU-E2: Staff
- [ ] Ver checklist automático
- [ ] Marcar items completados
- [ ] Ver detalles servicios solicitados

### ⏳ HU-E3: Gestor
- [ ] Emitir reembolsos parciales
- [ ] Historial de reembolsos

### ⏳ HU-E4: Gestor
- [ ] Calendario consolidado sin conflictos
- [ ] Reporte de ocupación

---

## 🚀 Próximos Pasos (Orden Recomendado)

### Fase 1: Completar Flujo Cliente (Hoy)
1. **ReservationDetailScreen**
   - TextFields: nombre niño, edad, cantidad invitados
   - Selector de servicios extras (checkboxes)
   - Cálculo de precio total
   - Botón "Confirmar y Pagar"

2. **PaymentScreen**
   - Mostrar resumen de costos
   - Entrada simulada de pago (tarjeta)
   - Generar PDF contrato
   - Crear reserva en DataService

3. **MyReservationsScreen**
   - Listar reservas del usuario actual
   - Mostrar estado (pending, confirmed, cancelled)
   - Botones: Ver Contrato, Cancelar, Reprogramar

4. **ContractGenerator**
   - Crear servicio que genere PDF
   - Datos: cliente, niño, fecha, hora, servicios, precio
   - Permitir descarga

### Fase 2: Panel Admin (Mañana)
1. **AdminHomeScreen** con 2 tabs
   - Tab 1: Calendario bloqueable
   - Tab 2: Lista de reservas con filtros

2. **BlockSlotsScreen**
   - Vista de calendario
   - Tocar para bloquear/desbloquear
   - Ingresar razón de bloqueo

3. **ReservationsListScreen**
   - Filtrar por fecha, estado
   - Ver detalles de cada reserva

### Fase 3: Panel Staff (Próxima semana)
1. **StaffHomeScreen** con lista de checklist
   - Mostrar reservas próximas
   - Checklist automático por reserva
   - Marcar items como completados

### Fase 4: Panel Gestor (Próxima semana)
1. **ManagerHomeScreen**
   - Calendario consolidado
   - Reporte ocupación
   - Procesar reembolsos

---

## 📚 Modelos Principales

### User
```dart
User({
  required String id,
  required String name,
  required String email,
  required String phone,
  required UserRole role, // customer, adminLocal, staff, manager
  required DateTime createdAt,
})
```

### TimeSlot
```dart
TimeSlot({
  required String id,
  required DateTime startTime,
  required DateTime endTime,
  required double price,
  bool isAvailable = true,
  String? blockedReason,
})
```

### Reservation
```dart
Reservation({
  required String id,
  required String customerId,
  required String timeSlotId,
  required DateTime date,
  List<ExtraService> extraServices = [],
  double signalAmount = 0,
  ReservationStatus status = pending,
  PaymentStatus paymentStatus = pending,
  required String childName,
  required int childAge,
  required int guestCount,
  String? notes,
  DateTime? createdAt,
  DateTime? modifiedAt,
  String? contractUrl,
})
```

### ExtraService
```dart
ExtraService({
  required String id,
  required String name,
  required String description,
  required double price,
  required String category, // animation, catering, decoration
})
```

### PreparationChecklist
```dart
PreparationChecklist({
  required String id,
  required String reservationId,
  List<ChecklistItem> items = [],
  DateTime? createdAt,
  bool isCompleted = false,
})
```

---

## 🔧 Servicios Disponibles

### AuthService
```dart
AuthService authService = context.read<AuthService>();

// Login
await authService.login(email: 'user@email.com', password: 'pass');

// Check autenticación
authService.isAuthenticated;
authService.currentUser;

// Logout
await authService.logout();
```

### DataService
```dart
DataService dataService = context.read<DataService>();

// Franjas
List<TimeSlot> slots = dataService.getTimeSlots(DateTime.now());
await dataService.blockTimeSlot(slotId, 'Razón');
await dataService.unblockTimeSlot(slotId);

// Reservas
await dataService.createReservation(reservation);
Reservation? res = dataService.getReservationById(id);
List<Reservation> myRes = dataService.getReservationsByCustomerId(customerId);
await dataService.updateReservation(reservation);
await dataService.cancelReservation(reservationId, 'Razón');

// Servicios
List<ExtraService> services = dataService.getAllExtraServices();
List<ExtraService> category = dataService.getServicesByCategory('animation');

// Checklist
await dataService.createChecklist(checklist);
PreparationChecklist? cl = dataService.getChecklistByReservationId(resId);
await dataService.updateChecklist(checklist);

// Reembolsos
await dataService.createRefund(refund);
List<Refund> refunds = dataService.getRefundsByReservationId(resId);
```

---

## 🎨 Estilos y Colores

```dart
// Colores por rol
Colors.purple       // Cliente
Colors.deepOrange   // Admin Local
Colors.blue         // Staff
Colors.teal         // Gestor

// Tema principal
ColorScheme.fromSeed(seedColor: Colors.purple)
useMaterial3: true
```

---

## 💡 Tips de Desarrollo

1. **Usar Provider para estado**
   ```dart
   context.read<DataService>()  // Acceder servicio
   ```

2. **Validar autenticación**
   ```dart
   if (!authService.isAuthenticated) {
     // Redirigir a login
   }
   ```

3. **Manejar logout**
   ```dart
   authService.logout();
   Navigator.pushNamedAndRemoveUntil('/', (_) => false);
   ```

4. **Generar PDFs**
   - Usar package `pdf` y `printing`
   - Crear servicio ContractService

5. **Testing**
   - Login: usa emails con "admin", "staff", "manager"
   - Las franjas se generan automáticamente para 30 días
   - Datos están en memoria (se pierden al cerrar app)

---

## 🐛 Próximos Bugs a Resolver

- [ ] Localización a español en calendario (DateFormat locale)
- [ ] Validar campos vacíos en formularios
- [ ] Manejar edge cases en cancelación (plazo corte)
- [ ] Confirmar logout sin bugs de navegación

---

## 📞 Contacto / Dudas

Este es un MVP. Si necesitas:
- Cambiar colores: edita main.dart theme
- Agregar campos: edita models.dart
- Crear nueva pantalla: sigue estructura /screens
- Modificar lógica: edita services

¡A programar! 🚀
