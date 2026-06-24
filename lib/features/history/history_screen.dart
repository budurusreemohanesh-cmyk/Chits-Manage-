import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../core/providers/draws_history_provider.dart';
import '../../core/providers/members_provider.dart';
import '../../core/theme/app_theme.dart';

class HistoryScreen extends ConsumerWidget {
  final String groupId;

  const HistoryScreen({super.key, required this.groupId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final drawsAsync = ref.watch(drawsHistoryProvider(groupId));
    final membersAsync = ref.watch(membersProvider(groupId));

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('Draw History', style: AppTheme.headlineSm),
        backgroundColor: AppTheme.background,
        elevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(color: AppTheme.primaryContainer),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Past draws and winners', style: AppTheme.bodyMd.copyWith(color: AppTheme.outlineVariant)),
              const SizedBox(height: 24),
              Expanded(
                child: drawsAsync.when(
                  loading: () => const Center(child: CircularProgressIndicator(color: AppTheme.secondaryContainer)),
                  error: (err, _) => Center(child: Text('Error: $err', style: AppTheme.bodyMd.copyWith(color: Colors.red))),
                  data: (draws) {
                    if (draws.isEmpty) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.history_rounded, size: 64, color: AppTheme.outlineVariant.withAlpha(100)),
                            const SizedBox(height: 16),
                            Text('No draws conducted yet', style: AppTheme.titleMd.copyWith(color: AppTheme.outlineVariant)),
                            const SizedBox(height: 8),
                            Text('Winners will appear here after each draw', style: AppTheme.labelMd),
                          ],
                        ),
                      );
                    }

                    return membersAsync.when(
                      loading: () => const Center(child: CircularProgressIndicator()),
                      error: (_, _) => const SizedBox.shrink(),
                      data: (members) {
                        // Build a member name lookup
                        final memberMap = {for (var m in members) m.id: m.name};

                        return ListView.separated(
                          itemCount: draws.length,
                          separatorBuilder: (context, index) => const SizedBox(height: 16),
                          itemBuilder: (context, index) {
                            final draw = draws[index];
                            final winnerName = memberMap[draw.wonByMemberId] ?? 'Unknown';

                            return Container(
                              padding: const EdgeInsets.all(20),
                              decoration: BoxDecoration(
                                color: AppTheme.surfaceLowest,
                                borderRadius: BorderRadius.circular(16),
                                boxShadow: AppTheme.ambientShadow,
                              ),
                              child: Row(
                                children: [
                                  // Month indicator
                                  Container(
                                    width: 48,
                                    height: 48,
                                    decoration: BoxDecoration(
                                      color: AppTheme.primaryContainer,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Center(
                                      child: Text(
                                        '${draw.monthNumber}',
                                        style: const TextStyle(color: AppTheme.onPrimary, fontSize: 20, fontWeight: FontWeight.bold),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text('Month ${draw.monthNumber}', style: AppTheme.labelMd),
                                        const SizedBox(height: 4),
                                        Text(winnerName, style: AppTheme.titleMd),
                                        const SizedBox(height: 2),
                                        Text(DateFormat('MMM dd, yyyy').format(draw.drawDate), style: AppTheme.labelMd),
                                      ],
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      color: AppTheme.secondaryContainer.withAlpha(20),
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(Icons.emoji_events_rounded, color: AppTheme.secondaryContainer, size: 20),
                                  ),
                                ],
                              ),
                            );
                          },
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
