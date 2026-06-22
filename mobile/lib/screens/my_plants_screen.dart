import 'package:flutter/material.dart';
import '../services/api_service.dart';
import 'plant_detail_screen.dart';

class MyPlantsScreen extends StatefulWidget {
  @override
  _MyPlantsScreenState createState() => _MyPlantsScreenState();
}

class _MyPlantsScreenState extends State<MyPlantsScreen> {
  List<dynamic> _myPlants = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadMyPlants();
  }

  Future<void> _loadMyPlants() async {
    try {
      final plants = await ApiService.getMyPlants();
      setState(() {
        _myPlants = plants;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _waterPlant(int id) async {
    await ApiService.waterPlant(id);
    _loadMyPlants();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Растение полито! 💧')),
    );
  }

  void _openDetail(Map<String, dynamic> plant) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PlantDetailScreen(userPlant: plant),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Center(child: CircularProgressIndicator());
    }

    if (_myPlants.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.local_florist, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text('У вас пока нет растений', style: TextStyle(color: Colors.grey)),
            SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                // Переключиться на вкладку каталога
              },
              child: Text('Добавить из каталога'),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadMyPlants,
      child: ListView.builder(
        itemCount: _myPlants.length,
        itemBuilder: (context, index) {
          final up = _myPlants[index];
          final plant = up['edges']?['plant'] ?? {};
          final needsWater = _needsWater(up, plant);

          return Dismissible(
            key: Key(up['id'].toString()),
            direction: DismissDirection.endToStart,
            background: Container(
              color: Colors.blue,
              alignment: Alignment.centerRight,
              padding: EdgeInsets.only(right: 20),
              child: Icon(Icons.water_drop, color: Colors.white),
            ),
            onDismissed: (_) => _waterPlant(up['id']),
            child: Card(
              margin: EdgeInsets.all(8),
              child: ListTile(
                leading: Stack(
                  children: [
                    CircleAvatar(
                      backgroundColor: needsWater ? Colors.orange[100] : Colors.green[100],
                      child: Icon(
                        Icons.local_florist,
                        color: needsWater ? Colors.orange : Colors.green,
                      ),
                    ),
                    if (needsWater)
                      Positioned(
                        right: 0,
                        top: 0,
                        child: Container(
                          width: 12,
                          height: 12,
                          decoration: BoxDecoration(
                            color: Colors.red,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                  ],
                ),
                title: Text(up['nickname'] ?? plant['name'] ?? 'Растение'),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(plant['name'] ?? ''),
                    SizedBox(height: 4),
                    LinearProgressIndicator(
                      value: (up['health_score'] ?? 100) / 100,
                      backgroundColor: Colors.grey[200],
                      valueColor: AlwaysStoppedAnimation(
                        (up['health_score'] ?? 100) > 70 ? Colors.green : Colors.orange,
                      ),
                    ),
                    Text('Здоровье: ${up['health_score'] ?? 100}%'),
                  ],
                ),
                isThreeLine: true,
                trailing: IconButton(
                  icon: Icon(Icons.water_drop, color: Colors.blue),
                  onPressed: () => _waterPlant(up['id']),
                ),
                onTap: () => _openDetail(up),
              ),
            ),
          );
        },
      ),
    );
  }

  bool _needsWater(Map<String, dynamic> up, Map<String, dynamic> plant) {
    if (up['last_watered'] == null) return true;
    final lastWatered = DateTime.tryParse(up['last_watered']);
    if (lastWatered == null) return true;
    final freq = plant['water_frequency_days'] ?? 7;
    return DateTime.now().difference(lastWatered).inDays >= freq;
  }
}