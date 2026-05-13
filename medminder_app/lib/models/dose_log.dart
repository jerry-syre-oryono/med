import 'package:equatable/equatable.dart';

class DoseLog extends Equatable {
  final String id;
  final String scheduleId;
  final String patientId;
  final DateTime scheduledTime;
  final DateTime loggedAt;
  final String status;
  final int doseTakenCount;
  final int prescribedCount;
  final bool isOnTime;

  const DoseLog({
    required this.id,
    required this.scheduleId,
    required this.patientId,
    required this.scheduledTime,
    required this.loggedAt,
    required this.status,
    required this.doseTakenCount,
    required this.prescribedCount,
    required this.isOnTime,
  });

  factory DoseLog.fromMap(String id, Map<String, dynamic> map) {
    return DoseLog(
      id: id,
      scheduleId: map['schedule_id'],
      patientId: map['patient_id'],
      scheduledTime: DateTime.parse(map['scheduled_time']),
      loggedAt: DateTime.parse(map['logged_at']),
      status: map['status'],
      doseTakenCount: map['dose_taken_count'],
      prescribedCount: map['prescribed_count'],
      isOnTime: map['is_on_time'],
    );
  }

  @override
  List<Object?> get props => [id, status, loggedAt];
}