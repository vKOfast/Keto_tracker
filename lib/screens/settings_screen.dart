import 'package:flutter/material.dart';
import '../services/notification_service.dart';
import '../services/streak_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _isDemoModeEnabled = false;
  int _currentStreak = 0;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final bool demoEnabled = await NotificationService.isDemoModeEnabled();
    final int streak = await StreakService.calculateStreak();
    if (mounted) {
      setState(() {
        _isDemoModeEnabled = demoEnabled;
        _currentStreak = streak;
      });
    }
  }

  Future<void> _toggleDemoMode(bool value) async {
    await NotificationService.toggleDemoMode(value);
    setState(() {
      _isDemoModeEnabled = value;
    });
    
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            value
                ? 'Modo demo activado: notificaciones cada 3 minutos'
                : 'Modo demo desactivado',
          ),
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Configuración'),
        backgroundColor: Colors.green,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: ListTile(
              leading: const Icon(Icons.fireplace, color: Colors.orange),
              title: const Text('Racha Actual'),
              trailing: Text(
                '$_currentStreak días',
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
              ),
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'Notificaciones (Tipo Duolingo)',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const Divider(),
          SwitchListTile(
            title: const Text('Modo Demo'),
            subtitle: const Text('Enviar notificaciones cada 3 minutos para probar'),
            value: _isDemoModeEnabled,
            onChanged: _toggleDemoMode,
            secondary: const Icon(Icons.bug_report, color: Colors.green),
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.blue.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Cómo funciona:',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 8),
                Text('• Si no haces nada hoy, recibirás recordatorios.'),
                Text('• Al registrar peso, foto o completar rutina, se detienen por hoy.'),
                Text('• Mañana volverán a empezar si no hay actividad.'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
