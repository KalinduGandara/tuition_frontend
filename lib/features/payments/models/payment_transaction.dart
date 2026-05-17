/// Status of a recorded payment.
enum PaymentStatus {
  paid('PAID'),
  pending('PENDING'),
  overdue('OVERDUE'),
  refunded('REFUNDED');

  const PaymentStatus(this.wire);
  final String wire;

  static PaymentStatus fromWire(String? value) =>
      PaymentStatus.values.firstWhere(
        (s) => s.wire == value,
        orElse: () => PaymentStatus.pending,
      );

  bool get isSettled => this == PaymentStatus.paid;
  bool get isLate => this == PaymentStatus.overdue;
}

/// Payment method captured at collection time.
enum PaymentMethod {
  cash('CASH'),
  card('CARD'),
  bankTransfer('BANK_TRANSFER'),
  online('ONLINE');

  const PaymentMethod(this.wire);
  final String wire;

  static PaymentMethod fromWire(String? value) =>
      PaymentMethod.values.firstWhere(
        (m) => m.wire == value,
        orElse: () => PaymentMethod.cash,
      );
}

/// One payment record.
class PaymentTransaction {
  const PaymentTransaction({
    required this.id,
    required this.studentId,
    required this.studentName,
    required this.centerId,
    required this.amount,
    required this.currency,
    required this.status,
    required this.method,
    required this.dueDate,
    this.paidAt,
    this.note,
  });

  final String id;
  final String studentId;
  final String studentName;
  final String centerId;
  final double amount;
  final String currency;
  final PaymentStatus status;
  final PaymentMethod method;
  final DateTime dueDate;
  final DateTime? paidAt;
  final String? note;

  factory PaymentTransaction.fromJson(Map<String, dynamic> json) {
    return PaymentTransaction(
      id: json['id'] as String,
      studentId: json['studentId'] as String,
      studentName: (json['studentName'] ?? '') as String,
      centerId: json['centerId'] as String,
      amount: (json['amount'] as num).toDouble(),
      currency: (json['currency'] ?? 'USD') as String,
      status: PaymentStatus.fromWire(json['status'] as String?),
      method: PaymentMethod.fromWire(json['method'] as String?),
      dueDate: DateTime.parse(json['dueDate'] as String),
      paidAt: json['paidAt'] == null
          ? null
          : DateTime.parse(json['paidAt'] as String),
      note: json['note'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'studentId': studentId,
        'studentName': studentName,
        'centerId': centerId,
        'amount': amount,
        'currency': currency,
        'status': status.wire,
        'method': method.wire,
        'dueDate': dueDate.toIso8601String(),
        'paidAt': paidAt?.toIso8601String(),
        'note': note,
      };
}
