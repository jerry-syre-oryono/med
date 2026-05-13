import 'package:equatable/equatable.dart';

class Medication extends Equatable {
  final String id;
  final String patientId;
  final String name;
  final String strength;
  final String form;
  final String? instructions;
  final bool isActive;

  const Medication({
    required this.id,
    required this.patientId,
    required this.name,
    required this.strength,
    required this.form,
    this.instructions,
    this.isActive = true,
  });

  factory Medication.fromMap(String id, Map<String, dynamic> map) {
    return Medication(
      id: id,
      patientId: map['patient_id'],
      name: map['name'],
      strength: map['strength'],
      form: map['form'],
      instructions: map['instructions'],
      isActive: map['is_active'] ?? true,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'patient_id': patientId,
      'name': name,
      'strength': strength,
      'form': form,
      'instructions': instructions,
      'is_active': isActive,
    };
  }

  @override
  List<Object?> get props => [id, name, strength];
}