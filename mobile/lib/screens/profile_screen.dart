import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../services/api_service.dart';
import 'login_screen.dart';
import 'export_screen.dart';

class ProfileScreen extends StatefulWidget {
  @override
  _ProfileScreenState createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  Map<String, dynamic>? _stats;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    try {
      final stats = await ApiService.getStats();
      setState(() {
        _stats = stats;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: _loadStats,
        child: SingleChildScrollView(
          physics: AlwaysScrollableScrollPhysics(),
          child: Padding(
            padding: EdgeInsets.all(16),
            child: Column(
              children: [
                // Аватар и имя
                CircleAvatar(
                  radius: 50,
                  backgroundColor: Colors.green[100],
                  child: Icon(Icons.person, size: 50, color: Colors.green),
                ),
                SizedBox(height: 16),
                Text(
                  user?['full_name'] ?? 'Пользователь',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
                Text(
                  user?['email'] ?? '',
                  style: TextStyle(color: Colors.grey),
                ),
                SizedBox(height: 8),
                Chip(
                  label: Text(user?['role'] ?? 'user'),
                  backgroundColor: Colors.green[100],
                ),
                SizedBox(height: 24),

                // Статистика
                if (_isLoading)
                  CircularProgressIndicator()
                else if (_stats != null) ...[
                  _buildStatCard(
                    'Моих растений',
                    _stats!['total_plants']?.toString() ?? '0',
                    Icons.local_florist,
                    Colors.green,
                  ),
                  SizedBox(height: 12),
                  _buildStatCard(
                    'Поливов сегодня',
                    _stats!['waters_today']?.toString() ?? '0',
                    Icons.water_drop,
                    Colors.blue,
                  ),
                  SizedBox(height: 12),
                  _buildStatCard(
                    'Всего поливов',
                    _stats!['total_waters']?.toString() ?? '0',
                    Icons.opacity,
                    Colors.indigo,
                  ),
                  SizedBox(height: 12),
                  _buildStatCard(
                    'Среднее здоровье',
                    '${_stats!['avg_health']?.toString() ?? '0'}%',
                    Icons.favorite,
                    Colors.red,
                  ),
                  SizedBox(height: 12),
                  _buildStatCard(
                    'Дней в системе',
                    _stats!['days_active']?.toString() ?? '0',
                    Icons.calendar_today,
                    Colors.orange,
                  ),
                ],

                SizedBox(height: 32),

                // Настройки
                ListTile(
                    leading: Icon(Icons.download, color: Colors.green),
                    title: Text('Экспорт данных'),
                    trailing: Icon(Icons.chevron_right),
                    onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => ExportScreen()),
                    ),
                ),
                Divider(),
                ListTile(
                  leading: Icon(Icons.palette, color: Colors.green),
                  title: Text('Тема приложения'),
                  trailing: Icon(Icons.chevron_right),
                  onTap: () {
                    // TODO: смена темы
                  },
                ),
                Divider(),
                ListTile(
                  leading: Icon(Icons.help, color: Colors.green),
                  title: Text('Помощь'),
                  trailing: Icon(Icons.chevron_right),
                  onTap: () {
                    // TODO: справка
                  },
                ),
                Divider(),
                SizedBox(height: 16),

                // Выход
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      context.read<AuthProvider>().logout();
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(builder: (_) => LoginScreen()),
                      );
                    },
                    icon: Icon(Icons.logout),
                    label: Text('Выйти'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red[100],
                      foregroundColor: Colors.red,
                      padding: EdgeInsets.symmetric(vertical: 16),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color.withOpacity(0.1),
          child: Icon(icon, color: color),
        ),
        title: Text(title, style: TextStyle(fontSize: 14)),
        trailing: Text(
          value,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ),
    );
  }
}