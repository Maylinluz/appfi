import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
// ▼ ESTO ES NUEVO: Necesario para que no falle el formato de fechas ▼
import 'package:intl/date_symbol_data_local.dart'; 

import 'services/auth_service.dart';
import 'services/data_service.dart';
import 'screens/auth/login_screen.dart';
import 'screens/customer/customer_home_screen.dart';
import 'screens/admin/admin_home_screen.dart';
import 'screens/staff/staff_home_screen.dart';
import 'screens/manager/manager_home_screen.dart';
import 'models/models.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // ▼ ESTO ES NUEVO: Inicializa los formatos de fecha antes de arrancar ▼
  await initializeDateFormatting(); 
  
  // Inicializar servicios
  final authService = AuthService();
  await authService.init();
  
  final dataService = DataService();
  await dataService.init();
  
  runApp(
    MultiProvider(
      providers: [
        Provider<AuthService>(create: (_) => authService),
        Provider<DataService>(create: (_) => dataService),
      ],
      child: const MainApp(),
    ),
  );
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'FiestaKids - Alquiler de Locales',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.purple),
        useMaterial3: true,
      ),
      // Usamos solo 'home' y quitamos 'routes' para evitar conflictos
      home: const RootScreen(),
    );
  }
}

/// Pantalla raíz que decide qué mostrar basándose en el usuario autenticado
class RootScreen extends StatefulWidget {
  const RootScreen({super.key});

  @override
  State<RootScreen> createState() => _RootScreenState();
}

class _RootScreenState extends State<RootScreen> {
  @override
  Widget build(BuildContext context) {
    // Escuchamos el servicio de autenticación
    final authService = context.read<AuthService>();
    
    if (!authService.isAuthenticated) {
      return const LoginScreen();
    }

    // Navegar según el rol del usuario
    final userRole = authService.currentUser!.role;
    
    return switch (userRole) {
      UserRole.customer => const CustomerHomeScreen(),
      UserRole.adminLocal => const AdminHomeScreen(),
      UserRole.staff => const StaffHomeScreen(),
      UserRole.manager => const ManagerHomeScreen(),
    };
  }
}