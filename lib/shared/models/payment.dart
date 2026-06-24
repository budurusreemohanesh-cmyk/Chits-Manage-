class Payment {
  final String? id;
  final String memberId;
  final String groupId;
  final double amount;
  final int monthNumber;
  final DateTime paymentDate;
  final bool isPaid;

  Payment({
    this.id,
    required this.memberId,
    required this.groupId,
    required this.amount,
    required this.monthNumber,
    required this.paymentDate,
    required this.isPaid,
  });

  factory Payment.fromJson(Map<String, dynamic> json) {
    return Payment(
      id: json['id'] as String?,
      memberId: json['member_id'] as String,
      groupId: json['group_id'] as String,
      amount: (json['amount'] as num).toDouble(),
      monthNumber: json['month_number'] as int? ?? 1,
      paymentDate: DateTime.parse(json['payment_date'] as String),
      isPaid: json['is_paid'] as bool,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'member_id': memberId,
      'group_id': groupId,
      'amount': amount,
      'month_number': monthNumber,
      'payment_date': paymentDate.toIso8601String(),
      'is_paid': isPaid,
    };
  }

  Payment copyWith({
    String? id,
    String? memberId,
    String? groupId,
    double? amount,
    int? monthNumber,
    DateTime? paymentDate,
    bool? isPaid,
  }) {
    return Payment(
      id: id ?? this.id,
      memberId: memberId ?? this.memberId,
      groupId: groupId ?? this.groupId,
      amount: amount ?? this.amount,
      monthNumber: monthNumber ?? this.monthNumber,
      paymentDate: paymentDate ?? this.paymentDate,
      isPaid: isPaid ?? this.isPaid,
    );
  }
}
