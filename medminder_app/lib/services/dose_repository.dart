import 'package:hive_flutter/hive_flutter.dart';
import 'package:appwrite/appwrite.dart';
import 'package:uuid/uuid.dart';
import 'appwrite_client.dart';

class DoseRepository {
  final Databases db = AppwriteService().databases;
  final Box offlineBox = Hive.box('offline_dose_logs');

  Future<void> logDose({
    required String scheduleId,
    required DateTime scheduledTime,
    required String status,
    required int takenCount,
    required int prescribedCount,
    required String patientId,
  }) async {
    final log = {
      'localId': Uuid().v4(),
      'scheduleId': scheduleId,
      'scheduledTime': scheduledTime.toIso8601String(),
      'loggedAt': DateTime.now().toIso8601String(),
      'status': status,
      'doseTakenCount': takenCount,
      'prescribedCount': prescribedCount,
      'patientId': patientId,
      'syncStatus': 'pending',
    };
    await offlineBox.put(log['localId'], log);
    if (await isOnline()) {
      await syncPendingLogs();
    }
  }

  Future<void> syncPendingLogs() async {
    final pending = offlineBox.values.where((l) => l['syncStatus'] == 'pending').toList();
    for (var log in pending) {
      try {
        await db.createDocument(
          databaseId: 'medminder_db',
          collectionId: 'dose_logs',
          documentId: ID.unique(),
          data: {
            'schedule_id': log['scheduleId'],
            'patient_id': log['patientId'],
            'scheduled_time': log['scheduledTime'],
            'logged_at': log['loggedAt'],
            'status': log['status'],
            'dose_taken_count': log['doseTakenCount'],
            'prescribed_count': log['prescribedCount'],
            'is_on_time': _isOnTime(DateTime.parse(log['scheduledTime']), DateTime.parse(log['loggedAt'])),
          },
        );
        await offlineBox.delete(log['localId']);
      } catch (e) {
        // Conflict: server version wins – delete local
        await offlineBox.delete(log['localId']);
      }
    }
  }

  bool _isOnTime(DateTime scheduled, DateTime logged) {
    final diff = logged.difference(scheduled).inMinutes;
    return diff >= -15 && diff <= 15;
  }

  Future<bool> isOnline() async {
    try {
      await AppwriteService().account.get();
      return true;
    } catch (_) {
      return false;
    }
  }
}