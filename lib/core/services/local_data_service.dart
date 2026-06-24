import 'dart:convert';
import 'dart:math';
import 'package:shared_preferences/shared_preferences.dart';
import '../../shared/models/draw.dart';
import '../../shared/models/group.dart';
import '../../shared/models/member.dart';
import '../../shared/models/payment.dart';

/// Persistent local data service using SharedPreferences.
/// All data survives app restarts. Seeds sample data on first launch.
class LocalDataService {
  static const _keyGroups = 'chit_groups';
  static const _keyMembers = 'chit_members';
  static const _keyDraws = 'chit_draws';
  static const _keyPayments = 'chit_payments';
  static const _keyIdCounter = 'chit_id_counter';
  static const _keySeeded = 'chit_seeded';
  static const _keyProfileName = 'chit_profile_name';
  static const _keyNotifications = 'chit_notifications';

  // In-memory caches (loaded from disk)
  final List<Group> _groups = [];
  final List<Member> _members = [];
  final List<Draw> _draws = [];
  final List<Payment> _payments = [];

  int _idCounter = 1000;
  late SharedPreferences _prefs;
  bool _initialized = false;

  String _nextId() {
    _idCounter++;
    _prefs.setInt(_keyIdCounter, _idCounter);
    return 'local_$_idCounter';
  }

  /// Must be called once before using any data methods.
  Future<void> init() async {
    if (_initialized) return;
    _prefs = await SharedPreferences.getInstance();
    _idCounter = _prefs.getInt(_keyIdCounter) ?? 1000;
    
    // Load existing data from disk
    _loadFromDisk();

    // Seed sample data only on very first launch
    final seeded = _prefs.getBool(_keySeeded) ?? false;
    if (!seeded && _groups.isEmpty) {
      _seedSampleData();
      await _saveToDisk();
      await _prefs.setBool(_keySeeded, true);
    }

    _initialized = true;
  }

  // ─── Persistence ───

  void _loadFromDisk() {
    final groupsJson = _prefs.getString(_keyGroups);
    if (groupsJson != null) {
      final list = jsonDecode(groupsJson) as List;
      _groups.addAll(list.map((e) => Group.fromJson(e as Map<String, dynamic>)));
    }

    final membersJson = _prefs.getString(_keyMembers);
    if (membersJson != null) {
      final list = jsonDecode(membersJson) as List;
      _members.addAll(list.map((e) => Member.fromJson(e as Map<String, dynamic>)));
    }

    final drawsJson = _prefs.getString(_keyDraws);
    if (drawsJson != null) {
      final list = jsonDecode(drawsJson) as List;
      _draws.addAll(list.map((e) => Draw.fromJson(e as Map<String, dynamic>)));
    }

    final paymentsJson = _prefs.getString(_keyPayments);
    if (paymentsJson != null) {
      final list = jsonDecode(paymentsJson) as List;
      _payments.addAll(list.map((e) => Payment.fromJson(e as Map<String, dynamic>)));
    }
  }

  Future<void> _saveToDisk() async {
    await _prefs.setString(_keyGroups, jsonEncode(_groups.map((g) => g.toJson()).toList()));
    await _prefs.setString(_keyMembers, jsonEncode(_members.map((m) => m.toJson()).toList()));
    await _prefs.setString(_keyDraws, jsonEncode(_draws.map((d) => d.toJson()).toList()));
    await _prefs.setString(_keyPayments, jsonEncode(_payments.map((p) => p.toJson()).toList()));
  }

  void _seedSampleData() {
    final g1 = Group(id: 'g1', name: 'Alpha Fund', amount: 5000, totalMembers: 5, durationMonths: 5, createdAt: DateTime(2025, 6, 1));
    final g2 = Group(id: 'g2', name: 'Beta Circle', amount: 10000, totalMembers: 4, durationMonths: 4, createdAt: DateTime(2025, 8, 1));
    _groups.addAll([g1, g2]);

    _members.addAll([
      Member(id: 'm1', groupId: 'g1', name: 'Ravi Kumar', userId: 'u1', joinedAt: DateTime(2025, 6, 1)),
      Member(id: 'm2', groupId: 'g1', name: 'Priya Sharma', userId: 'u2', joinedAt: DateTime(2025, 6, 2)),
      Member(id: 'm3', groupId: 'g1', name: 'Anil Reddy', userId: 'u3', joinedAt: DateTime(2025, 6, 3)),
      Member(id: 'm4', groupId: 'g1', name: 'Meera Joshi', userId: 'u4', joinedAt: DateTime(2025, 6, 4), hasReceived: true),
      Member(id: 'm5', groupId: 'g1', name: 'Suresh Patel', userId: 'u5', joinedAt: DateTime(2025, 6, 5)),
      Member(id: 'm6', groupId: 'g2', name: 'Deepa Nair', userId: 'u6', joinedAt: DateTime(2025, 8, 1)),
      Member(id: 'm7', groupId: 'g2', name: 'Kiran Rao', userId: 'u7', joinedAt: DateTime(2025, 8, 2)),
      Member(id: 'm8', groupId: 'g2', name: 'Anita Gupta', userId: 'u8', joinedAt: DateTime(2025, 8, 3)),
      Member(id: 'm9', groupId: 'g2', name: 'Vijay Singh', userId: 'u9', joinedAt: DateTime(2025, 8, 4)),
    ]);

    _draws.add(Draw(id: 'd1', groupId: 'g1', wonByMemberId: 'm4', monthNumber: 1, drawDate: DateTime(2025, 7, 1)));

    _payments.addAll([
      Payment(id: 'p1', memberId: 'm1', groupId: 'g1', amount: 5000, monthNumber: 1, paymentDate: DateTime(2025, 6, 28), isPaid: true),
      Payment(id: 'p2', memberId: 'm2', groupId: 'g1', amount: 5000, monthNumber: 1, paymentDate: DateTime(2025, 6, 29), isPaid: true),
      Payment(id: 'p3', memberId: 'm3', groupId: 'g1', amount: 5000, monthNumber: 1, paymentDate: DateTime(2025, 6, 30), isPaid: true),
      Payment(id: 'p4', memberId: 'm4', groupId: 'g1', amount: 5000, monthNumber: 1, paymentDate: DateTime(2025, 6, 30), isPaid: true),
      Payment(id: 'p5', memberId: 'm5', groupId: 'g1', amount: 5000, monthNumber: 1, paymentDate: DateTime(2025, 7, 1), isPaid: true),
    ]);
  }

  // ─── Profile ───
  
  Future<String> getProfileName() async {
    return _prefs.getString(_keyProfileName) ?? 'Chit Admin';
  }

  Future<void> setProfileName(String name) async {
    await _prefs.setString(_keyProfileName, name);
  }

  Future<bool> getNotificationsEnabled() async {
    return _prefs.getBool(_keyNotifications) ?? true;
  }

  Future<void> setNotificationsEnabled(bool enabled) async {
    await _prefs.setBool(_keyNotifications, enabled);
  }

  // ─── Groups ───
  Future<List<Group>> fetchGroups() async {
    return List.unmodifiable(_groups);
  }

  Future<Group?> fetchGroupById(String id) async {
    try {
      return _groups.firstWhere((g) => g.id == id);
    } catch (_) {
      return null;
    }
  }

  Future<Group> createGroup(Group group) async {
    final newGroup = Group(
      id: _nextId(),
      name: group.name,
      amount: group.amount,
      totalMembers: group.totalMembers,
      durationMonths: group.durationMonths,
      createdAt: DateTime.now(),
    );
    _groups.add(newGroup);
    await _saveToDisk();
    return newGroup;
  }

  Future<void> deleteGroup(String id) async {
    _groups.removeWhere((g) => g.id == id);
    _members.removeWhere((m) => m.groupId == id);
    _draws.removeWhere((d) => d.groupId == id);
    _payments.removeWhere((p) => p.groupId == id);
    await _saveToDisk();
  }

  // ─── Members ───
  Future<List<Member>> fetchMembers(String groupId) async {
    return _members.where((m) => m.groupId == groupId).toList();
  }

  Future<Member> addMember(Member member) async {
    final newMember = Member(
      id: _nextId(),
      groupId: member.groupId,
      name: member.name,
      userId: member.userId.isEmpty ? _nextId() : member.userId,
      joinedAt: DateTime.now(),
      hasReceived: false,
    );
    _members.add(newMember);
    await _saveToDisk();
    return newMember;
  }

  Future<void> updateMember(String memberId, {bool? hasReceived}) async {
    final idx = _members.indexWhere((m) => m.id == memberId);
    if (idx != -1) {
      _members[idx] = _members[idx].copyWith(
        hasReceived: hasReceived ?? _members[idx].hasReceived,
      );
      await _saveToDisk();
    }
  }

  Future<void> removeMember(String memberId) async {
    _members.removeWhere((m) => m.id == memberId);
    _payments.removeWhere((p) => p.memberId == memberId);
    await _saveToDisk();
  }

  // ─── Draws ───
  Future<List<Draw>> fetchDraws(String groupId) async {
    return _draws.where((d) => d.groupId == groupId).toList()
      ..sort((a, b) => a.monthNumber.compareTo(b.monthNumber));
  }

  Future<int> getCurrentMonth(String groupId) async {
    final draws = await fetchDraws(groupId);
    return draws.length + 1;
  }

  Future<Member> generateWinner(String groupId) async {
    final eligible = _members
        .where((m) => m.groupId == groupId && !m.hasReceived)
        .toList();

    if (eligible.isEmpty) {
      throw Exception('No eligible members found. All have received.');
    }

    final random = Random.secure();
    final winner = eligible[random.nextInt(eligible.length)];

    // Mark as received
    await updateMember(winner.id!, hasReceived: true);

    // Record draw
    final currentMonth = await getCurrentMonth(groupId);
    final draw = Draw(
      id: _nextId(),
      groupId: groupId,
      wonByMemberId: winner.id!,
      monthNumber: currentMonth,
      drawDate: DateTime.now(),
    );
    _draws.add(draw);
    await _saveToDisk();

    return winner.copyWith(hasReceived: true);
  }

  // ─── Payments ───
  Future<List<Payment>> fetchPayments(String groupId) async {
    return _payments.where((p) => p.groupId == groupId).toList();
  }

  Future<List<Payment>> fetchPaymentsByMonth(String groupId, int monthNumber) async {
    return _payments
        .where((p) => p.groupId == groupId && p.monthNumber == monthNumber)
        .toList();
  }

  Future<Payment> upsertPayment(Payment payment) async {
    final existingIdx = _payments.indexWhere(
      (p) => p.memberId == payment.memberId && p.groupId == payment.groupId && p.monthNumber == payment.monthNumber,
    );

    if (existingIdx != -1) {
      final updated = payment.copyWith(id: _payments[existingIdx].id);
      _payments[existingIdx] = updated;
      await _saveToDisk();
      return updated;
    } else {
      final newPayment = payment.copyWith(id: _nextId());
      _payments.add(newPayment);
      await _saveToDisk();
      return newPayment;
    }
  }

  Future<bool> hasUnpaidMembers(String groupId, int monthNumber) async {
    final members = await fetchMembers(groupId);
    final payments = await fetchPaymentsByMonth(groupId, monthNumber);
    final paidMemberIds = payments.where((p) => p.isPaid).map((p) => p.memberId).toSet();
    return members.any((m) => !paidMemberIds.contains(m.id));
  }

  // ─── Stats ───
  Future<double> totalContributions() async {
    double total = 0.0;
    for (final p in _payments) {
      if (p.isPaid) total += p.amount;
    }
    return total;
  }

  Future<int> pendingPaymentCount(String groupId, int monthNumber) async {
    final members = await fetchMembers(groupId);
    final payments = await fetchPaymentsByMonth(groupId, monthNumber);
    final paidMemberIds = payments.where((p) => p.isPaid).map((p) => p.memberId).toSet();
    return members.where((m) => !paidMemberIds.contains(m.id)).length;
  }

  /// Reset all data (for profile "clear data" feature)
  Future<void> clearAllData() async {
    _groups.clear();
    _members.clear();
    _draws.clear();
    _payments.clear();
    _idCounter = 1000;
    await _prefs.clear();
  }
}
