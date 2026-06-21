import 'dart:convert';

// Modelo que representa un ejercicio individual en la rutina
class Workout {
  final String id;
  final String name;
  final String reps;
  bool isCompleted;

  Workout({
    required this.id,
    required this.name,
    required this.reps,
    this.isCompleted = false,
  });

  // Convertir el objeto a JSON (para guardar en SharedPreferences)
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'reps': reps,
      'isCompleted': isCompleted,
    };
  }

  // Crear objeto desde JSON (para recuperar de SharedPreferences)
  factory Workout.fromJson(Map<String, dynamic> json) {
    return Workout(
      id: json['id'] as String,
      name: json['name'] as String,
      reps: json['reps'] as String,
      isCompleted: json['isCompleted'] as bool? ?? false,
    );
  }

  // Convertir objeto a string JSON
  String toJsonString() {
    return jsonEncode(toJson());
  }

  // Crear objeto desde string JSON
  static Workout fromJsonString(String jsonString) {
    return Workout.fromJson(
      jsonDecode(jsonString) as Map<String, dynamic>,
    );
  }
}

// Modelo que representa una rutina diaria
class WorkoutDay {
  final String date; // Fecha en formato "dd/MM/yyyy"
  final List<Workout> workouts;

  WorkoutDay({
    required this.date,
    required this.workouts,
  });

  // Convertir el objeto a JSON (para guardar en SharedPreferences)
  Map<String, dynamic> toJson() {
    return {
      'date': date,
      'workouts': workouts.map((w) => w.toJson()).toList(),
    };
  }

  // Crear objeto desde JSON (para recuperar de SharedPreferences)
  factory WorkoutDay.fromJson(Map<String, dynamic> json) {
    return WorkoutDay(
      date: json['date'] as String,
      workouts: (json['workouts'] as List)
          .map((w) => Workout.fromJson(w as Map<String, dynamic>))
          .toList(),
    );
  }

  // Convertir objeto a string JSON
  String toJsonString() {
    return jsonEncode(toJson());
  }

  // Crear objeto desde string JSON
  static WorkoutDay fromJsonString(String jsonString) {
    return WorkoutDay.fromJson(
      jsonDecode(jsonString) as Map<String, dynamic>,
    );
  }

  // Obtener cantidad de ejercicios completados
  int getCompletedCount() {
    return workouts.where((w) => w.isCompleted).length;
  }

  // Verificar si todos los ejercicios están completados
  bool isCompleted() {
    return workouts.isNotEmpty &&
        workouts.every((w) => w.isCompleted);
  }

  // Obtener porcentaje de progreso
  double getProgress() {
    if (workouts.isEmpty) return 0;
    return getCompletedCount() / workouts.length;
  }
}
