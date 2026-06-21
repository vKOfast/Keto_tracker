import 'package:flutter/material.dart';
import '../models/workout.dart';
import '../services/workout_service.dart';
import '../services/notification_service.dart';

// Pantalla para mostrar y completar las rutinas de ejercicios
class WorkoutScreen extends StatefulWidget {
  const WorkoutScreen({super.key});

  @override
  State<WorkoutScreen> createState() => _WorkoutScreenState();
}

class _WorkoutScreenState extends State<WorkoutScreen> {
  late WorkoutDay _workoutDay;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadTodayWorkout();
  }

  // Cargar la rutina del día actual
  Future<void> _loadTodayWorkout() async {
    try {
      final workoutDay = await WorkoutService.getTodayWorkout();
      if (mounted) {
        setState(() {
          _workoutDay = workoutDay;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al cargar rutina: $e')),
        );
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  // Cambiar estado de un ejercicio (completado/incompleto)
  Future<void> _toggleWorkoutCompletion(String workoutId) async {
    try {
      await WorkoutService.toggleWorkoutCompletion(
        _workoutDay,
        workoutId,
      );
      if (mounted) {
        setState(() {
          _workoutDay = _workoutDay;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al actualizar ejercicio: $e')),
        );
      }
    }
  }

  // Completar toda la rutina
  Future<void> _completeWorkout() async {
    try {
      // Marcar todos los ejercicios como completados
      for (var workout in _workoutDay.workouts) {
        if (!workout.isCompleted) {
          workout.isCompleted = true;
        }
      }

      // Guardar los cambios
      await WorkoutService.completeWorkoutDay(_workoutDay);

      // Registrar actividad para el sistema de notificaciones
      await NotificationService.recordActivity();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('¡Rutina completada! 🎉'),
            duration: Duration(seconds: 2),
          ),
        );

        // Esperar un poco y volver
        await Future.delayed(const Duration(seconds: 2));
        if (mounted) {
          Navigator.pop(context);
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al completar rutina: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mis Rutinas'),
        backgroundColor: Colors.green[700],
        centerTitle: true,
        elevation: 0,
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : SingleChildScrollView(
              child: Column(
                children: [
                  // Encabezado con fecha y progreso
                  Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Colors.green[700]!, Colors.green[600]!],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Fecha
                        Text(
                          'Hoy - ${_workoutDay.date}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 10),

                        // Título "Mi Rutina"
                        const Text(
                          'Mi Rutina',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 15),

                        // Progreso: X/Y completados
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              '${_workoutDay.getCompletedCount()} / ${_workoutDay.workouts.length} completados',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            // Porcentaje
                            Text(
                              '${(_workoutDay.getProgress() * 100).toStringAsFixed(0)}%',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),

                        // Barra de progreso
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: LinearProgressIndicator(
                            value: _workoutDay.getProgress(),
                            minHeight: 8,
                            backgroundColor: Colors.white30,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              Colors.yellow[600]!,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Lista de ejercicios
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: _workoutDay.workouts.map((workout) {
                        return _buildWorkoutItem(workout);
                      }).toList(),
                    ),
                  ),

                  // Botón para completar rutina (si no está completa)
                  if (!_workoutDay.isCompleted())
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          onPressed: _completeWorkout,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green[700],
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          child: const Text(
                            'Completar Rutina',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),

                  // Mensaje de rutina completada
                  if (_workoutDay.isCompleted())
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.green[100],
                          border: Border.all(color: Colors.green[700]!, width: 2),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            Icon(Icons.check_circle, color: Colors.green[700], size: 28),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    '¡Rutina completada!',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                    ),
                                  ),
                                  Text(
                                    'Excelente trabajo hoy',
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: Colors.grey[700],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                  const SizedBox(height: 20),
                ],
              ),
            ),
    );
  }

  // Widget para cada ejercicio
  Widget _buildWorkoutItem(Workout workout) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: ListTile(
        leading: Checkbox(
          value: workout.isCompleted,
          onChanged: (_) {
            _toggleWorkoutCompletion(workout.id);
          },
          activeColor: Colors.green[700],
        ),
        title: Text(
          workout.name,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            decoration: workout.isCompleted
                ? TextDecoration.lineThrough
                : TextDecoration.none,
            color: workout.isCompleted ? Colors.grey : Colors.black,
          ),
        ),
        trailing: Text(
          workout.reps,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: Colors.green[700],
            decoration: workout.isCompleted
                ? TextDecoration.lineThrough
                : TextDecoration.none,
          ),
        ),
        onTap: () {
          _toggleWorkoutCompletion(workout.id);
        },
      ),
    );
  }
}
