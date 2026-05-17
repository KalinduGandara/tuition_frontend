/// One student's score on one exam.
class ExamResult {
  const ExamResult({
    required this.id,
    required this.examId,
    required this.studentId,
    required this.studentName,
    required this.subject,
    required this.score,
    required this.maxScore,
    required this.examDate,
  });

  final String id;
  final String examId;
  final String studentId;
  final String studentName;
  final String subject;
  final double score;
  final double maxScore;
  final DateTime examDate;

  double get percentage => maxScore == 0 ? 0 : (score / maxScore) * 100;

  factory ExamResult.fromJson(Map<String, dynamic> json) => ExamResult(
        id: json['id'] as String,
        examId: json['examId'] as String,
        studentId: json['studentId'] as String,
        studentName: (json['studentName'] ?? '') as String,
        subject: (json['subject'] ?? '') as String,
        score: (json['score'] as num).toDouble(),
        maxScore: (json['maxScore'] as num).toDouble(),
        examDate: DateTime.parse(json['examDate'] as String),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'examId': examId,
        'studentId': studentId,
        'studentName': studentName,
        'subject': subject,
        'score': score,
        'maxScore': maxScore,
        'examDate': examDate.toIso8601String(),
      };
}
