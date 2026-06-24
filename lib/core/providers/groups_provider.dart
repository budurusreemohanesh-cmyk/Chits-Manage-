import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../shared/models/group.dart';
import 'mcp_providers.dart';

final groupsProvider = AsyncNotifierProvider<GroupsNotifier, List<Group>>(() {
  return GroupsNotifier();
});

class GroupsNotifier extends AsyncNotifier<List<Group>> {
  @override
  FutureOr<List<Group>> build() async {
    return _fetch();
  }

  Future<List<Group>> _fetch() async {
    return ref.read(localDataProvider).fetchGroups();
  }

  Future<void> refresh() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(_fetch);
  }

  Future<void> createGroup(Group group) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      if (group.name.isEmpty) throw Exception('Group name cannot be empty.');
      if (group.amount <= 0) throw Exception('Group amount must be greater than zero.');
      if (group.totalMembers < 2) throw Exception('Group must have at least 2 members.');
      if (group.durationMonths <= 0) throw Exception('Group duration must be valid.');

      await ref.read(localDataProvider).createGroup(group);
      return _fetch();
    });
  }

  Future<void> deleteGroup(String groupId) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      await ref.read(localDataProvider).deleteGroup(groupId);
      return _fetch();
    });
  }
}
