import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import '../services/streak_service.dart';

// Pantalla de inicio de la aplicación - REDISEÑADA
// Orden: Logo + Animación + Título + Mi Racha + Indicador + Botones
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // Variable para almacenar la racha actual
  int _streak = 0;
  // Variable para almacenar los datos de la semana
  List<bool> _weekData = [false, false, false, false, false, false, false];
  // Variable para almacenar las letras de los días
  List<String> _weekDays = ['L', 'M', 'M', 'J', 'V', 'S', 'D'];

  @override
  void initState() {
    super.initState();
    // Cargar los datos de racha al iniciar
    _loadStreakData();
  }

  // Cargar datos de racha desde SharedPreferences
  Future<void> _loadStreakData() async {
    // Obtener la racha actual
    final int streak = await StreakService.calculateStreak();
    // Obtener los datos de la semana
    final List<bool> weekData = await StreakService.getWeekData();
    // Obtener las letras de los días
    final List<String> weekDays = StreakService.getWeekDayLetters();

    // Actualizar el estado con los datos obtenidos
    if (mounted) {
      setState(() {
        _streak = streak;
        _weekData = weekData;
        _weekDays = weekDays;
      });
    }
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: RefreshIndicator(
        onRefresh: _loadStreakData,
        backgroundColor: Colors.green[700],
        color: Colors.white,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(height: 40),
                
                // 1. LOGO
                Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    color: Colors.green[100],
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.green[700]!.withValues(alpha: 0.3),
                        blurRadius: 10,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                  child: Icon(
                    Icons.restaurant_menu,
                    size: 50,
                    color: Colors.green[700],
                  ),
                ),
                const SizedBox(height: 20),

                // 2. Animación Lottie (fallback a icono si falta el asset)
                SizedBox(
                  width: 120,
                  height: 120,
                  child: Lottie.asset(
                    'assets/animations/workout.json',
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        decoration: BoxDecoration(
                          color: Colors.green[50],
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(
                          Icons.fitness_center,
                          size: 60,
                          color: Colors.green[700],
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 20),

                // 3. TÍTULO "Keto Tracker"
                Text(
                  'Keto Tracker',
                  style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                        color: Colors.green[700],
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Tu compañero de viaje keto',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.grey[600],
                      ),
                ),
                const SizedBox(height: 40),

                // 4. MI RACHA KETO CON INDICADOR SEMANAL
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Card(
                    elevation: 4,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        gradient: LinearGradient(
                          colors: [Colors.green[50]!, Colors.green[100]!],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                      ),
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        children: [
                          // Título de la sección con ícono de fuego
                          Text(
                            '🔥 Mi Racha Keto',
                            style: Theme.of(context)
                                .textTheme
                                .titleLarge
                                ?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.green[700],
                                ),
                          ),
                          const SizedBox(height: 20),
                          
                          // Indicador semanal con iconos mejorados
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: List.generate(
                              7,
                              (index) {
                                final bool hasActivity = _weekData[index];
                                final String dayLetter = _weekDays[index];

                                return Column(
                                  children: [
                                    Text(
                                      dayLetter,
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey[600],
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Container(
                                      width: 40,
                                      height: 40,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: hasActivity
                                            ? Colors.green[100]
                                            : Colors.red[50],
                                        border: Border.all(
                                          color: hasActivity
                                              ? Colors.green[400]!
                                              : Colors.red[200]!,
                                          width: 2,
                                        ),
                                      ),
                                      child: Center(
                                        child: Icon(
                                          hasActivity
                                              ? Icons.fitness_center
                                              : Icons.lunch_dining,
                                          color: hasActivity
                                              ? Colors.green[700]
                                              : Colors.red[400],
                                          size: 22,
                                        ),
                                      ),
                                    ),
                                  ],
                                );
                              },
                            ),
                          ),
                          const SizedBox(height: 20),
                          
                          // Racha actual
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.green[700],
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              'Racha actual: $_streak días',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 40),

                // 5. BOTONES DE NAVEGACIÓN (Ver Recetas | Mi Progreso | Rutinas)
                
                // Botón Ver Recetas
                SizedBox(
                  width: 250,
                  height: 50,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green[700],
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: () {
                      Navigator.pushNamed(context, '/recipes');
                    },
                    child: const Text(
                      'Ver Recetas',
                      style:
                          TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
                const SizedBox(height: 15),
                
                // Botón Mi Progreso
                SizedBox(
                  width: 250,
                  height: 50,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green[600],
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: () {
                      Navigator.pushNamed(context, '/progress');
                    },
                    child: const Text(
                      'Mi Progreso',
                      style:
                          TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
                const SizedBox(height: 15),
                
                // Botón Rutinas (NUEVO)
                SizedBox(
                  width: 250,
                  height: 50,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orange[600],
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: () {
                      Navigator.pushNamed(context, '/workout');
                    },
                    child: const Text(
                      'Rutinas',
                      style:
                          TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
      // Botón flotante para acceder a configuración
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.pushNamed(context, '/settings');
        },
        backgroundColor: Colors.green[700],
        child: const Icon(Icons.settings, color: Colors.white),
      ),
    );
  }
}

