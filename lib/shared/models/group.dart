class Group {
  final String? id;
  final String name;
  final double amount;
  final int totalMembers;
  final int durationMonths;
  final DateTime? createdAt;

  Group({
    this.id,
    required this.name,
    required this.amount,
    required this.totalMembers,
    required this.durationMonths,
    this.createdAt,
  });

  factory Group.fromJson(Map<String, dynamic> json) {
    return Group(
      id: json['id'] as String?,
      name: json['name'] as String,
      amount: (json['amount'] as num).toDouble(),
      totalMembers: json['total_members'] as int,
      durationMonths: json['duration_months'] as int,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'name': name,
      'amount': amount,
      'total_members': totalMembers,
      'duration_months': durationMonths,
      if (createdAt != null) 'created_at': createdAt!.toIso8601String(),
    };
  }
}
