import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../shared/models/draw.dart';
import 'mcp_providers.dart';

final drawsHistoryProvider = FutureProvider.family<List<Draw>, String>((ref, groupId) async {
  return ref.watch(localDataProvider).fetchDraws(groupId);
});

final currentMonthProvider = FutureProvider.family<int, String>((ref, groupId) async {
  return ref.watch(localDataProvider).getCurrentMonth(groupId);
});
