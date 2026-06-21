import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';
import '../models/progress_record.dart';
import '../services/notification_service.dart';

// Pantalla para registrar peso y visualizar progreso
class ProgressScreen extends StatefulWidget {
  const ProgressScreen({super.key});

  @override
  State<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends State<ProgressScreen> {
  // Controlador del campo de peso
  late TextEditingController _weightController;
  // Imagen seleccionada
  XFile? _selectedImage;
  // Lista de registros de progreso
  List<ProgressRecord> _progressRecords = [];

  @override
  void initState() {
    super.initState();
    _weightController = TextEditingController();
    // Cargar el historial de registros al iniciar
    _loadProgressHistory();
  }

  @override
  void dispose() {
    // Limpiar recursos
    _weightController.dispose();
    super.dispose();
  }

  // Cargar historial de registros desde SharedPreferences
  Future<void> _loadProgressHistory() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      // Obtener lista de registros guardados como strings
      final List<String>? savedRecords =
          prefs.getStringList('progress_records');

      if (savedRecords != null && mounted) {
        setState(() {
          // Convertir cada string JSON a objeto ProgressRecord
          _progressRecords = savedRecords
              .map((record) => ProgressRecord.fromJsonString(record))
              .toList();
        });
      }
    } catch (e) {
      // Mostrar error si ocurre
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al cargar historial: $e')),
        );
      }
    }
  }

  // Guardar registro con peso e imagen
  Future<void> _saveProgressRecord(String weight) async {
    // Validar que el peso no esté vacío
    if (weight.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Por favor ingresa un peso')),
        );
      }
      return;
    }

    // Validar que se haya tomado foto
    if (_selectedImage == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Por favor toma una foto')),
        );
      }
      return;
    }

    try {
      // Convertir peso a double
      final double weightValue = double.parse(weight);

      // Obtener la carpeta permanente de la app
      final Directory appDir = await getApplicationDocumentsDirectory();
      // Crear carpeta para guardar las fotos de progreso
      final Directory progressFolder =
          Directory('${appDir.path}/progress_photos');
      // Crear la carpeta si no existe
      if (!progressFolder.existsSync()) {
        progressFolder.createSync(recursive: true);
      }

      // Crear nombre único para la foto usando timestamp
      final String timestamp = DateTime.now().millisecondsSinceEpoch.toString();
      final String fileName = 'progress_$timestamp.jpg';
      final String permanentPath = '${progressFolder.path}/$fileName';

      // Copiar la foto temporalmente tomada a la carpeta permanente
      final File originalFile = File(_selectedImage!.path);
      await originalFile.copy(permanentPath);

      // Obtener fecha actual formateada
      final DateTime now = DateTime.now();
      final String formattedDate =
          '${now.day}/${now.month}/${now.year}';

      // Crear nuevo registro de progreso
      final ProgressRecord newRecord = ProgressRecord(
        date: formattedDate,
        weight: weightValue,
        imagePath: permanentPath,
      );

      // Agregar el nuevo registro al principio de la lista
      _progressRecords.insert(0, newRecord);

      // Guardar registros en SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      // Convertir todos los registros a strings JSON
      final List<String> jsonRecords =
          _progressRecords.map((record) => record.toJsonString()).toList();
      // Guardar en SharedPreferences
      await prefs.setStringList('progress_records', jsonRecords);

      // Guardar flag de que hay foto guardada hoy (para la racha)
      final String photoKey = 'photo_saved_$formattedDate';
      await prefs.setBool(photoKey, true);

      // Registrar actividad para el sistema de notificaciones
      await NotificationService.recordActivity();

      // Limpiar campos
      _weightController.clear();
      _selectedImage = null;

      // Mostrar mensaje de éxito
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Registro guardado exitosamente')),
        );
        setState(() {});
      }
    } catch (e) {
      // Mostrar error si ocurre
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al guardar: $e')),
        );
      }
    }
  }

  // Tomar foto usando la cámara
  Future<void> _takePicture() async {
    try {
      final ImagePicker picker = ImagePicker();
      // Tomar foto con la cámara
      final XFile? photo = await picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 80,
      );

      if (photo != null && mounted) {
        setState(() {
          _selectedImage = photo;
        });

        // Mostrar confirmación
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Foto tomada')),
          );
        }
      }
    } catch (e) {
      // Mostrar error si no se puede acceder a la cámara
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al tomar foto: $e')),
        );
      }
    }
  }

  // Mostrar diálogo con imagen ampliada
  void _showImageDialog(String imagePath) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Imagen ampliada
            Image.file(
              File(imagePath),
              fit: BoxFit.contain,
            ),
            const SizedBox(height: 16),
            // Botón cerrar
            Padding(
              padding: const EdgeInsets.all(16),
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green[700],
                  foregroundColor: Colors.white,
                ),
                onPressed: () {
                  Navigator.pop(context);
                },
                child: const Text('Cerrar'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Eliminar un registro de progreso
  Future<void> _deleteRecord(int index) async {
    try {
      // Obtener la ruta de la imagen
      final String imagePath = _progressRecords[index].imagePath;

      // Eliminar el archivo de imagen del dispositivo
      final File imageFile = File(imagePath);
      if (imageFile.existsSync()) {
        imageFile.deleteSync();
      }

      // Eliminar el registro de la lista
      _progressRecords.removeAt(index);

      // Guardar cambios en SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      final List<String> jsonRecords =
          _progressRecords.map((record) => record.toJsonString()).toList();
      await prefs.setStringList('progress_records', jsonRecords);

      if (mounted) {
        setState(() {});

        // Mostrar confirmación
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Registro eliminado')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al eliminar: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mi Progreso'),
        backgroundColor: Colors.green[700],
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Sección de entrada de peso
              Text(
                'Registrar Peso',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Colors.green[700],
                    ),
              ),
              const SizedBox(height: 16),
              // Campo de entrada de peso
              TextField(
                controller: _weightController,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(
                  hintText: 'Ej: 75.5',
                  labelText: 'Peso (kg)',
                  prefixIcon: const Icon(Icons.fitness_center),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              // Botón para tomar foto
              SizedBox(
                width: double.infinity,
                height: 45,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange[600],
                    foregroundColor: Colors.white,
                  ),
                  onPressed: _takePicture,
                  icon: const Icon(Icons.camera_alt),
                  label: const Text('Tomar Foto del Progreso'),
                ),
              ),
              const SizedBox(height: 12),
              // Mostrar imagen si fue tomada
              if (_selectedImage != null)
                Column(
                  children: [
                    Container(
                      width: double.infinity,
                      height: 200,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.green[700]!),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.file(
                          File(_selectedImage!.path),
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                ),
              // Botón para guardar
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green[700],
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () {
                    _saveProgressRecord(_weightController.text);
                  },
                  child: const Text(
                    'Guardar',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              const SizedBox(height: 40),
              // Sección de historial
              Text(
                'Historial de Progreso',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Colors.green[700],
                    ),
              ),
              const SizedBox(height: 12),
              // Mostrar historial o mensaje vacío
              if (_progressRecords.isEmpty)
                Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 32),
                    child: Text(
                      'No hay registros aún',
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontSize: 16,
                      ),
                    ),
                  ),
                )
              else
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: _progressRecords.length,
                  itemBuilder: (context, index) {
                    final record = _progressRecords[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Row(
                          children: [
                            // Miniatura de la foto
                            GestureDetector(
                              onTap: () {
                                // Mostrar imagen ampliada al tocar
                                _showImageDialog(record.imagePath);
                              },
                              child: Container(
                                width: 80,
                                height: 80,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: Colors.green[700]!,
                                    width: 2,
                                  ),
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: Image.file(
                                    File(record.imagePath),
                                    fit: BoxFit.cover,
                                    errorBuilder:
                                        (context, error, stackTrace) {
                                      return Container(
                                        color: Colors.grey[300],
                                        child: const Icon(
                                            Icons.image_not_supported),
                                      );
                                    },
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 16),
                            // Información del registro
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Fecha
                                  Text(
                                    record.date,
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  // Peso
                                  Text(
                                    '${record.weight} kg',
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: Colors.green[700],
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            // Botón eliminar
                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () {
                                _deleteRecord(index);
                              },
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }
}
