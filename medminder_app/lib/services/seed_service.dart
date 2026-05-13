import 'package:appwrite/appwrite.dart';
import 'appwrite_client.dart';
import 'auth_service.dart';

class SeedService {
  final Databases _db = AppwriteService().databases;
  final String _dbId = 'medminder_db';

  Future<void> seedPatientData() async {
    try {
      final userId = await AuthService().getCurrentUserId();
      
      // 1. Create a dummy Medication
      final med = await _db.createDocument(
        databaseId: _dbId,
        collectionId: 'medications',
        documentId: ID.unique(),
        data: {
          'patient_id': userId,
          'name': 'Aspirin',
          'strength': '81mg',
          'form': 'pill',
          'is_active': true,
        },
      );

      // 2. Create a Schedule for that medication
      await _db.createDocument(
        databaseId: _dbId,
        collectionId: 'schedules',
        documentId: ID.unique(),
        data: {
          'medication_id': med.$id,
          'time_of_day': '08:00',
          'days_of_week': [1, 2, 3, 4, 5, 6, 7],
          'prescribed_quantity': 1,
          'start_date': DateTime.now().toIso8601String(),
        },
      );

      // 3. Create another one for evening
      await _db.createDocument(
        databaseId: _dbId,
        collectionId: 'schedules',
        documentId: ID.unique(),
        data: {
          'medication_id': med.$id,
          'time_of_day': '20:00',
          'days_of_week': [1, 2, 3, 4, 5, 6, 7],
          'prescribed_quantity': 1,
          'start_date': DateTime.now().toIso8601String(),
        },
      );

      // 4. Create a "Right Now" medication
      final now = DateTime.now();
      final timeStr = '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
      
      final med2 = await _db.createDocument(
        databaseId: _dbId,
        collectionId: 'medications',
        documentId: ID.unique(),
        data: {
          'patient_id': userId,
          'name': 'Vitamin C',
          'strength': '500mg',
          'form': 'pill',
          'is_active': true,
        },
      );

      await _db.createDocument(
        databaseId: _dbId,
        collectionId: 'schedules',
        documentId: ID.unique(),
        data: {
          'medication_id': med2.$id,
          'time_of_day': timeStr,
          'days_of_week': [1, 2, 3, 4, 5, 6, 7],
          'prescribed_quantity': 1,
          'start_date': now.toIso8601String(),
        },
      );

      print('Seeding successful!');
    } catch (e) {
      print('Seeding failed: $e');
      rethrow;
    }
  }
}
