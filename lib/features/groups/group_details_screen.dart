import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../core/providers/groups_provider.dart';
import '../../core/providers/members_provider.dart';
import '../../core/providers/draws_history_provider.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/models/member.dart';

class GroupDetailsScreen extends ConsumerStatefulWidget {
  final String groupId;

  const GroupDetailsScreen({super.key, required this.groupId});

  @override
  ConsumerState<GroupDetailsScreen> createState() => _GroupDetailsScreenState();
}

class _GroupDetailsScreenState extends ConsumerState<GroupDetailsScreen> {
  @override
  Widget build(BuildContext context) {
    final groupsAsync = ref.watch(groupsProvider);
    final group = groupsAsync.value?.firstWhere((g) => g.id == widget.groupId, orElse: () => groupsAsync.value!.first);
    final membersAsync = ref.watch(membersProvider(widget.groupId));
    final currentMonthAsync = ref.watch(currentMonthProvider(widget.groupId));
    final drawsAsync = ref.watch(drawsHistoryProvider(widget.groupId));

    final currentMonth = currentMonthAsync.value ?? 1;

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: Text(group?.name ?? 'Group Details', style: AppTheme.titleMd),
        backgroundColor: AppTheme.surfaceLowest,
        elevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(color: AppTheme.primaryContainer),
        actions: [
          IconButton(icon: const Icon(Icons.history_rounded), onPressed: () => context.push('/history/${widget.groupId}')),
          IconButton(icon: const Icon(Icons.account_balance_wallet_rounded), onPressed: () => context.push('/payment/${widget.groupId}')),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Stats Blocks
                    Row(
                      children: [
                        Expanded(child: _buildStatBlock('Current Month', '$currentMonth / ${group?.durationMonths ?? '-'}')),
                        const SizedBox(width: 16),
                        Expanded(child: _buildStatBlock('Pool Amount', '₹${NumberFormat('#,###').format((group?.amount ?? 0) * (group?.totalMembers ?? 0))}')),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Monthly contribution info
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: AppTheme.primaryContainer,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Monthly Contribution', style: AppTheme.labelMd.copyWith(color: AppTheme.outlineVariant)),
                              const SizedBox(height: 4),
                              Text('₹${NumberFormat('#,###').format(group?.amount ?? 0)} / member', style: const TextStyle(color: AppTheme.onPrimary, fontSize: 18, fontWeight: FontWeight.bold)),
                            ],
                          ),
                          const Icon(Icons.account_balance_wallet_rounded, color: AppTheme.secondaryContainer, size: 32),
                        ],
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Draw history summary
                    drawsAsync.when(
                      loading: () => const SizedBox.shrink(),
                      error: (_, _) => const SizedBox.shrink(),
                      data: (draws) {
                        if (draws.isEmpty) return const SizedBox.shrink();
                        return Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF0FDF4),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: const Color(0xFFBBF7D0)),
                          ),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: const BoxDecoration(color: Color(0xFF86EFAC), shape: BoxShape.circle),
                                child: const Icon(Icons.emoji_events_rounded, color: Color(0xFF166534), size: 20),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Text('${draws.length} draw(s) completed', style: const TextStyle(color: Color(0xFF166534), fontSize: 13, fontWeight: FontWeight.bold)),
                              ),
                              GestureDetector(
                                onTap: () => context.push('/history/${widget.groupId}'),
                                child: const Icon(Icons.arrow_forward_ios_rounded, color: Color(0xFF166534), size: 14),
                              ),
                            ],
                          ),
                        );
                      },
                    ),

                    const SizedBox(height: 32),

                    // Member Registry Header + Add Button
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Member Registry', style: AppTheme.titleMd),
                        GestureDetector(
                          onTap: () => _showAddMemberDialog(context),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: AppTheme.primaryContainer,
                              borderRadius: BorderRadius.circular(100),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.person_add_rounded, color: AppTheme.onPrimary, size: 14),
                                SizedBox(width: 4),
                                Text('Add', style: TextStyle(color: AppTheme.onPrimary, fontSize: 11, fontWeight: FontWeight.bold)),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    membersAsync.when(
                      loading: () => const Center(child: CircularProgressIndicator(color: AppTheme.secondaryContainer)),
                      error: (err, stack) => Center(child: Text('Error: $err', style: AppTheme.bodyMd.copyWith(color: Colors.red))),
                      data: (members) {
                        if (members.isEmpty) {
                          return Center(
                            child: Padding(
                              padding: const EdgeInsets.all(24.0),
                              child: Column(
                                children: [
                                  Icon(Icons.person_off_rounded, size: 48, color: AppTheme.outlineVariant.withAlpha(100)),
                                  const SizedBox(height: 12),
                                  Text('No members yet', style: AppTheme.bodyMd.copyWith(color: AppTheme.outlineVariant)),
                                ],
                              ),
                            ),
                          );
                        }
                        return ListView.separated(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: members.length,
                          separatorBuilder: (context, index) => const SizedBox(height: 12),
                          itemBuilder: (context, index) {
                            final m = members[index];
                            return _buildMemberRow(m);
                          },
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),

            // Bottom CTA
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: AppTheme.surfaceLowest,
                boxShadow: [BoxShadow(color: Colors.black.withAlpha(10), blurRadius: 20, offset: const Offset(0, -10))],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.secondaryContainer,
                        padding: const EdgeInsets.symmetric(vertical: 18),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        elevation: 0,
                      ),
                      onPressed: () => context.push('/payment/${widget.groupId}'),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.payments_rounded, color: AppTheme.onSecondaryContainer, size: 18),
                          SizedBox(width: 8),
                          Text('Payments', style: TextStyle(color: AppTheme.onSecondaryContainer, fontSize: 14, fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primaryContainer,
                        padding: const EdgeInsets.symmetric(vertical: 18),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        elevation: 4,
                      ),
                      onPressed: () => context.push('/draw/${widget.groupId}'),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.casino_rounded, color: AppTheme.onPrimary, size: 18),
                          SizedBox(width: 8),
                          Text('Draw', style: TextStyle(color: AppTheme.onPrimary, fontSize: 14, fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showAddMemberDialog(BuildContext context) {
    final nameController = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.surfaceLowest,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Add Member', style: AppTheme.titleMd),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              decoration: BoxDecoration(
                color: AppTheme.surfaceLow,
                borderRadius: BorderRadius.circular(12),
              ),
              child: TextField(
                controller: nameController,
                style: AppTheme.bodyMd.copyWith(fontWeight: FontWeight.w600),
                decoration: InputDecoration(
                  icon: const Icon(Icons.person_rounded, color: AppTheme.outlineVariant),
                  labelText: 'Member Name',
                  labelStyle: AppTheme.labelMd,
                  border: InputBorder.none,
                ),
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
              backgroundColor: AppTheme.primaryContainer,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: () {
              final name = nameController.text.trim();
              if (name.isEmpty) return;
              final member = Member(
                groupId: widget.groupId,
                name: name,
                userId: '',
                joinedAt: DateTime.now(),
              );
              ref.read(membersActionProvider.notifier).addMember(widget.groupId, member);
              Navigator.pop(ctx);
            },
            child: const Text('Add', style: TextStyle(color: AppTheme.onPrimary, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Widget _buildStatBlock(String title, String value) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surfaceLowest,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.surfaceHigh),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: AppTheme.labelMd),
          const SizedBox(height: 8),
          Text(value, style: AppTheme.headlineSm),
        ],
      ),
    );
  }

  Widget _buildMemberRow(Member m) {
    return Dismissible(
      key: Key(m.id ?? m.name),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
          color: const Color(0xFFFEE2E2),
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Icon(Icons.delete_rounded, color: Color(0xFF991B1B)),
      ),
      confirmDismiss: (_) async {
        return await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Remove Member'),
            content: Text('Remove ${m.name} from this group?'),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
              TextButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text('Remove', style: TextStyle(color: Colors.red)),
              ),
            ],
          ),
        ) ?? false;
      },
      onDismissed: (_) {
        ref.read(membersActionProvider.notifier).removeMember(widget.groupId, m.id!);
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppTheme.surfaceLowest,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppTheme.surfaceHigh),
        ),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: m.hasReceived ? AppTheme.secondaryContainer.withAlpha(30) : AppTheme.surfaceLow,
              child: Text(
                m.name.isNotEmpty ? m.name[0].toUpperCase() : '?',
                style: AppTheme.titleMd.copyWith(
                  color: m.hasReceived ? AppTheme.onSecondaryContainer : AppTheme.onBackground,
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(m.name, style: AppTheme.titleMd.copyWith(fontSize: 16)),
                  const SizedBox(height: 4),
                  Text(DateFormat('MMM dd, yyyy').format(m.joinedAt), style: AppTheme.labelMd),
                ],
              ),
            ),
            if (m.hasReceived)
              _buildBadge('Won Draw', AppTheme.secondaryContainer.withAlpha(30), AppTheme.onSecondaryContainer)
            else
              _buildBadge('Eligible', const Color(0xFFDCFCE7), const Color(0xFF166534)),
          ],
        ),
      ),
    );
  }

  Widget _buildBadge(String text, Color bg, Color fg) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(100)),
      child: Text(text, style: TextStyle(color: fg, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 0.5)),
    );
  }
}
