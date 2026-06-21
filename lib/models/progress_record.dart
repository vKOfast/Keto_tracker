import 'dart:convert';

// Modelo simple para almacenar un registro de progreso
// Contiene: fecha, peso y ruta de la foto
class ProgressRecord {
  final String date; // Fecha en formato "dd/MM/yyyy"
  final double weight; // Peso en kilogramos
  final String imagePath; // Ruta absoluta de la foto guardada

  // Constructor del modelo
  ProgressRecord({
    required this.date,
    required this.weight,
    required this.imagePath,
  });

  // Convertir el objeto a JSON (para guardar en SharedPreferences)
  Map<String, dynamic> toJson() {
    return {
      'date': date,
      'weight': weight,
      'imagePath': imagePath,
    };
  }

  // Crear objeto desde JSON (para recuperar de SharedPreferences)
  factory ProgressRecord.fromJson(Map<String, dynamic> json) {
    return ProgressRecord(
      date: json['date'] as String,
      weight: (json['weight'] as num).toDouble(),
      imagePath: json['imagePath'] as String,
    );
  }

  // Convertir objeto a string JSON
  String toJsonString() {
    return jsonEncode(toJson());
  }

  // Crear objeto desde string JSON
  static ProgressRecord fromJsonString(String jsonString) {
    return ProgressRecord.fromJson(
      jsonDecode(jsonString) as Map<String, dynamic>,
    );
  }
}
