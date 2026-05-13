import 'package:equatable/equatable.dart';

class Schedule extends Equatable {
  final String id;
  final String medicationId;
  final String timeOfDay;
  final List<int> daysOfWeek;
  final int prescribedQuantity;
  final DateTime startDate;
  final DateTime? endDate;

  const Schedule({
    required this.id,
    required this.medicationId,
    required this.timeOfDay,
    required this.daysOfWeek,
    required this.prescribedQuantity,
    required this.startDate,
    this.endDate,
  });

  factory Schedule.fromMap(String id, Map<String, dynamic> map) {
    return Schedule(
      id: id,
      medicationId: map['medication_id'],
      timeOfDay: map['time_of_day'],
      daysOfWeek: List<int>.from(map['days_of_week']),
      prescribedQuantity: map['prescribed_quantity'],
      startDate: DateTime.parse(map['start_date']),
      endDate: map['end_date'] != null ? DateTime.parse(map['end_date']) : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'medication_id': medicationId,
      'time_of_day': timeOfDay,
      'days_of_week': daysOfWeek,
      'prescribed_quantity': prescribedQuantity,
      'start_date': startDate.toIso8601String(),
      'end_date': endDate?.toIso8601String(),
    };
  }

  @override
  List<Object?> get props => [id, timeOfDay];
}