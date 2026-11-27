// lib/core/constants/app_routes.dart
class AppRoutes {
  AppRoutes._();

  // Rutas principales (Shell con barra inferior)
  static const String properties = '/properties';
  static const String reports = '/reports';
  static const String requests = '/requests';
  static const String notifications = '/notifications';
  static const String profile = '/profile';

  // Rutas secundarias (Pantalla completa, ocultan barra inferior)
  static const String propertyCreate = '/properties/create';
  static const String propertyEdit = '/properties/edit/:id';
  static const String propertyDetail = '/properties/:id';
  static const String settings = '/settings';

  // Helpers para navegación con parámetros
  static String propertyDetailPath(String id) => '/properties/$id';
  static String propertyEditPath(String id) => '/properties/edit/$id';
}