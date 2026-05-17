/// A class / course offered at a center.
class TuitionClass {
  const TuitionClass({
    required this.id,
    required this.name,
    required this.centerId,
    required this.subject,
    required this.scheduleDay,
    required this.scheduleTime,
  });

  final String id;
  final String name;
  final String centerId;
  final String subject;
  final String scheduleDay; // e.g. "MON"
  final String scheduleTime; // e.g. "17:30"

  factory TuitionClass.fromJson(Map<String, dynamic> json) => TuitionClass(
        id: json['id'] as String,
        name: (json['name'] ?? '') as String,
        centerId: json['centerId'] as String,
        subject: (json['subject'] ?? '') as String,
        scheduleDay: (json['scheduleDay'] ?? '') as String,
        scheduleTime: (json['scheduleTime'] ?? '') as String,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'centerId': centerId,
        'subject': subject,
        'scheduleDay': scheduleDay,
        'scheduleTime': scheduleTime,
      };
}
