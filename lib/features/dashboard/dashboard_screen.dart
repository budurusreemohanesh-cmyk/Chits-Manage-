import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../core/providers/groups_provider.dart';
import '../../core/providers/mcp_providers.dart';
import '../../core/theme/app_theme.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final groupsAsync = ref.watch(groupsProvider);

    return SafeArea(
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Hello Header
              Text(_greeting(), style: AppTheme.bodyMd),
              const SizedBox(height: 4),
              const Text('Welcome to Chit', style: AppTheme.headlineSm),
              const SizedBox(height: 24),

              // Operational Status Card
              groupsAsync.when(
                loading: () => const Center(child: CircularProgressIndicator(color: AppTheme.secondaryContainer)),
                error: (err, stack) => Center(child: Text('$err', style: AppTheme.bodyMd.copyWith(color: Colors.red))),
                data: (groups) => _buildContent(context, ref, groups),
              ),

              const SizedBox(height: 80),
            ],
          ),
        ),
      ),
    );
  }

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good Morning,';
    if (hour < 17) return 'Good Afternoon,';
    return 'Good Evening,';
  }

  Widget _buildContent(BuildContext context, WidgetRef ref, List groups) {
    final dataService = ref.read(localDataProvider);
    final currentMonth = DateFormat('MMMM').format(DateTime.now());

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Operational Status Card
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppTheme.surfaceLowest,
            borderRadius: BorderRadius.circular(20),
            boxShadow: AppTheme.ambientShadow,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('OPERATIONAL STATUS', style: AppTheme.labelMd.copyWith(letterSpacing: 1.2)),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildStatBlock('Active Groups', '${groups.length}'),
                  FutureBuilder<double>(
                    future: dataService.totalContributions(),
                    builder: (context, snap) {
                      final total = snap.data ?? 0.0;
                      return _buildStatBlock('Total Contributions', '₹${NumberFormat('#,###').format(total)}');
                    },
                  ),
                ],
              ),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 20.0),
                child: Divider(color: AppTheme.surfaceHigh, height: 1),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('ACCOUNTING PERIOD', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: AppTheme.outlineVariant, letterSpacing: 1.1)),
                  Text(currentMonth, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppTheme.onBackground)),
                ],
              ),
              const SizedBox(height: 8),
              LinearProgressIndicator(
                value: DateTime.now().day / 30,
                backgroundColor: AppTheme.surfaceLow,
                color: AppTheme.primaryContainer,
                minHeight: 6,
                borderRadius: BorderRadius.circular(4),
              ),
            ],
          ),
        ),

        const SizedBox(height: 16),

        // Quick Actions
        Row(
          children: [
            Expanded(
              child: _buildQuickAction(
                context,
                icon: Icons.add_circle_outline_rounded,
                label: 'New Group',
                color: AppTheme.primaryContainer,
                onTap: () => context.push('/create_group'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildQuickAction(
                context,
                icon: Icons.groups_rounded,
                label: 'All Groups',
                color: const Color(0xFF2563EB),
                onTap: () => context.go('/groups'),
              ),
            ),
          ],
        ),

        const SizedBox(height: 32),

        const Text('Managed Chit Groups', style: AppTheme.titleMd),
        const SizedBox(height: 16),

        // Group List
        if (groups.isEmpty)
          Center(
            child: Padding(
              padding: const EdgeInsets.all(32.0),
              child: Column(
                children: [
                  Icon(Icons.account_balance_rounded, size: 64, color: AppTheme.outlineVariant.withAlpha(100)),
                  const SizedBox(height: 16),
                  Text(
                    'No groups active.\nCreate a new fund.',
                    textAlign: TextAlign.center,
                    style: AppTheme.titleMd.copyWith(color: AppTheme.outlineVariant),
                  ),
                ],
              ),
            ),
          )
        else
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: groups.length,
            separatorBuilder: (context, index) => const SizedBox(height: 16),
            itemBuilder: (context, index) {
              final group = groups[index];
              final totalPool = group.amount * group.totalMembers;

              return GestureDetector(
                onTap: () => context.push('/group/${group.id}'),
                onLongPress: () => _showDeleteDialog(context, ref, group.id!, group.name),
                child: _buildDarkGroupCard(
                  title: group.name,
                  poolAmount: NumberFormat('#,###').format(totalPool),
                  members: group.totalMembers.toString(),
                  duration: group.durationMonths,
                ),
              );
            },
          ),
      ],
    );
  }

  Widget _buildStatBlock(String title, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(value, style: AppTheme.headlineSm),
        const SizedBox(height: 4),
        Text(title, style: AppTheme.labelMd),
      ],
    );
  }

  Widget _buildQuickAction(BuildContext context, {required IconData icon, required String label, required Color color, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
        decoration: BoxDecoration(
          color: color.withAlpha(15),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withAlpha(40)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(width: 8),
            Text(label, style: TextStyle(color: color, fontSize: 13, fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }

  Widget _buildDarkGroupCard({required String title, required String poolAmount, required String members, required int duration}) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.primaryContainer,
        borderRadius: BorderRadius.circular(20),
        boxShadow: AppTheme.ambientShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(child: Text(title, style: AppTheme.titleMd.copyWith(color: AppTheme.onPrimary), overflow: TextOverflow.ellipsis)),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: AppTheme.secondaryContainer.withAlpha(25),
                  borderRadius: BorderRadius.circular(100),
                ),
                child: const Text('Active', style: TextStyle(color: AppTheme.secondaryContainer, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 0.5)),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              const Icon(Icons.account_balance_wallet_rounded, color: AppTheme.secondaryContainer, size: 16),
              const SizedBox(width: 8),
              Text('Pool: ₹$poolAmount', style: AppTheme.bodyMd.copyWith(color: AppTheme.onPrimary)),
              const Spacer(),
              const Icon(Icons.people_alt_rounded, color: AppTheme.outlineVariant, size: 16),
              const SizedBox(width: 8),
              Text('$members members', style: AppTheme.bodyMd.copyWith(color: AppTheme.outlineVariant)),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(Icons.calendar_month_rounded, color: AppTheme.outlineVariant, size: 14),
              const SizedBox(width: 8),
              Text('$duration months duration', style: AppTheme.bodyMd.copyWith(color: AppTheme.outlineVariant, fontSize: 12)),
            ],
          ),
        ],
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
                      'This will permanently delete all members, draws, and payments.',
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
