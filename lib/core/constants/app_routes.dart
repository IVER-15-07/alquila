// lib/core/constants/app_routes.dart
class AppRoutes {
  AppRoutes._();

  // --- AUTENTICACIÓN ---
  static const String login = '/login';
  static const String register = '/register';

  // --- ROL EXPLORER (Shell Explorer) ---
  static const String home = '/home';
  static const String explore = '/explore';
  static const String favorites = '/favorites';
  static const String notifications = '/notifications';
  static const String profile = '/profile';

  // --- ROL AGENTE (Shell Agente) ---
  static const String agentProperties = '/agent/properties';
  static const String agentReports = '/agent/reports';
  static const String agentRequests = '/agent/requests';
  static const String agentNotifications = '/agent/notifications';
  static const String agentProfile = '/agent/profile';

  // --- RUTAS SECUNDARIAS (Pantalla completa, ocultan barra inferior) ---
  static const String propertyCreate = '/agent/properties/create';
  static const String propertyEdit = '/agent/properties/edit/:id';
  static const String propertyDetail = '/property/:id';
  static const String settings = '/settings';

  // Helpers
  static String propertyDetailPath(String id) => '/property/$id';
  static String propertyEditPath(String id) => '/agent/properties/edit/$id';
}