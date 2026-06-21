import 'package:shared_preferences/shared_preferences.dart';
import '../models/progress_record.dart';

// Servicio para calcular la racha de registros de progreso
// NUEVA LÓGICA: Un día está completado si el usuario hace AL MENOS UNA acción:
// - Registra peso
// - Guarda fotografía
// - Completa rutina
class StreakService {
  // Verificar si un día tiene registro (peso, foto o rutina)
  static Future<bool> hasDayActivity(DateTime date) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final String formattedDate =
          '${date.day}/${date.month}/${date.year}';

      // Verificar si hay registro de peso
      final List<String>? savedRecords =
          prefs.getStringList('progress_records');
      if (savedRecords != null && savedRecords.isNotEmpty) {
        final records = savedRecords
            .map((record) => ProgressRecord.fromJsonString(record))
            .toList();
        final hasWeightRecord =
            records.any((record) => record.date == formattedDate);
        if (hasWeightRecord) return true;
      }

      // Verificar si hay rutina completada
      final String workoutKey = 'workout_completed_$formattedDate';
      final bool hasWorkout = prefs.getBool(workoutKey) ?? false;
      if (hasWorkout) return true;

      // Verificar si hay foto guardada
      final String photoKey = 'photo_saved_$formattedDate';
      final bool hasPhoto = prefs.getBool(photoKey) ?? false;
      if (hasPhoto) return true;

      return false;
    } catch (e) {
      return false;
    }
  }

  // Obtener la racha actual del usuario (NUEVA LÓGICA)
  static Future<int> calculateStreak() async {
    try {
      final DateTime today = DateTime.now();
      int streak = 0;

      // Iterar hacia atrás desde hoy
      for (int i = 0; i < 365; i++) {
        // Restar i días a la fecha de hoy
        final DateTime targetDate =
            today.subtract(Duration(days: i));

        // Verificar si el día tiene alguna actividad
        final bool hasActivity = await hasDayActivity(targetDate);

        // Si el día tiene actividad, incrementar racha
        if (hasActivity) {
          streak++;
        } else {
          // Si no tiene actividad, la racha se rompe
          break;
        }
      }

      return streak;
    } catch (e) {
      // En caso de error, retornar 0
      return 0;
    }
  }

  // Obtener los datos visuales de la semana actual (NUEVA LÓGICA)
  // Retorna lista de bool: true = hay actividad, false = sin actividad
  static Future<List<bool>> getWeekData() async {
    try {
      final DateTime today = DateTime.now();
      final List<bool> weekData = [];

      // Iterar los últimos 7 días (desde 6 días atrás hasta hoy)
      for (int i = 6; i >= 0; i--) {
        // Restar i días a la fecha de hoy
        final DateTime targetDate = today.subtract(Duration(days: i));

        // Verificar si el día tiene actividad
        final bool hasActivity = await hasDayActivity(targetDate);
        weekData.add(hasActivity);
      }

      return weekData;
    } catch (e) {
      // En caso de error, retornar semana vacía
      return [false, false, false, false, false, false, false];
    }
  }

  // Obtener los nombres de los días de la semana actual
  static List<String> getWeekDayLetters() {
    final DateTime today = DateTime.now();

    // Lista de letras de los días
    const List<String> dayLetters = ['L', 'M', 'M', 'J', 'V', 'S', 'D'];
    final List<String> result = [];

    // Iterar los últimos 7 días (desde 6 días atrás hasta hoy)
    for (int i = 6; i >= 0; i--) {
      // Restar i días a la fecha de hoy
      final DateTime targetDate = today.subtract(Duration(days: i));
      // Obtener el día de la semana (0=Lunes, 6=Domingo)
      final int dayOfWeek = targetDate.weekday - 1;
      // Agregar la letra del día
      result.add(dayLetters[dayOfWeek]);
    }

    return result;
  }
}
