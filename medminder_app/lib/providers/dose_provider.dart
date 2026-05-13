import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:appwrite/appwrite.dart';
import '../services/auth_service.dart';
import '../services/appwrite_client.dart';

final userProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  return await AuthService().getCurrentUser();
});

final todayDosesProvider = FutureProvider<List<Map<String, dynamic>>>((ref) async {
  final userAsync = await ref.watch(userProvider.future);
  final patientId = await AuthService().getCurrentUserId();
  final db = AppwriteService().databases;
  debugPrint('Fetching doses for patient: $patientId');
  
  try {
    // 1. Fetch medications for this patient
    final medsResult = await db.listDocuments(
      databaseId: 'medminder_db',
      collectionId: 'medications',
      queries: [Query.equal('patient_id', patientId)],
    );
    
    debugPrint('Found ${medsResult.documents.length} medications');
    if (medsResult.documents.isEmpty) return [];
    
    final medIds = medsResult.documents.map((m) => m.$id).toList();
    final medMap = {for (var m in medsResult.documents) m.$id: m.data['name']};
    debugPrint('Medication IDs: $medIds');

    // 2. Fetch schedules for these medications
    final result = await db.listDocuments(
      databaseId: 'medminder_db',
      collectionId: 'schedules',
      queries: [
        Query.equal('medication_id', medIds),
      ],
    );
    
    debugPrint('Found ${result.documents.length} schedules');
    
    // 3. Fetch today's logs to filter out what was already taken
    final todayStart = DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day).toIso8601String();
    final logsResult = await db.listDocuments(
      databaseId: 'medminder_db',
      collectionId: 'dose_logs',
      queries: [
        Query.equal('patient_id', patientId),
        Query.greaterThanEqual('scheduled_time', todayStart),
      ],
    );
    
    final takenScheduleIds = logsResult.documents.map((l) => l.data['schedule_id']).toSet();
    final currentDay = DateTime.now().weekday;

    return result.documents
        .where((doc) {
          final days = List<int>.from(doc.data['days_of_week'] ?? []);
          return days.contains(currentDay) && !takenScheduleIds.contains(doc.$id);
        })
        .map((doc) {
      final data = Map<String, dynamic>.from(doc.data);
      data['\$id'] = doc.$id; 
      data['medication_name'] = medMap[doc.data['medication_id']] ?? 'Medication';
      // Provide a default scheduled_time for today based on the schedule's time_of_day
      final timeParts = (doc.data['time_of_day'] as String).split(':');
      final now = DateTime.now();
      final scheduledDateTime = DateTime(now.year, now.month, now.day, int.parse(timeParts[0]), int.parse(timeParts[1]));
      data['scheduled_time'] = scheduledDateTime.toIso8601String();
      
      return data;
    }).toList();
  } catch (e) {
    debugPrint('Provider Error: $e');
    return [];
  }
});