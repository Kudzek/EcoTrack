import 'package:flutter/material.dart';
import '../services/api_service.dart';
import 'package:intl/intl.dart';

class PlantDetailScreen extends StatefulWidget {
  final Map<String, dynamic> userPlant;

  PlantDetailScreen({required this.userPlant});

  @override
  _PlantDetailScreenState createState() => _PlantDetailScreenState();
}

class _PlantDetailScreenState extends State<PlantDetailScreen> {
  List<dynamic> _logs = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadLogs();
  }

  Future<void> _loadLogs() async {
    try {
      final logs = await ApiService.getCareLogs(widget.userPlant['id']);
      setState(() {
        _logs = logs;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _water() async {
    await ApiService.waterPlant(widget.userPlant['id']);
    _loadLogs();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Растение полито! 💧')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final up = widget.userPlant;
    final plant = up['edges']?['plant'] ?? {};

    return Scaffold(
      appBar: AppBar(
        title: Text(up['nickname'] ?? plant['name'] ?? 'Растение'),
        backgroundColor: Colors.green,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Карточка растения
            Container(
              padding: EdgeInsets.all(16),
              color: Colors.green[50],
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 60,
                    backgroundColor: Colors.green[100],
                    child: Icon(Icons.local_florist, size: 60, color: Colors.green),
                  ),
                  SizedBox(height: 16),
                  Text(
                    plant['name'] ?? 'Неизвестно',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    plant['species'] ?? '',
                    style: TextStyle(fontStyle: FontStyle.italic, color: Colors.grey),
                  ),
                  SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildInfoChip('Полив', '${plant['water_frequency_days']} дн', Icons.water_drop, Colors.blue),
                      _buildInfoChip('Свет', plant['light_requirements'] ?? 'средний', Icons.wb_sunny, Colors.orange),
                      _buildInfoChip('Сложность', plant['difficulty'] ?? 'легко', Icons.star, Colors.amber),
                    ],
                  ),
                  SizedBox(height: 16),
                  LinearProgressIndicator(
                    value: (up['health_score'] ?? 100) / 100,
                    backgroundColor: Colors.grey[300],
                    valueColor: AlwaysStoppedAnimation(
                      (up['health_score'] ?? 100) > 70 ? Colors.green : Colors.orange,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text('Здоровье: ${up['health_score'] ?? 100}%'),
                ],
              ),
            ),

            // Кнопка полива
            Padding(
              padding: EdgeInsets.all(16),
              child: SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  onPressed: _water,
                  icon: Icon(Icons.water_drop),
                  label: Text('Полить сейчас', style: TextStyle(fontSize: 18)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    foregroundColor: Colors.white,
                  ),
                ),
              ),
            ),

            // Дневник ухода
            Padding(
              padding: EdgeInsets.all(16),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Дневник ухода',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
              ),
            ),

            if (_isLoading)
              Center(child: CircularProgressIndicator())
            else if (_logs.isEmpty)
              Padding(
                padding: EdgeInsets.all(16),
                child: Text('Пока нет записей', style: TextStyle(color: Colors.grey)),
              )
            else
              ListView.builder(
                shrinkWrap: true,
                physics: NeverScrollableScrollPhysics(),
                itemCount: _logs.length,
                itemBuilder: (context, index) {
                  final log = _logs[index];
                  final date = DateTime.tryParse(log['performed_at'] ?? '');
                  return ListTile(
                    leading: CircleAvatar(
                      backgroundColor: _getActionColor(log['action_type']),
                      child: Icon(_getActionIcon(log['action_type']), color: Colors.white),
                    ),
                    title: Text(_getActionName(log['action_type'])),
                    subtitle: Text(log['note'] ?? ''),
                    trailing: date != null
                        ? Text(DateFormat('dd.MM.yyyy').format(date))
                        : null,
                  );
                },
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoChip(String label, String value, IconData icon, Color color) {
    return Column(
      children: [
        Icon(icon, color: color),
        SizedBox(height: 4),
        Text(value, style: TextStyle(fontWeight: FontWeight.bold)),
        Text(label, style: TextStyle(fontSize: 12, color: Colors.grey)),
      ],
    );
  }

  Color _getActionColor(String? type) {
    switch (type) {
      case 'water': return Colors.blue;
      case 'fertilize': return Colors.green;
      case 'repot': return Colors.brown;
      case 'prune': return Colors.orange;
      default: return Colors.grey;
    }
  }

  IconData _getActionIcon(String? type) {
    switch (type) {
      case 'water': return Icons.water_drop;
      case 'fertilize': return Icons.eco;
      case 'repot': return Icons.format_paint;
      case 'prune': return Icons.content_cut;
      default: return Icons.help;
    }
  }

  String _getActionName(String? type) {
    switch (type) {
      case 'water': return 'Полив';
      case 'fertilize': return 'Подкормка';
      case 'repot': return 'Пересадка';
      case 'prune': return 'Обрезка';
      default: return 'Действие';
    }
  }
}