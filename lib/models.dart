class Medication {
  final int? id;
  final String name;
  final String dosage;
  final String form;
  final String time;
  final String note;
  final String? startDate;
  final String? endDate;

  Medication({
    this.id,
    required this.name,
    required this.dosage,
    required this.form,
    required this.time,
    this.note = '',
    this.startDate,
    this.endDate,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'dosage': dosage,
        'form': form,
        'time': time,
        'note': note,
        'startDate': startDate,
        'endDate': endDate,
      };

  factory Medication.fromMap(Map<String, dynamic> m) => Medication(
        id: m['id'] as int?,
        name: m['name'] as String,
        dosage: m['dosage'] as String,
        form: (m['form'] as String?) ?? 'Таблетки',
        time: m['time'] as String,
        note: (m['note'] as String?) ?? '',
        startDate: m['startDate'] as String?,
        endDate: m['endDate'] as String?,
      );
}

class Intake {
  final int? id;
  final int medId;
  final String date;
  final String status;

  Intake({this.id, required this.medId, required this.date, required this.status});

  Map<String, dynamic> toMap() => {
        'id': id,
        'medId': medId,
        'date': date,
        'status': status,
      };

  factory Intake.fromMap(Map<String, dynamic> m) => Intake(
        id: m['id'] as int?,
        medId: m['medId'] as int,
        date: m['date'] as String,
        status: m['status'] as String,
      );
}