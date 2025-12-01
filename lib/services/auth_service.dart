import 'package:shared_preferences/shared_preferences.dart';
import '../models/models.dart';

/// Servicio de autenticación (simulado sin backend)
class AuthService {
  static final AuthService _instance = AuthService._internal();
  late SharedPreferences _prefs;
  User? _currentUser;

  AuthService._internal();

  factory AuthService() {
    return _instance;
  }

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    _loadCurrentUser();
  }

  User? get currentUser => _currentUser;

  /// Login simulado
  Future<bool> login({
    required String email,
    required String password,
  }) async {
    // En una app real, validarías contra un backend
    // Por ahora, creamos un usuario simulado basado en el email
    try {
      UserRole role = UserRole.customer;
      if (email.contains('admin')) role = UserRole.adminLocal;
      if (email.contains('staff')) role = UserRole.staff;
      if (email.contains('manager')) role = UserRole.manager;

      _currentUser = User(
        name: email.split('@')[0],
        email: email,
        phone: '+34600000000',
        role: role,
      );

      await _saveCurrentUser();
      return true;
    } catch (e) {
      return false;
    }
  }

  /// Logout
  Future<void> logout() async {
    _currentUser = null;
    await _prefs.remove('currentUser');
  }

  /// Guardar usuario actual
  Future<void> _saveCurrentUser() async {
    if (_currentUser != null) {
      await _prefs.setString('currentUser', _userToJson(_currentUser!));
    }
  }

  /// Cargar usuario guardado
  void _loadCurrentUser() {
    final userJson = _prefs.getString('currentUser');
    if (userJson != null) {
      _currentUser = _userFromJson(userJson);
    }
  }

  /// Helper: convertir User a JSON string
  String _userToJson(User user) {
    return user.id +
        '|' +
        user.name +
        '|' +
        user.email +
        '|' +
        user.phone +
        '|' +
        user.role.toString();
  }

  /// Helper: convertir JSON string a User
  User _userFromJson(String json) {
    final parts = json.split('|');
    return User(
      id: parts[0],
      name: parts[1],
      email: parts[2],
      phone: parts[3],
      role: UserRole.values
          .firstWhere((e) => e.toString() == parts[4]),
    );
  }

  /// Check si hay usuario autenticado
  bool get isAuthenticated => _currentUser != null;
}
