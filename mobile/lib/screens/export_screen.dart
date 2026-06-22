import 'package:flutter/material.dart';
import 'dart:io';
import 'dart:convert';
import '../services/api_service.dart';

class ExportScreen extends StatefulWidget {
  @override
  _ExportScreenState createState() => _ExportScreenState();
}

class _ExportScreenState extends State<ExportScreen> {
  bool _isExporting = false;
  String? _exportPath;

  Future<void> _exportToCSV() async {
    setState(() => _isExporting = true);

    try {
      final plants = await ApiService.getMyPlants();
      final csv = _convertToCSV(plants);

      // Сохраняем в папку Downloads
      final downloadsDir = Directory('${Platform.environment['USERPROFILE']}\\Downloads');
      if (!downloadsDir.existsSync()) {
        downloadsDir.createSync(recursive: true);
      }

      final file = File('${downloadsDir.path}\\ecotrack_export_${DateTime.now().millisecondsSinceEpoch}.csv');
      await file.writeAsString(csv, encoding: utf8);
      
      setState(() {
        _exportPath = file.path;
        _isExporting = false;
      });
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Экспортировано: ${file.path}')),
      );
    } catch (e) {
      setState(() => _isExporting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Ошибка экспорта: $e')),
      );
    }
  }

  String _convertToCSV(List<dynamic> plants) {
    final buffer = StringBuffer();
    buffer.writeln('ID,Nickname,Plant Name,Species,Health Score,Location,Last Watered');

    for (final plant in plants) {
      final p = plant['edges']?['plant'] ?? {};
      buffer.writeln([
        plant['id'],
        '"${plant['nickname'] ?? ''}"',
        '"${p['name'] ?? ''}"',
        '"${p['species'] ?? ''}"',
        plant['health_score'] ?? 100,
        '"${plant['location'] ?? ''}"',
        '"${plant['last_watered'] ?? ''}"',
      ].join(','));
    }

    return buffer.toString();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Экспорт данных'), backgroundColor: Colors.green),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              child: ListTile(
                leading: Icon(Icons.table_chart, color: Colors.green),
                title: Text('Экспорт в CSV'),
                subtitle: Text('Выгрузить данные о ваших растениях'),
                trailing: _isExporting
                    ? CircularProgressIndicator()
                    : Icon(Icons.download),
                onTap: _isExporting ? null : _exportToCSV,
              ),
            ),
            if (_exportPath != null) ...[
              SizedBox(height: 16),
              Text('Последний экспорт:', style: TextStyle(fontWeight: FontWeight.bold)),
              Text(_exportPath!, style: TextStyle(color: Colors.grey)),
            ],
            SizedBox(height: 24),
            Text(
              'Формат CSV:',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),
            Text('• ID растения'),
            Text('• Прозвище'),
            Text('• Название вида'),
            Text('• Латинское название'),
            Text('• Здоровье (%)'),
            Text('• Местоположение'),
            Text('• Дата последнего полива'),
          ],
        ),
      ),
    );
  }
}