import 'package:http/http.dart' as http;
import 'dart:convert';
import '../models/recipe.dart';

// Servicio para conectar con la API TheMealDB
class ApiService {
  // URL base de la API
  static const String baseUrl =
      'https://www.themealdb.com/api/json/v1/1/search.php';

  // Método para buscar recetas por nombre
  // Retorna una lista de recetas
  static Future<List<Recipe>> searchRecipes(String query) async {
    try {
      // Construir la URL con el parámetro de búsqueda
      final String url = '$baseUrl?s=$query';

      // Realizar la petición HTTP GET
      final response = await http.get(Uri.parse(url));

      // Verificar si la respuesta fue exitosa
      if (response.statusCode == 200) {
        // Decodificar el JSON de la respuesta
        final Map<String, dynamic> data = jsonDecode(response.body);

        // Si no hay resultados, retornar lista vacía
        if (data['meals'] == null) {
          return [];
        }

        // Convertir cada receta del JSON a un objeto Recipe
        List<Recipe> recipes = (data['meals'] as List)
            .map((meal) => Recipe.fromJson(meal))
            .toList();

        return recipes;
      } else {
        // Si la respuesta no es exitosa, lanzar excepción
        throw Exception('Error al cargar recetas');
      }
    } catch (e) {
      // Capturar errores y mostrarlos
      throw Exception('Error: $e');
    }
  }

  // Método para obtener receta aleatoria (útil para futuro)
  static Future<Recipe?> getRandomRecipe() async {
    try {
      final String url = 'https://www.themealdb.com/api/json/v1/1/random.php';
      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        if (data['meals'] != null && data['meals'].isNotEmpty) {
          return Recipe.fromJson(data['meals'][0]);
        }
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
    return null;
  }
}
