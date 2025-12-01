# 🎉 FiestaKids - Aplicación Flutter

Plataforma de reserva de locales para fiestas infantiles con soporte multirol (cliente, admin, staff, gestor).

## 🚀 Inicio Rápido

### Instalación de Dependencias
```bash
flutter pub get
```

### Ejecutar la Aplicación
```bash
flutter run
```

## 🎯 Estado del Proyecto

### ✅ FASE 1: Flujo Cliente (COMPLETADO)
- [x] Autenticación simulada
- [x] Calendario con franjas (automáticamente generadas)
- [x] Formulario de reserva con detalles del niño
- [x] Selección de servicios extras
- [x] Cálculo de costos (señal 50%)
- [x] Pantalla de pago simulado
- [x] Vista de mis reservas
- [x] Cancelación de reservas

### 🚧 FASE 2: Panel Admin (EN DESARROLLO)
- [ ] Bloquear/desbloquear franjas horarias
- [ ] Ver todas las reservas
- [ ] Filtrar por fecha/estado
- [ ] Panel de estadísticas

### 🚧 FASE 3: Panel Staff (PENDIENTE)
- [ ] Visualizar checklist automático por reserva
- [ ] Marcar items como completados
- [ ] Ver detalles de servicios solicitados

### 🚧 FASE 4: Panel Gestor (PENDIENTE)
- [ ] Emitir reembolsos parciales
- [ ] Calendario consolidado sin conflictos
- [ ] Reporte de ocupación

---

## 📱 Cómo Usar

### Login Demo
La aplicación usa autenticación simulada. Usa cualquier email:

```
Cliente Normal:      usuario@example.com
Admin Local:         admin@example.com  
Staff:               staff@example.com
Gestor:              manager@example.com
Contraseña:          cualquiera (no se valida)
```

### Flujo Cliente
1. **Login** → Ingresa con email que contenga "admin", "staff" o "manager" para probar esos roles
2. **Calendario** → Selecciona una fecha (automáticamente hay franjas para 30 días)
3. **Reserva** → Ingresa datos del niño, cantidad de invitados, servicios extras
4. **Pago** → Paga la señal (50% del total) con tarjeta demo: 4242424242424242
5. **Confirmación** → Tu reserva está lista
6. **Mis Reservas** → Ve todas tus reservas, descarga contrato o cancela

---

## 📁 Estructura del Proyecto

```
lib/
├── main.dart                          # Punto de entrada
├── models/models.dart                 # Modelos de datos
├── services/
│   ├── auth_service.dart             # Autenticación
│   └── data_service.dart             # Gestión de datos
└── screens/
    ├── auth/login_screen.dart
    ├── customer/
    │   ├── customer_home_screen.dart
    │   ├── calendar_screen.dart
    │   ├── reservation_detail_screen.dart
    │   └── my_reservations_screen.dart
    ├── admin/admin_home_screen.dart
    ├── staff/staff_home_screen.dart
    └── manager/manager_home_screen.dart
```

---

## 🛠 Características Técnicas

### Dependencias Principales
- **flutter**: Framework UI
- **provider**: State management
- **intl**: Localización y formatos de fecha
- **uuid**: Generación de IDs únicos
- **shared_preferences**: Persistencia local (listos para implementar)
- **pdf**: Generación de PDFs (listos para implementar)
- **printing**: Impresión de PDFs (listos para implementar)

### Características Implementadas
- ✅ Autenticación multirol
- ✅ Gestión de estado con Provider
- ✅ DataService en memoria con datos de demo
- ✅ Generación automática de franjas (30 días)
- ✅ 6 servicios extras predefinidos
- ✅ Cálculo de costos y señal
- ✅ Creación automática de checklist para staff
- ✅ Cancelación de reservas (libera franja)
- ✅ Navegación entre roles

---

## 📋 Modelos de Datos

### User (Usuario)
```dart
id, name, email, phone, role (customer|adminLocal|staff|manager), createdAt
```

### TimeSlot (Franja Horaria)
```dart
id, startTime, endTime, price, isAvailable, blockedReason
```

### Reservation (Reserva)
```dart
id, customerId, timeSlotId, date, extraServices[], signalAmount,
status (pending|confirmed|cancelled|completed),
paymentStatus (pending|completed|refunded),
childName, childAge, guestCount, notes, createdAt, modifiedAt, contractUrl
```

### ExtraService (Servicio Extra)
```dart
id, name, description, price, category (animation|catering|decoration)
```

### PreparationChecklist (Checklist de Preparación)
```dart
id, reservationId, items[], createdAt, isCompleted
```

---

## 🔐 Roles y Permisos

| Funcionalidad | Cliente | Admin | Staff | Gestor |
|---|---|---|---|---|
| Ver calendario | ✅ | ✅ | - | ✅ |
| Reservar | ✅ | - | - | - |
| Pagar señal | ✅ | - | - | - |
| Bloquear franjas | - | ✅ | - | - |
| Ver checklist | - | - | ✅ | - |
| Emitir reembolsos | - | - | - | ✅ |
| Ver reportes | - | ✅ | - | ✅ |

---

## 🎨 Colores por Rol

- **Cliente**: Morado (#7C3AED)
- **Admin Local**: Naranja Profundo (#EA580C)
- **Staff**: Azul (#3B82F6)
- **Gestor**: Verde Piscina (#14B8A6)

---

## 📚 Documentación Adicional

Lee `GUIA_DESARROLLO.md` para:
- Guía de desarrollo detallada
- Próximos pasos recomendados
- Ejemplos de código
- Tips de desarrollo

---

## 🚀 Próximos Pasos (Prioridad)

### 1. Panel Admin Local (Mañana)
```dart
- Crear AdminReservationsListScreen
- Crear BlockSlotsScreen
- Implementar bloqueo/desbloqueo de franjas
```

### 2. Panel Staff (Próxima semana)
```dart
- Crear StaffChecklistScreen
- Mostrar checklist por reserva
- Permitir marcar items completados
```

### 3. Panel Gestor (Próxima semana)
```dart
- Crear RefundScreen
- Crear ReportOccupancyScreen
- Implementar lógica de reembolsos
```

### 4. Mejoras General
```dart
- Generar PDFs de contratos reales
- Integración con backend (REST/GraphQL)
- Persistencia en base de datos
- Notificaciones push
- Validación de campos mejorada
```

---

## 🐛 Bugs Conocidos / Tareas

- [ ] Localización de fechas en español (DateFormat con locale)
- [ ] Validación de campos vacíos mejorada
- [ ] Implementar generación real de PDFs
- [ ] Lógica de reembolsos según plazo (48h, 24h)
- [ ] Confirmación de logout

---

## 💡 Tips para Desarrolladores

1. **Para agregar un nuevo campo a User**: Edita `models.dart` → `User` class
2. **Para agregar un nuevo servicio**: Usa `DataService._initializeSampleData()`
3. **Para probar otro rol**: Login con email que contenga "admin", "staff" o "manager"
4. **Para ver datos en debug**: Usa `context.read<DataService>()`
5. **Para navegar entre pantallas**: Usa `Navigator.push()` o `Navigator.pop()`

---

## 📞 Preguntas Frecuentes

**P: ¿Los datos se guardan permanentemente?**
A: No, están en memoria. Al cerrar la app, se pierden. Próximo paso: integrar base de datos.

**P: ¿Cómo cambio los colores?**
A: En `main.dart`, modifica el `theme` de `MaterialApp`.

**P: ¿Cómo agrego más servicios extras?**
A: En `data_service.dart`, en el método `_initializeSampleData()`, agrega más items a `_extraServices`.

**P: ¿Funciona en web/desktop?**
A: Flutter permite compilar para web, Windows, macOS. Próximo paso: testing en esas plataformas.

---

## 📄 Licencia

Este proyecto es educativo y de demostración.

---

**¡Gracias por usar FiestaKids! 🎉**

Para dudas o sugerencias, contacta al equipo de desarrollo.
# appfiestasinfantiles
# appfi
