import 'package:flutter/material.dart';
import 'screens/home_screen.dart';
import 'screens/recipes_screen.dart';
import 'screens/recipe_detail_screen.dart';
import 'screens/progress_screen.dart';
import 'screens/workout_screen.dart';
import 'screens/settings_screen.dart';
import 'models/recipe.dart';
import 'services/notification_service.dart';

void main() async {
  // Asegurar que los plugins de Flutter se inicialicen
  WidgetsFlutterBinding.ensureInitialized();
  
  // Inicializar el servicio de notificaciones
  await NotificationService.initialize();
  
  runApp(const MyApp());
}

// Widget raíz de la aplicación
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Keto Tracker',
      theme: ThemeData(
        // Tema con colores verde y blanco
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.green,
          brightness: Brightness.light,
        ),
        useMaterial3: true,
      ),
      // Pantalla inicial
      home: const HomeScreen(),
      // Configurar rutas para navegar entre pantallas
      routes: {
        '/home': (context) => const HomeScreen(),
        '/recipes': (context) => const RecipesScreen(),
        '/progress': (context) => const ProgressScreen(),
        '/workout': (context) => const WorkoutScreen(),
        '/settings': (context) => const SettingsScreen(),
      },
      // Manejar rutas con argumentos (para RecipeDetailScreen)
      onGenerateRoute: (settings) {
        if (settings.name == '/recipe-detail') {
          // Obtener la receta pasada como argumento
          final recipe = settings.arguments as Recipe;
          return MaterialPageRoute(
            builder: (context) => RecipeDetailScreen(recipe: recipe),
          );
        }
        return null;
      },
    );
  }
}
