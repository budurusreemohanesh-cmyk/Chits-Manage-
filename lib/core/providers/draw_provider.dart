import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../shared/models/member.dart';
import 'mcp_providers.dart';
import 'members_provider.dart';

final drawProvider = AsyncNotifierProvider<DrawNotifier, Member?>(DrawNotifier.new);

class DrawNotifier extends AsyncNotifier<Member?> {
  @override
  FutureOr<Member?> build() {
    return null;
  }

  Future<void> generateWinner({required String groupId}) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final dataService = ref.read(localDataProvider);
      final winner = await dataService.generateWinner(groupId);
      // Invalidate members so UI refreshes hasReceived flags
      ref.invalidate(membersProvider(groupId));
      return winner;
    });
  }

  void reset() {
    state = const AsyncData(null);
  }
}
