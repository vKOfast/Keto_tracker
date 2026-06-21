import 'package:shared_preferences/shared_preferences.dart';
import 'notification_service.dart';

// Servicio auxiliar para gestionar el modo demo
// Proporciona métodos simples para activar/desactivar el modo demo
class DemoModeService {
  // Clave para guardar el estado del modo demo en SharedPreferences
  static const String _demoModeKey = 'demo_mode_enabled';

  // Activar el modo demo (notificaciones cada 3 minutos)
  static Future<void> enableDemoMode() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_demoModeKey, true);

      // Notificar al servicio de notificaciones
      await NotificationService.setDemoMode(true);
    } catch (e) {
      // Error silencioso
    }
  }

  // Desactivar el modo demo (notificaciones normales)
  static Future<void> disableDemoMode() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_demoModeKey, false);

      // Notificar al servicio de notificaciones
      await NotificationService.setDemoMode(false);
    } catch (e) {
      // Error silencioso
    }
  }

  // Verificar si el modo demo está activado
  static Future<bool> isDemoModeEnabled() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getBool(_demoModeKey) ?? false;
    } catch (e) {
      return false;
    }
  }

  // Alternar el modo demo
  static Future<bool> toggleDemoMode() async {
    try {
      final bool isEnabled = await isDemoModeEnabled();
      if (isEnabled) {
        await disableDemoMode();
        return false;
      } else {
        await enableDemoMode();
        return true;
      }
    } catch (e) {
      return false;
    }
  }

  // Obtener descripción del intervalo de notificaciones
  static Future<String> getNotificationInterval() async {
    try {
      final bool isDemo = await isDemoModeEnabled();
      if (isDemo) {
        return 'Cada 3 minutos';
      } else {
        return 'Diariamente a las 8am, 1pm y 6pm';
      }
    } catch (e) {
      return 'No definido';
    }
  }
}
