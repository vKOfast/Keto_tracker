import 'dart:async';
import 'dart:math';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import '../models/notification_message.dart';
import 'streak_service.dart';

// Servicio de notificaciones "Tipo Duolingo" para Keto Tracker
class NotificationService {
  static final FlutterLocalNotificationsPlugin _notificationsPlugin =
      FlutterLocalNotificationsPlugin();

  static Timer? _demoTimer;
  static bool _isInitialized = false;

  // Claves para SharedPreferences
  static const String _keyDemoMode = 'demo_mode_enabled';
  static const String _keyLastActivity = 'last_activity_date';
  static const String _keyLastMessage = 'last_notification_message';

  // Inicialización del servicio
  static Future<void> initialize() async {
    if (_isInitialized) return;

    // Inicializar zonas horarias para programación
    tz.initializeTimeZones();

    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const InitializationSettings initializationSettings = InitializationSettings(
      android: initializationSettingsAndroid,
    );

    await _notificationsPlugin.initialize(initializationSettings);

    final AndroidFlutterLocalNotificationsPlugin? androidPlugin =
        _notificationsPlugin.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
    await androidPlugin?.requestNotificationsPermission();

    _isInitialized = true;

    // Verificar si debemos reanudar el modo demo
    final prefs = await SharedPreferences.getInstance();
    final bool isDemo = prefs.getBool(_keyDemoMode) ?? false;
    if (isDemo) {
      _startDemoTimer();
    }

    // Programar recordatorio diario
    await scheduleDailyReminder();
  }

  // Registrar actividad (Peso, Foto o Rutina)
  // Llama a esto cada vez que el usuario haga algo importante
  static Future<void> recordActivity() async {
    final prefs = await SharedPreferences.getInstance();
    final now = DateTime.now();
    // Guardar marca de hoy: DD/MM/YYYY
    final String today = '${now.day}/${now.month}/${now.year}';
    await prefs.setString(_keyLastActivity, today);

    // Si hubo actividad, cancelamos todas las notificaciones pendientes de hoy
    await _notificationsPlugin.cancelAll();
    
    // Si el modo demo estaba activo, lo respetamos pero no enviará nada hoy
    // debido a la validación en showInstantNotification
  }

  // Verificar si el usuario ya realizó actividad hoy
  static Future<bool> hasActivityToday() async {
    final prefs = await SharedPreferences.getInstance();
    final lastActivity = prefs.getString(_keyLastActivity);
    final now = DateTime.now();
    final today = '${now.day}/${now.month}/${now.year}';
    return lastActivity == today;
  }

  // Mostrar notificación inmediata (Usada por Demo Mode y lógica de insistencia)
  static Future<void> showInstantNotification() async {
    // Si ya hizo algo hoy, NO molestar
    if (await hasActivityToday()) return;

    final prefs = await SharedPreferences.getInstance();
    final int streak = await StreakService.calculateStreak();
    final String? lastMsg = prefs.getString(_keyLastMessage);

    // Seleccionar mensaje aleatorio según racha y evitar repetición
    String message = _getSmartMessage(streak, lastMsg);
    await prefs.setString(_keyLastMessage, message);

    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
      'keto_tracker_channel',
      'Recordatorios Keto',
      importance: Importance.max,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
    );

    await _notificationsPlugin.show(
      Random().nextInt(100000), // ID aleatorio
      'Keto Tracker 💪',
      message,
      const NotificationDetails(android: androidDetails),
    );
  }

  // Lógica de selección de mensaje (Duolingo Style)
  static String _getSmartMessage(int streak, String? lastMsg) {
    List<String> pool = [];

    // Categorizar mensajes
    if (streak == 0) {
      pool.addAll(NotificationMessage.streakBroken);
    } else if (streak >= 7) {
      pool.addAll(NotificationMessage.streakEpic);
    } else if (streak >= 3) {
      pool.addAll(NotificationMessage.streakGreat);
    }
    
    // Siempre incluir los generales para variedad
    pool.addAll(NotificationMessage.allMessages);

    // Eliminar el último mensaje si está en el pool para no repetir
    if (lastMsg != null && pool.length > 1) {
      pool.remove(lastMsg);
    }

    // Retornar uno aleatorio
    return pool[Random().nextInt(pool.length)];
  }

  // Programar el recordatorio diario estándar
  static Future<void> scheduleDailyReminder() async {
    // Cancelar si ya hay actividad hoy
    if (await hasActivityToday()) return;

    await _notificationsPlugin.zonedSchedule(
      999, // ID fijo para el recordatorio diario
      'Keto Tracker',
      'Tu racha te necesita. ¡No olvides registrar tu progreso!',
      _nextInstanceOfTime(20, 0), // 8:00 PM
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'daily_reminder_channel',
          'Recordatorio Diario',
          importance: Importance.low,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  static tz.TZDateTime _nextInstanceOfTime(int hour, int minute) {
    final tz.TZDateTime now = tz.TZDateTime.now(tz.local);
    tz.TZDateTime scheduledDate =
        tz.TZDateTime(tz.local, now.year, now.month, now.day, hour, minute);
    if (scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }
    return scheduledDate;
  }

  // --- LÓGICA MODO DEMO ---

  static Future<void> setDemoMode(bool enabled) async {
    await toggleDemoMode(enabled);
  }

  static Future<void> toggleDemoMode(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyDemoMode, enabled);

    if (enabled) {
      _startDemoTimer();
    } else {
      _demoTimer?.cancel();
      _demoTimer = null;
    }
  }

  static void _startDemoTimer() {
    _demoTimer?.cancel();
    // Cada 3 minutos como pidió el usuario
    _demoTimer = Timer.periodic(const Duration(minutes: 3), (timer) {
      showInstantNotification();
    });
    // Disparar la primera inmediatamente para demo
    showInstantNotification();
  }

  static Future<bool> isDemoModeEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyDemoMode) ?? false;
  }
}
