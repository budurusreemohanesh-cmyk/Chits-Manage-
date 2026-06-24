class Draw {
  final String? id;
  final String groupId;
  final String wonByMemberId;
  final int monthNumber;
  final DateTime drawDate;

  Draw({
    this.id,
    required this.groupId,
    required this.wonByMemberId,
    required this.monthNumber,
    required this.drawDate,
  });

  factory Draw.fromJson(Map<String, dynamic> json) {
    return Draw(
      id: json['id'] as String,
      groupId: json['group_id'] as String,
      wonByMemberId: json['winner_member_id'] as String,
      monthNumber: json['month_number'] as int,
      drawDate: DateTime.parse(json['draw_date'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'group_id': groupId,
      'winner_member_id': wonByMemberId,
      'month_number': monthNumber,
      'draw_date': drawDate.toIso8601String(),
    };
  }
}
