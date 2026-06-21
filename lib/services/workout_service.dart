import 'package:shared_preferences/shared_preferences.dart';
import '../models/workout.dart';

// Servicio para manejar las rutinas de ejercicios
class WorkoutService {
  // Obtener lista inicial de ejercicios predeterminados
  static List<Workout> getDefaultWorkouts() {
    return [
      Workout(id: '1', name: 'Flexiones', reps: 'x15'),
      Workout(id: '2', name: 'Sentadillas', reps: 'x20'),
      Workout(id: '3', name: 'Abdominales', reps: 'x25'),
      Workout(id: '4', name: 'Plancha', reps: '30 segundos'),
    ];
  }

  // Obtener la rutina del día actual o crear una nueva
  static Future<WorkoutDay> getTodayWorkout() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final String today = _getTodayDateString();

      // Obtener lista de rutinas guardadas
      final List<String>? savedWorkoutDays =
          prefs.getStringList('workout_days');

      if (savedWorkoutDays != null && savedWorkoutDays.isNotEmpty) {
        // Buscar la rutina de hoy
        for (String dayJson in savedWorkoutDays) {
          final WorkoutDay day = WorkoutDay.fromJsonString(dayJson);
          if (day.date == today) {
            return day;
          }
        }
      }

      // Si no existe, crear una nueva con ejercicios por defecto
      final WorkoutDay newDay = WorkoutDay(
        date: today,
        workouts: getDefaultWorkouts(),
      );

      // Guardar la nueva rutina
      await saveWorkoutDay(newDay);
      return newDay;
    } catch (e) {
      // En caso de error, retornar rutina por defecto
      return WorkoutDay(
        date: _getTodayDateString(),
        workouts: getDefaultWorkouts(),
      );
    }
  }

  // Guardar una rutina del día
  static Future<void> saveWorkoutDay(WorkoutDay workoutDay) async {
    try {
      final prefs = await SharedPreferences.getInstance();

      // Obtener lista de rutinas existentes
      final List<String>? savedWorkoutDays =
          prefs.getStringList('workout_days');
      List<String> workoutDays = savedWorkoutDays ?? [];

      // Eliminar rutina del mismo día si existe
      workoutDays.removeWhere((dayJson) {
        final day = WorkoutDay.fromJsonString(dayJson);
        return day.date == workoutDay.date;
      });

      // Agregar la nueva rutina
      workoutDays.add(workoutDay.toJsonString());

      // Guardar la lista actualizada
      await prefs.setStringList('workout_days', workoutDays);
    } catch (e) {
      throw Exception('Error al guardar rutina: $e');
    }
  }

  // Actualizar estado de un ejercicio
  static Future<void> toggleWorkoutCompletion(
    WorkoutDay workoutDay,
    String workoutId,
  ) async {
    try {
      // Encontrar el ejercicio y cambiar su estado
      final workout = workoutDay.workouts
          .firstWhere((w) => w.id == workoutId);
      workout.isCompleted = !workout.isCompleted;

      // Guardar los cambios
      await saveWorkoutDay(workoutDay);
    } catch (e) {
      throw Exception('Error al actualizar ejercicio: $e');
    }
  }

  // Verificar si la rutina de hoy está completada
  static Future<bool> isTodayWorkoutCompleted() async {
    try {
      final workoutDay = await getTodayWorkout();
      return workoutDay.isCompleted();
    } catch (e) {
      return false;
    }
  }

  // Marcar la rutina completa
  static Future<void> completeWorkoutDay(WorkoutDay workoutDay) async {
    try {
      // Marcar todos los ejercicios como completados
      for (var workout in workoutDay.workouts) {
        workout.isCompleted = true;
      }

      // Guardar los cambios
      await saveWorkoutDay(workoutDay);

      // También guardar que hoy hay rutina completada (para racha)
      final prefs = await SharedPreferences.getInstance();
      final String today = _getTodayDateString();
      final String key = 'workout_completed_$today';
      await prefs.setBool(key, true);
    } catch (e) {
      throw Exception('Error al completar rutina: $e');
    }
  }

  // Obtener string de fecha formateado "dd/MM/yyyy"
  static String _getTodayDateString() {
    final DateTime today = DateTime.now();
    return '${today.day}/${today.month}/${today.year}';
  }

  // Obtener la fecha de un día específico
  static String getDateString(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}
