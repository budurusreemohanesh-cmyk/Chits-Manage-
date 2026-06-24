class Member {
  final String? id;
  final String groupId;
  final String name;
  final String userId;
  final DateTime joinedAt;
  final bool hasReceived;

  Member({
    this.id,
    required this.groupId,
    required this.name,
    required this.userId,
    required this.joinedAt,
    this.hasReceived = false,
  });

  factory Member.fromJson(Map<String, dynamic> json) {
    return Member(
      id: json['id'] as String?,
      groupId: json['group_id'] as String,
      name: json['name'] as String,
      userId: json['user_id'] as String? ?? '',
      joinedAt: DateTime.parse(json['created_at'] as String),
      hasReceived: json['has_received'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'group_id': groupId,
      'name': name,
      'user_id': userId,
      'created_at': joinedAt.toIso8601String(),
      'has_received': hasReceived,
    };
  }

  Member copyWith({
    String? id,
    String? groupId,
    String? name,
    String? userId,
    DateTime? joinedAt,
    bool? hasReceived,
  }) {
    return Member(
      id: id ?? this.id,
      groupId: groupId ?? this.groupId,
      name: name ?? this.name,
      userId: userId ?? this.userId,
      joinedAt: joinedAt ?? this.joinedAt,
      hasReceived: hasReceived ?? this.hasReceived,
    );
  }
}
