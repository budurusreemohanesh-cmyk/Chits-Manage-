import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../core/providers/groups_provider.dart';
import '../../core/providers/mcp_providers.dart';
import '../../core/theme/app_theme.dart';

class ReportsScreen extends ConsumerWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final groupsAsync = ref.watch(groupsProvider);
    final dataService = ref.read(localDataProvider);

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Reports', style: AppTheme.headlineSm),
            const SizedBox(height: 8),
            Text('Overview of your chit fund performance', style: AppTheme.bodyMd.copyWith(color: AppTheme.outlineVariant)),
            const SizedBox(height: 32),

            // Summary cards
            groupsAsync.when(
              loading: () => const Center(child: CircularProgressIndicator(color: AppTheme.secondaryContainer)),
              error: (err, _) => Text('$err'),
              data: (groups) {
                double totalPoolValue = 0;
                int totalMemberCount = 0;
                for (final g in groups) {
                  totalPoolValue += g.amount * g.totalMembers;
                  totalMemberCount += g.totalMembers;
                }

                return Column(
                  children: [
                    Row(
                      children: [
                        Expanded(child: _buildReportCard('Total Groups', '${groups.length}', Icons.groups_rounded, AppTheme.primaryContainer)),
                        const SizedBox(width: 12),
                        Expanded(child: _buildReportCard('Total Members', '$totalMemberCount', Icons.people_alt_rounded, const Color(0xFF2563EB))),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _buildReportCard('Total Pool Value', '₹${NumberFormat('#,###').format(totalPoolValue)}', Icons.account_balance_wallet_rounded, const Color(0xFF059669)),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: FutureBuilder<double>(
                            future: dataService.totalContributions(),
                            builder: (context, snap) {
                              return _buildReportCard(
                                'Collected',
                                '₹${NumberFormat('#,###').format(snap.data ?? 0)}',
                                Icons.payments_rounded,
                                AppTheme.secondaryContainer,
                              );
                            },
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 32),

                    // Group breakdown
                    const Align(
                      alignment: Alignment.centerLeft,
                      child: Text('Group Breakdown', style: AppTheme.titleMd),
                    ),
                    const SizedBox(height: 16),

                    ...groups.map((group) {
                      final pool = group.amount * group.totalMembers;
                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppTheme.surfaceLowest,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppTheme.surfaceHigh),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: AppTheme.primaryContainer.withAlpha(15),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Center(
                                child: Text(group.name[0].toUpperCase(), style: AppTheme.titleMd.copyWith(color: AppTheme.primaryContainer)),
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(group.name, style: AppTheme.titleMd.copyWith(fontSize: 14)),
                                  const SizedBox(height: 2),
                                  Text('${group.totalMembers} members · ₹${NumberFormat('#,###').format(group.amount)}/month', style: AppTheme.labelMd),
                                ],
                              ),
                            ),
                            Text('₹${NumberFormat('#,###').format(pool)}', style: AppTheme.titleMd.copyWith(fontSize: 14, color: const Color(0xFF059669))),
                          ],
                        ),
                      );
                    }),
                  ],
                );
              },
            ),
            const SizedBox(height: 80),
          ],
        ),
      ),
    );
  }

  Widget _buildReportCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surfaceLowest,
        borderRadius: BorderRadius.circular(16),
        boxShadow: AppTheme.ambientShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withAlpha(20),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(height: 12),
          Text(value, style: AppTheme.headlineSm.copyWith(fontSize: 20)),
          const SizedBox(height: 4),
          Text(title, style: AppTheme.labelMd),
        ],
      ),
    );
  }
}
