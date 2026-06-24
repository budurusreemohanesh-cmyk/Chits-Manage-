import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../shared/models/member.dart';
import 'mcp_providers.dart';

final membersProvider = FutureProvider.family<List<Member>, String>((ref, groupId) async {
  return ref.watch(localDataProvider).fetchMembers(groupId);
});

final membersActionProvider = AsyncNotifierProvider<MembersActionNotifier, void>(MembersActionNotifier.new);

class MembersActionNotifier extends AsyncNotifier<void> {
  @override
  FutureOr<void> build() {}

  Future<void> addMember(String groupId, Member member) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      if (member.name.isEmpty) throw Exception('Member name cannot be empty.');
      await ref.read(localDataProvider).addMember(member);
      ref.invalidate(membersProvider(groupId));
    });
  }

  Future<void> removeMember(String groupId, String memberId) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      await ref.read(localDataProvider).removeMember(memberId);
      ref.invalidate(membersProvider(groupId));
    });
  }
}
