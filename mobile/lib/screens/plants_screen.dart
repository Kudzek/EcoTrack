import 'package:flutter/material.dart';
import '../services/api_service.dart';

class PlantsScreen extends StatefulWidget {
  @override
  _PlantsScreenState createState() => _PlantsScreenState();
}

class _PlantsScreenState extends State<PlantsScreen> {
  List<dynamic> _plants = [];
  List<dynamic> _filteredPlants = [];
  bool _isLoading = true;
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadPlants();
  }

  Future<void> _loadPlants() async {
    try {
      final plants = await ApiService.getPlants();
      setState(() {
        _plants = plants;
        _filteredPlants = plants;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  void _filterPlants(String query) {
    setState(() {
      _filteredPlants = _plants.where((plant) {
        final name = plant['name']?.toString().toLowerCase() ?? '';
        final species = plant['species']?.toString().toLowerCase() ?? '';
        return name.contains(query.toLowerCase()) || species.contains(query.toLowerCase());
      }).toList();
    });
  }

  Future<void> _addToCollection(int plantId, String name) async {
    final nicknameController = TextEditingController();
    final locationController = TextEditingController();

    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Добавить $name'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nicknameController,
              decoration: InputDecoration(labelText: 'Прозвище'),
            ),
            TextField(
              controller: locationController,
              decoration: InputDecoration(labelText: 'Местоположение'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Отмена'),
          ),
          ElevatedButton(
            onPressed: () async {
              await ApiService.addToCollection(
                plantId,
                nicknameController.text,
                locationController.text,
              );
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Растение добавлено!')),
              );
            },
            child: Text('Добавить'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: TextField(
          controller: _searchController,
          decoration: InputDecoration(
            hintText: 'Поиск растений...',
            border: InputBorder.none,
            hintStyle: TextStyle(color: Colors.white70),
            prefixIcon: Icon(Icons.search, color: Colors.white70),
            suffixIcon: _searchController.text.isNotEmpty
                ? IconButton(
                    icon: Icon(Icons.clear, color: Colors.white70),
                    onPressed: () {
                      _searchController.clear();
                      _filterPlants('');
                    },
                  )
                : null,
          ),
          style: TextStyle(color: Colors.white),
          onChanged: _filterPlants,
        ),
        backgroundColor: Colors.green,
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator())
          : _filteredPlants.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.search_off, size: 64, color: Colors.grey),
                      SizedBox(height: 16),
                      Text('Ничего не найдено', style: TextStyle(color: Colors.grey)),
                    ],
                  ),
                )
              : ListView.builder(
                  itemCount: _filteredPlants.length,
                  itemBuilder: (context, index) {
                    final plant = _filteredPlants[index];
                    return Card(
                      margin: EdgeInsets.all(8),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: Colors.green[100],
                          child: Icon(Icons.local_florist, color: Colors.green),
                        ),
                        title: Text(plant['name'] ?? 'Без названия'),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(plant['species'] ?? ''),
                            SizedBox(height: 4),
                            Row(
                              children: [
                                Chip(
                                  label: Text('Полив: ${plant['water_frequency_days']} дн'),
                                  backgroundColor: Colors.blue[50],
                                  labelStyle: TextStyle(fontSize: 12),
                                ),
                                SizedBox(width: 8),
                                Chip(
                                  label: Text(plant['difficulty'] ?? 'легко'),
                                  backgroundColor: _getDifficultyColor(plant['difficulty']),
                                  labelStyle: TextStyle(fontSize: 12),
                                ),
                              ],
                            ),
                          ],
                        ),
                        isThreeLine: true,
                        trailing: IconButton(
                          icon: Icon(Icons.add_circle, color: Colors.green),
                          onPressed: () => _addToCollection(plant['id'], plant['name']),
                        ),
                      ),
                    );
                  },
                ),
    );
  }

  Color? _getDifficultyColor(String? difficulty) {
    switch (difficulty) {
      case 'easy': return Colors.green[50];
      case 'medium': return Colors.orange[50];
      case 'hard': return Colors.red[50];
      default: return Colors.grey[50];
    }
  }
}