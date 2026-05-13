import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:appwrite/appwrite.dart';
import '../services/appwrite_client.dart';
import '../services/auth_service.dart';

class StatsScreen extends ConsumerStatefulWidget {
  const StatsScreen({super.key});

  @override
  ConsumerState<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends ConsumerState<StatsScreen> {
  List<Map<String, dynamic>> _stats = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    try {
      final patientId = await AuthService().getCurrentUserId();
      final db = AppwriteService().databases;
      final result = await db.listDocuments(
        databaseId: 'medminder_db',
        collectionId: 'adherence_stats',
        queries: [
          Query.equal('patient_id', patientId),
          Query.orderDesc('date'),
          Query.limit(30)
        ],
      );
      if (mounted) {
        setState(() {
          _stats = result.documents.map((doc) => doc.data).toList();
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final averageAdherence = _stats.isEmpty
        ? 0.0
        : _stats.map((s) => s['adherence_percentage'] as num).reduce((a, b) => a + b) / _stats.length;

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text('Adherence Insights'),
        centerTitle: true,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _stats.isEmpty
              ? _buildEmptyState()
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildSummaryCards(averageAdherence),
                      const SizedBox(height: 32),
                      const Text(
                        'Weekly Progress',
                        style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.teal),
                      ),
                      const SizedBox(height: 16),
                      _buildChartCard(),
                      const SizedBox(height: 32),
                      const Text(
                        'Recent History',
                        style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.teal),
                      ),
                      const SizedBox(height: 16),
                      _buildHistoryList(),
                    ],
                  ),
                ),
    );
  }

  Widget _buildSummaryCards(double avg) {
    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            'Average',
            '${avg.toStringAsFixed(0)}%',
            Icons.speed,
            Colors.teal,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _buildStatCard(
            'Streak',
            '5 Days',
            Icons.local_fire_department,
            Colors.orange,
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard(String label, String value, IconData icon, Color color) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(height: 8),
            Text(value, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            Text(label, style: const TextStyle(color: Colors.grey)),
          ],
        ),
      ),
    );
  }

  Widget _buildChartCard() {
    final recentStats = _stats.reversed.take(7).toList();
    
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
        child: SizedBox(
          height: 250,
          child: BarChart(
            BarChartData(
              gridData: const FlGridData(show: false),
              borderData: FlBorderData(show: false),
              titlesData: FlTitlesData(
                topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    getTitlesWidget: (value, meta) {
                      final index = value.toInt();
                      if (index >= 0 && index < recentStats.length) {
                        final date = DateTime.parse(recentStats[index]['date']);
                        return Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text('${date.day}/${date.month}', style: const TextStyle(fontSize: 10)),
                        );
                      }
                      return const Text('');
                    },
                  ),
                ),
              ),
              barGroups: recentStats.asMap().entries.map((entry) {
                return BarChartGroupData(
                  x: entry.key,
                  barRods: [
                    BarChartRodData(
                      toY: (entry.value['adherence_percentage'] as num).toDouble(),
                      color: Colors.teal,
                      width: 16,
                      borderRadius: BorderRadius.circular(4),
                      backDrawRodData: BackgroundBarChartRodData(
                        show: true,
                        toY: 100,
                        color: Colors.teal.withOpacity(0.1),
                      ),
                    ),
                  ],
                );
              }).toList(),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHistoryList() {
    return Column(
      children: _stats.take(5).map((stat) {
        final date = DateTime.parse(stat['date']);
        final percent = stat['adherence_percentage'] as num;
        return Card(
          margin: const EdgeInsets.only(bottom: 8),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: (percent >= 80 ? Colors.green : Colors.orange).withOpacity(0.1),
              child: Icon(
                percent >= 80 ? Icons.check_circle : Icons.warning,
                color: percent >= 80 ? Colors.green : Colors.orange,
              ),
            ),
            title: Text('${date.day}/${date.month}/${date.year}'),
            subtitle: Text('Adherence: $percent%'),
            trailing: const Icon(Icons.chevron_right),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.bar_chart, size: 100, color: Colors.teal.withOpacity(0.2)),
          const SizedBox(height: 16),
          const Text(
            'No stats recorded yet',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.grey),
          ),
          const SizedBox(height: 8),
          const Text(
            'Take your medications to see your progress!',
            style: TextStyle(color: Colors.grey),
          ),
        ],
      ),
    );
  }
}
