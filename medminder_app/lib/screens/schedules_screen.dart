import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:appwrite/appwrite.dart';
import '../services/appwrite_client.dart';
import '../services/auth_service.dart';
import '../models/medication.dart';
import '../models/schedule.dart';

class SchedulesScreen extends ConsumerStatefulWidget {
  const SchedulesScreen({super.key});

  @override
  ConsumerState<SchedulesScreen> createState() => _SchedulesScreenState();
}

class _SchedulesScreenState extends ConsumerState<SchedulesScreen> {
  List<Medication> _medications = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadMedications();
  }

  Future<void> _loadMedications() async {
    try {
      final patientId = await AuthService().getCurrentUserId();
      final db = AppwriteService().databases;
      final result = await db.listDocuments(
        databaseId: 'medminder_db',
        collectionId: 'medications',
        queries: [Query.equal('patient_id', patientId)],
      );
      if (mounted) {
        setState(() {
          _medications = result.documents
              .map((doc) => Medication.fromMap(doc.$id, doc.data))
              .toList();
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _addMedication() async {
    final nameController = TextEditingController();
    final strengthController = TextEditingController();
    String selectedForm = 'pill';

    await showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Row(
            children: [
              Icon(Icons.add_circle, color: Colors.teal),
              SizedBox(width: 8),
              Text('Add Medication'),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(
                    labelText: 'Medication Name',
                    hintText: 'e.g. Ibuprofen',
                    prefixIcon: Icon(Icons.drive_file_rename_outline),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: strengthController,
                  decoration: const InputDecoration(
                    labelText: 'Strength',
                    hintText: 'e.g. 200mg',
                    prefixIcon: Icon(Icons.bolt),
                  ),
                ),
                const SizedBox(height: 24),
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text('Form', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.teal)),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: ['pill', 'liquid', 'injection', 'cream'].map((form) {
                    final isSelected = selectedForm == form;
                    return ChoiceChip(
                      label: Text(form),
                      selected: isSelected,
                      onSelected: (selected) {
                        setDialogState(() => selectedForm = form);
                      },
                      selectedColor: Colors.teal.shade100,
                      labelStyle: TextStyle(
                        color: isSelected ? Colors.teal : Colors.black87,
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(minimumSize: const Size(100, 40)),
              onPressed: () async {
                if (nameController.text.isEmpty) return;
                final patientId = await AuthService().getCurrentUserId();
                final db = AppwriteService().databases;
                await db.createDocument(
                  databaseId: 'medminder_db',
                  collectionId: 'medications',
                  documentId: ID.unique(),
                  data: {
                    'patient_id': patientId,
                    'name': nameController.text,
                    'strength': strengthController.text,
                    'form': selectedForm,
                    'is_active': true,
                  },
                );
                if (context.mounted) Navigator.pop(context);
                _loadMedications();
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text('My Medications'),
        centerTitle: true,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _medications.isEmpty
              ? _buildEmptyState()
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _medications.length,
                  itemBuilder: (_, i) {
                    final med = _medications[i];
                    return _buildMedicationCard(med);
                  },
                ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addMedication,
        label: const Text('Add Medicine'),
        icon: const Icon(Icons.add),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.medical_information_outlined, size: 100, color: Colors.teal.withOpacity(0.2)),
          const SizedBox(height: 16),
          const Text(
            'No medications added yet',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.grey),
          ),
          const SizedBox(height: 8),
          const Text(
            'Tap the button below to add your first one.',
            style: TextStyle(color: Colors.grey),
          ),
        ],
      ),
    );
  }

  Widget _buildMedicationCard(Medication med) {
    IconData formIcon = Icons.medication;
    switch (med.form.toLowerCase()) {
      case 'pill': formIcon = Icons.fiber_manual_record; break;
      case 'liquid': formIcon = Icons.water_drop; break;
      case 'injection': formIcon = Icons.vaccines; break;
      case 'cream': formIcon = Icons.layers; break;
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Column(
        children: [
          ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            leading: CircleAvatar(
              backgroundColor: Colors.teal.shade50,
              radius: 28,
              child: Icon(formIcon, color: Colors.teal, size: 28),
            ),
            title: Text(
              med.name,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            subtitle: Text(
              '${med.strength} • ${med.form}',
              style: TextStyle(color: Colors.grey.shade600),
            ),
            trailing: IconButton(
              icon: const Icon(Icons.edit_outlined, color: Colors.teal),
              onPressed: () {
                // Edit logic
              },
            ),
          ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton.icon(
                  onPressed: () => _addSchedule(med),
                  icon: const Icon(Icons.add_alarm, size: 20),
                  label: const Text('Add Schedule'),
                  style: TextButton.styleFrom(foregroundColor: Colors.teal),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _addSchedule(Medication medication) async {
    final timeController = TextEditingController(text: '09:00');
    final quantityController = TextEditingController(text: '1');

    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            const Icon(Icons.schedule, color: Colors.teal),
            const SizedBox(width: 8),
            Expanded(child: Text('Schedule for ${medication.name}')),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Set the time and quantity for this dose.', style: TextStyle(color: Colors.grey)),
            const SizedBox(height: 20),
            TextField(
              controller: timeController,
              decoration: const InputDecoration(
                labelText: 'Time (HH:MM)',
                prefixIcon: Icon(Icons.access_time),
              ),
              onTap: () async {
                TimeOfDay? picked = await showTimePicker(
                  context: context,
                  initialTime: TimeOfDay.now(),
                );
                if (picked != null) {
                  timeController.text = '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';
                }
              },
            ),
            const SizedBox(height: 16),
            TextField(
              controller: quantityController,
              decoration: const InputDecoration(
                labelText: 'Dose Quantity',
                prefixIcon: Icon(Icons.numbers),
              ),
              keyboardType: TextInputType.number,
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(minimumSize: const Size(100, 40)),
            onPressed: () async {
              final db = AppwriteService().databases;
              await db.createDocument(
                databaseId: 'medminder_db',
                collectionId: 'schedules',
                documentId: ID.unique(),
                data: {
                  'medication_id': medication.id,
                  'time_of_day': timeController.text,
                  'days_of_week': [1, 2, 3, 4, 5, 6, 7],
                  'prescribed_quantity': int.tryParse(quantityController.text) ?? 1,
                  'start_date': DateTime.now().toIso8601String(),
                },
              );
              if (context.mounted) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    backgroundColor: Colors.teal,
                    content: Text('Schedule added for ${medication.name}'),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }
}
