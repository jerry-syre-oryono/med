import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/auth_service.dart';
import '../services/dose_repository.dart';
import '../services/seed_service.dart';
import '../providers/dose_provider.dart';
import '../utils/helpers.dart';
import 'schedules_screen.dart';
import 'stats_screen.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dosesAsync = ref.watch(todayDosesProvider);
    final userAsync = ref.watch(userProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('MedMinder'),
        actions: [
          IconButton(
            icon: const Icon(Icons.data_saver_on),
            tooltip: 'Seed Data',
            onPressed: () async {
              try {
                await SeedService().seedPatientData();
                ref.refresh(todayDosesProvider);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Data seeded successfully!')),
                  );
                }
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Seeding failed: $e')),
                  );
                }
              }
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await AuthService().logout();
              if (context.mounted) {
                Navigator.pushReplacementNamed(context, '/login');
              }
            },
          ),
        ],
      ),
      body: userAsync.when(
        data: (user) {
          final isPatient = user['role'] == 'patient';
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (isPatient) ...[
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Colors.teal, Colors.teal.shade700],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.teal.withOpacity(0.3),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        const Text(
                          'Daily Adherence',
                          style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w500),
                        ),
                        const SizedBox(height: 12),
                        const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              '85%',
                              style: TextStyle(color: Colors.white, fontSize: 48, fontWeight: FontWeight.bold),
                            ),
                            SizedBox(width: 8),
                            Icon(Icons.trending_up, color: Colors.white, size: 32),
                          ],
                        ),
                        const SizedBox(height: 12),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: const LinearProgressIndicator(
                            value: 0.85,
                            backgroundColor: Colors.white24,
                            valueColor: AlwaysStoppedAnimation<Color>(Colors.greenAccent),
                            minHeight: 8,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                  child: Text(
                    'Today\'s Schedule',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.teal),
                  ),
                ),
                Expanded(
                  child: dosesAsync.when(
                    data: (doses) => doses.isEmpty
                        ? const Center(child: Text('No medications scheduled for today.'))
                        : ListView.builder(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            itemCount: doses.length,
                            itemBuilder: (_, i) {
                              final dose = doses[i];
                              return Card(
                                margin: const EdgeInsets.only(bottom: 12),
                                child: ListTile(
                                  contentPadding: const EdgeInsets.all(16),
                                  leading: CircleAvatar(
                                    backgroundColor: Colors.teal.shade50,
                                    child: const Icon(Icons.medical_services, color: Colors.teal),
                                  ),
                                  title: Text(
                                    dose['medication_name'] ?? 'Scheduled Medication',
                                    style: const TextStyle(fontWeight: FontWeight.bold),
                                  ),
                                  subtitle: Text('Scheduled: ${formatTimeOfDay(dose['time_of_day'])}'),
                                  trailing: ElevatedButton(
                                    style: ElevatedButton.styleFrom(
                                      minimumSize: const Size(80, 40),
                                      backgroundColor: Colors.green,
                                    ),
                                    onPressed: () async {
                                      await DoseRepository().logDose(
                                        scheduleId: dose['\$id'],
                                        scheduledTime: DateTime.parse(dose['scheduled_time'] ?? DateTime.now().toIso8601String()),
                                        status: 'taken',
                                        takenCount: dose['prescribed_quantity'] ?? 1,
                                        prescribedCount: dose['prescribed_quantity'] ?? 1,
                                        patientId: await AuthService().getCurrentUserId(),
                                      );
                                      if (context.mounted) {
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          const SnackBar(content: Text('Dose logged!')),
                                        );
                                        ref.refresh(todayDosesProvider);
                                      }
                                    },
                                    child: const Text('Take'),
                                  ),
                                ),
                              );
                            },
                          ),
                    error: (err, _) => Center(child: Text('Error: $err')),
                    loading: () => const Center(child: CircularProgressIndicator()),
                  ),
                ),
              ] else ...[
                // Caregiver dashboard
                const CaregiverDashboard(),
              ],
            ],
          );
        },
        error: (err, _) => Center(child: Text('Error: $err')),
        loading: () => const Center(child: CircularProgressIndicator()),
      ),
      bottomNavigationBar: BottomNavigationBar(
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.calendar_today), label: 'Schedules'),
          BottomNavigationBarItem(icon: Icon(Icons.bar_chart), label: 'Stats'),
        ],
        onTap: (index) {
          if (index == 1) {
            Navigator.push(context, MaterialPageRoute(builder: (_) => const SchedulesScreen()));
          } else if (index == 2) {
            Navigator.push(context, MaterialPageRoute(builder: (_) => const StatsScreen()));
          }
        },
      ),
    );
  }
}

// Placeholder – will be implemented later
class CaregiverDashboard extends StatelessWidget {
  const CaregiverDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(child: Text('Caregiver Dashboard – Coming Soon'));
  }
}