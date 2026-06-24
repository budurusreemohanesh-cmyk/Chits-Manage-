import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/providers/groups_provider.dart';
import '../../core/theme/app_theme.dart';
import 'package:intl/intl.dart';

class GroupsListScreen extends ConsumerWidget {
  const GroupsListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final groupsAsync = ref.watch(groupsProvider);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('All Groups', style: AppTheme.headlineSm),
                GestureDetector(
                  onTap: () => context.push('/create_group'),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryContainer,
                      borderRadius: BorderRadius.circular(100),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.add_rounded, color: AppTheme.onPrimary, size: 16),
                        SizedBox(width: 4),
                        Text('New', style: TextStyle(color: AppTheme.onPrimary, fontSize: 13, fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text('Long press a group to delete', style: AppTheme.bodyMd.copyWith(color: AppTheme.outlineVariant)),
            const SizedBox(height: 24),
            Expanded(
              child: groupsAsync.when(
                loading: () => const Center(child: CircularProgressIndicator(color: AppTheme.secondaryContainer)),
                error: (err, _) => Center(child: Text('$err', style: AppTheme.bodyMd.copyWith(color: Colors.red))),
                data: (groups) {
                  if (groups.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.groups_rounded, size: 64, color: AppTheme.outlineVariant.withAlpha(100)),
                          const SizedBox(height: 16),
                          Text('No groups yet', style: AppTheme.titleMd.copyWith(color: AppTheme.outlineVariant)),
                          const SizedBox(height: 8),
                          Text('Create your first chit fund group', style: AppTheme.labelMd),
                        ],
                      ),
                    );
                  }

                  return ListView.separated(
                    itemCount: groups.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final group = groups[index];
                      final totalPool = group.amount * group.totalMembers;

                      return GestureDetector(
                        onTap: () => context.push('/group/${group.id}'),
                        onLongPress: () => _showDeleteDialog(context, ref, group.id!, group.name),
                        child: Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: AppTheme.surfaceLowest,
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: AppTheme.ambientShadow,
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 48,
                                height: 48,
                                decoration: BoxDecoration(
                                  color: AppTheme.primaryContainer,
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Center(
                                  child: Text(
                                    group.name.isNotEmpty ? group.name[0].toUpperCase() : '?',
                                    style: const TextStyle(color: AppTheme.onPrimary, fontSize: 20, fontWeight: FontWeight.bold),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(group.name, style: AppTheme.titleMd.copyWith(fontSize: 16)),
                                    const SizedBox(height: 4),
                                    Text('${group.totalMembers} members · ${group.durationMonths} months', style: AppTheme.labelMd),
                                  ],
                                ),
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text('₹${NumberFormat('#,###').format(totalPool)}', style: AppTheme.titleMd.copyWith(fontSize: 16)),
                                  const SizedBox(height: 4),
                                  Text('Pool', style: AppTheme.labelMd),
                                ],
                              ),
                              const SizedBox(width: 8),
                              const Icon(Icons.chevron_right_rounded, color: AppTheme.outlineVariant),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showDeleteDialog(BuildContext context, WidgetRef ref, String groupId, String groupName) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.surfaceLowest,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Delete Group', style: AppTheme.titleMd),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Are you sure you want to delete "$groupName"?', style: AppTheme.bodyMd),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFFEF2F2),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFFECACA)),
              ),
              child: const Row(
                children: [
                  Icon(Icons.warning_amber_rounded, color: Color(0xFF991B1B), size: 18),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'This will permanently delete all members, draws, and payments for this group.',
                      style: TextStyle(color: Color(0xFF991B1B), fontSize: 12, fontWeight: FontWeight.w500),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Cancel', style: AppTheme.bodyMd.copyWith(color: AppTheme.outlineVariant)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFDC2626),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: () {
              ref.read(groupsProvider.notifier).deleteGroup(groupId);
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('"$groupName" deleted', style: const TextStyle(color: Colors.white)),
                  backgroundColor: const Color(0xFF991B1B),
                ),
              );
            },
            child: const Text('Delete', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}
