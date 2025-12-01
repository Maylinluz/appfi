# ❓ PREGUNTAS Y RESPUESTAS FRECUENTES - FIESTAKIDS

## 🚀 Inicio y Ejecución

### P: ¿Cómo ejecuto la aplicación?
**R:**
```bash
# Opción 1: Desde terminal PowerShell (Windows)
cd d:\AppFinal\appfiestaas
flutter pub get
flutter run

# Opción 2: Usar script (Windows)
.\run.bat

# Opción 3: Usar script (Linux/Mac)
chmod +x run.sh
./run.sh
```

### P: Me dice "No devices found"
**R:** Necesitas un emulador o dispositivo:
- Android: Abre Android Studio → AVD Manager → Crea/inicia emulador
- iOS: Abre Xcode → Simula un iPhone
- Web: `flutter run -d chrome`

### P: ¿Qué versión de Flutter necesito?
**R:** Flutter 3.9.2 o superior
```bash
flutter --version
flutter upgrade  # si necesitas actualizar
```

---

## 🔐 Autenticación

### P: ¿Cuáles son las credenciales de prueba?
**R:**
```
CLIENTE:  usuario@example.com / password123
ADMIN:    admin@example.com / password123
STAFF:    staff@example.com / password123
GESTOR:   manager@example.com / password123

NOTA: La contraseña NO se valida, cualquiera funciona
```

### P: ¿Cómo se asignan los roles?
**R:** En AuthService, se verifica si el email contiene:
```dart
- "admin"   → UserRole.adminLocal (naranja)
- "staff"   → UserRole.staff (azul)
- "manager" → UserRole.manager (verde)
- Nada     → UserRole.customer (morado, por defecto)
```

### P: ¿Se guardan los usuarios después de cerrar la app?
**R:** Sí, la sesión actual se guarda en SharedPreferences.
Al abrir de nuevo, si hay usuario guardado, entra directamente sin login.
Para probar otro rol, debes hacer logout primero.

---

## 📅 Calendario y Franjas

### P: ¿De dónde salen las franjas?
**R:** Se generan automáticamente en `DataService.init()`:
- 30 días siguientes desde hoy
- 3 franjas por día
- Horarios: 10-13, 14-17, 18-21 (horas locales)
- Precios: $80, $100, $120
- Total: 90 franjas

### P: ¿Cómo agrego más franjas?
**R:** Modifica `data_service.dart`:
```dart
void _initializeSampleData() {
  // Cambiar: for (int day = 1; day <= 30; day++)
  // A:      for (int day = 1; day <= 60; day++)  // 60 días
  
  // O agregar franjas manuales en _timeSlots
}
```

### P: ¿Por qué no veo franjas en una fecha?
**R:** 
- Asegúrate de seleccionar futuro (no pasado)
- Verifica que la fecha esté dentro de los 30 días
- Intenta cambiar de fecha

### P: ¿Cómo bloqueo una franja manualmente?
**R:** Próximamente en Admin Panel. Por ahora:
```dart
// En DataService, puedes hacer:
dataService.blockTimeSlot(slotId, 'Razón');
```

---

## 💰 Precios y Costos

### P: ¿Cómo se calcula el costo total?
**R:**
```
Total = Precio Franja + Suma de Servicios Seleccionados

Ejemplo:
- Franja 14-17: $100
- Animador: $60
- Decoración: $50
- Total: $210

Señal a pagar (50%): $105
Saldo pendiente: $105
```

### P: ¿Se puede cambiar el porcentaje de señal?
**R:** Sí, en `reservation_detail_screen.dart`:
```dart
double signalAmount = totalCost * 0.5;  // 50%
// Cambiar 0.5 a otro valor (ej: 0.3 para 30%)
```

### P: ¿Qué servicios extras hay?
**R:**
1. Animador Profesional - $60
2. Catering Básico - $30
3. Catering Completo - $75
4. Decoración Temática - $50
5. Pastel Personalizado - $40
6. Música y DJ - $80

### P: ¿Cómo agrego un nuevo servicio?
**R:** En `data_service.dart`:
```dart
void _initializeSampleData() {
  _extraServices.addAll([
    // ... servicios existentes
    
    ExtraService(
      name: 'Fotógrafo',
      description: 'Fotografía profesional del evento',
      price: 100.0,
      category: 'photography',
    ),
  ]);
}
```

---

## 📝 Reservas

### P: ¿Cómo creo una reserva?
**R:**
1. Login como cliente
2. Ir a pestaña "Reservar"
3. Selecciona fecha
4. Toca una franja disponible
5. Completa formulario:
   - Nombre del niño
   - Edad (2-14)
   - Cantidad de invitados (5-35)
   - Servicios (opcionales)
   - Notas (opcionales)
6. Toca "Ir a Pago"
7. Ingresa número de tarjeta: 4242424242424242
8. Toca "Procesar Pago"
9. ¡Confirmación!

### P: ¿Puedo cambiar una reserva después de confirmarla?
**R:** Aún no. Próximamente se implementará "Reprogramar".
Por ahora: Cancelar + Crear nueva.

### P: ¿Cómo cancelo una reserva?
**R:**
1. Ir a "Mis Reservas"
2. Toca botón "Cancelar" de la reserva
3. Confirma en dialog
4. Estado cambia a "Cancelada"

### P: ¿Qué pasa con la señal si cancelo?
**R:** 
- Se muestra mensaje con política de reembolsos
- Próximamente: reembolso automático según plazo (48h, 24h, 0h)

---

## 🛠 Desarrollo

### P: ¿Cómo agrego un nuevo campo a User?
**R:** En `models.dart`:
```dart
class User {
  final String telefono;  // Nuevo campo
  
  User({
    // ... otros parámetros
    required this.telefono,  // Agregar
  });
}
```

### P: ¿Dónde agrego nuevas pantallas?
**R:**
1. Crea carpeta: `lib/screens/nueva_funcionalidad/`
2. Crea archivo: `nueva_pantalla.dart`
3. Implementa `StatelessWidget` o `StatefulWidget`
4. Importa en `main.dart` o en la pantalla que lo llamará
5. Navega con `Navigator.push()`

### P: ¿Cómo accedo a los servicios desde cualquier pantalla?
**R:**
```dart
import 'package:provider/provider.dart';

// En cualquier Widget:
final dataService = context.read<DataService>();
final authService = context.read<AuthService>();

// O reactivo (escucha cambios):
@override
Widget build(BuildContext context) {
  final data = context.watch<DataService>();
  // Reconstruye si data cambia
}
```

### P: ¿Cómo debugueo?
**R:**
```dart
// Agregar prints
print('Debug: ${dataService.getAllReservations()}');

// O usar Flutter DevTools
flutter pub global activate devtools
devtools

// O en VS Code: Clic en Debug
```

---

## 📱 UI/UX

### P: ¿Cómo cambio los colores?
**R:** En `main.dart`:
```dart
theme: ThemeData(
  colorScheme: ColorScheme.fromSeed(
    seedColor: Colors.purple,  // Cambiar aquí
  ),
  useMaterial3: true,
),
```

### P: ¿Cómo cambio el idioma a español?
**R:** Localización lista pero no completamente configurada.
Para completar:
```dart
// En pubspec.yaml agregar:
flutter_localization: ^0.6.0

// En main.dart:
localizationsDelegates: [
  GlobalMaterialLocalizations.delegate,
  GlobalWidgetsLocalizations.delegate,
  GlobalCupertinoLocalizations.delegate,
],
supportedLocales: [
  Locale('es', 'ES'),
  Locale('en', 'US'),
],
```

### P: ¿Cómo adapto para diferentes tamaños de pantalla?
**R:** Usa `MediaQuery`:
```dart
double width = MediaQuery.of(context).size.width;

if (width < 600) {
  // Teléfono
} else if (width < 900) {
  // Tablet
} else {
  // Desktop
}
```

---

## 🔧 Errores Comunes

### P: "Target of URI doesn't exist"
**R:** Falta crear el archivo. Verifica que:
```
lib/screens/carpeta/archivo.dart existe
```

### P: "The value of the field 'xxx' isn't used"
**R:** Variable declarada pero no usada. Opción:
```dart
// Opción 1: Usa la variable
print(variable);

// Opción 2: Prefija con _ (privada)
final _variable = value;

// Opción 3: Elimina si no la necesitas
```

### P: "Unused import"
**R:** Elimina imports que no uses.

### P: "No platform found for architecture arm64"
**R:** Problema con emulador. Solución:
```bash
flutter clean
flutter pub get
flutter run -v  # verbose para más detalles
```

### P: "Null is not a subtype"
**R:** Error de nulo. Asegúrate:
```dart
if (variable != null) {
  // Usar variable
}

// O usar null coalescing:
value ?? defaultValue
```

---

## 🚀 Producción

### P: ¿Cómo empaqueto para release?
**R:**
```bash
# Android
flutter build apk --release
# Salida: build/app/outputs/flutter-app.apk

# iOS
flutter build ios --release

# Web
flutter build web --release
# Salida: build/web/
```

### P: ¿Cómo subo a Google Play / App Store?
**R:** Requiere:
1. Certificados de desarrollo
2. Cuentas creadas
3. Metadata (descripción, screenshots)
4. Revisar documentación oficial

Esto está fuera del alcance del MVP.

### P: ¿Debo cambiar algo antes de producción?
**R:** Sí:
- [ ] Cambiar API endpoint (mock → real backend)
- [ ] Implementar autenticación real
- [ ] Bases de datos reales
- [ ] Validar seguridad
- [ ] Testing completo
- [ ] Privacidad y GDPR
- [ ] Manejo de errores robusto

---

## 💾 Datos

### P: ¿Dónde se guardan los datos?
**R:** En memoria (RAM). Se pierden al cerrar la app.
Para persistencia real:
```dart
// Opción 1: Firebase
firebase_core, cloud_firestore

// Opción 2: SQLite
sqflite, path_provider

// Opción 3: REST API + Backend
http, dio
```

### P: ¿Cómo agrego persistencia con Firebase?
**R:**
```bash
# Instalar
flutter pub add firebase_core cloud_firestore

# Configurar en main.dart
await Firebase.initializeApp();

# Usar en DataService
final db = FirebaseFirestore.instance;
await db.collection('reservations').add(reservation.toMap());
```

### P: ¿Cómo implemento base de datos SQL?
**R:**
```bash
# Instalar
flutter pub add sqflite path_provider

# Ver ejemplos en documentación oficial
# Este es más complejo, requiere migraciones
```

---

## 🤝 Contribuciones

### P: ¿Puedo modificar el código?
**R:** Claro. Este es un proyecto educativo. Recomendaciones:
1. Crea rama: `git checkout -b feature/nuevo-feature`
2. Implementa cambio
3. Prueba bien
4. Documenta en README
5. Commit: `git commit -m "feat: descripción"`

### P: ¿Encontré un bug, qué hago?
**R:**
1. Describe pasos para reproducir
2. Captura pantalla/error
3. Crea issue en GitHub (o documenta)
4. Propón solución si puedes

---

## 📞 Más Ayuda

### Recursos Oficiales
- Flutter: https://flutter.dev/docs
- Dart: https://dart.dev/guides
- Provider: https://pub.dev/packages/provider

### Documentación del Proyecto
- `README.md` - Descripción general
- `GUIA_DESARROLLO.md` - Guía detallada
- `RESUMEN_IMPLEMENTACION.md` - Qué se hizo

### Contacto
Para dudas específicas del proyecto, revisa:
1. Este archivo (FAQ)
2. GUIA_DESARROLLO.md
3. Código comentado
4. main.dart para estructura

---

## ✨ Últimos Tips

1. **Lee el código primero** - Está bien comentado
2. **Usa DevTools** - Herramienta poderosa para debug
3. **Prueba en real device** - Diferente que emulador
4. **Mantén git** - Haz commits frecuentes
5. **Documenta cambios** - Para futuro dev team

---

**Última actualización:** 30 de Noviembre 2025
**Versión:** 1.0 - MVP
**Estado:** Funcional y documentado

¡Feliz desarrollo! 🚀
