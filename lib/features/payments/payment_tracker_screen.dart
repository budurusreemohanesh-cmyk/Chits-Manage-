import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/providers/groups_provider.dart';
import '../../core/providers/members_provider.dart';
import '../../core/providers/payments_provider.dart';
import '../../core/providers/draws_history_provider.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/models/member.dart';

class PaymentTrackerScreen extends ConsumerWidget {
  final String groupId;

  const PaymentTrackerScreen({super.key, required this.groupId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final membersAsync = ref.watch(membersProvider(groupId));
    final currentMonthAsync = ref.watch(currentMonthProvider(groupId));
    final currentMonth = currentMonthAsync.value ?? 1;

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('Payment Tracker', style: AppTheme.headlineSm),
        backgroundColor: AppTheme.background,
        elevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(color: AppTheme.primaryContainer),
      ),
      body: SafeArea(
        child: membersAsync.when(
          loading: () => const Center(child: CircularProgressIndicator(color: AppTheme.secondaryContainer)),
          error: (err, _) => Center(child: Text('Error: $err', style: AppTheme.bodyMd.copyWith(color: Colors.red))),
          data: (members) {
            if (members.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.person_off_rounded, size: 64, color: AppTheme.outlineVariant.withAlpha(100)),
                    const SizedBox(height: 16),
                    Text('No members in this group', style: AppTheme.titleMd.copyWith(color: AppTheme.outlineVariant)),
                  ],
                ),
              );
            }

            return Column(
              children: [
                // Month Header
                Container(
                  margin: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryContainer,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('COLLECTION MONTH', style: AppTheme.labelMd.copyWith(color: AppTheme.outlineVariant, letterSpacing: 1.2)),
                          const SizedBox(height: 4),
                          Text('Month $currentMonth', style: const TextStyle(color: AppTheme.onPrimary, fontSize: 24, fontWeight: FontWeight.bold)),
                        ],
                      ),
                      _buildPaymentSummary(ref, members, currentMonth),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // Member Payment List
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Member Payments', style: AppTheme.titleMd),
                      Text('Tap to toggle', style: AppTheme.labelMd),
                    ],
                  ),
                ),
                const SizedBox(height: 12),

                Expanded(
                  child: _MemberPaymentList(
                    groupId: groupId,
                    members: members,
                    currentMonth: currentMonth,
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildPaymentSummary(WidgetRef ref, List<Member> members, int currentMonth) {
    final paymentsAsync = ref.watch(paymentsByMonthProvider((groupId: groupId, month: currentMonth)));
    return paymentsAsync.when(
      loading: () => const SizedBox.shrink(),
      error: (_, _) => const SizedBox.shrink(),
      data: (payments) {
        final paidCount = payments.where((p) => p.isPaid).length;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text('$paidCount / ${members.length}', style: const TextStyle(color: AppTheme.secondaryContainer, fontSize: 28, fontWeight: FontWeight.bold)),
            const SizedBox(height: 2),
            Text('Collected', style: AppTheme.labelMd.copyWith(color: AppTheme.outlineVariant)),
          ],
        );
      },
    );
  }
}

class _MemberPaymentList extends ConsumerWidget {
  final String groupId;
  final List<Member> members;
  final int currentMonth;

  const _MemberPaymentList({
    required this.groupId,
    required this.members,
    required this.currentMonth,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final paymentsAsync = ref.watch(paymentsByMonthProvider((groupId: groupId, month: currentMonth)));
    final groupsAsync = ref.watch(groupsProvider);
    final group = groupsAsync.value?.firstWhere((g) => g.id == groupId, orElse: () => groupsAsync.value!.first);
    final contributionAmount = group?.amount ?? 0;

    return paymentsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator(color: AppTheme.secondaryContainer)),
      error: (err, _) => Center(child: Text('$err')),
      data: (payments) {
        final paidMemberIds = payments.where((p) => p.isPaid).map((p) => p.memberId).toSet();

        return ListView.separated(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          itemCount: members.length,
          separatorBuilder: (_, _) => const SizedBox(height: 10),
          itemBuilder: (context, index) {
            final m = members[index];
            final isPaid = paidMemberIds.contains(m.id);

            return GestureDetector(
              onTap: () {
                ref.read(paymentsActionProvider.notifier).togglePayment(
                  groupId: groupId,
                  memberId: m.id!,
                  monthNumber: currentMonth,
                  amount: contributionAmount,
                  isPaid: !isPaid,
                );
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: isPaid ? const Color(0xFFF0FDF4) : AppTheme.surfaceLowest,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: isPaid ? const Color(0xFFBBF7D0) : AppTheme.surfaceHigh,
                    width: isPaid ? 1.5 : 1,
                  ),
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 20,
                      backgroundColor: isPaid ? const Color(0xFF86EFAC) : AppTheme.surfaceLow,
                      child: isPaid
                          ? const Icon(Icons.check_rounded, color: Color(0xFF166534), size: 20)
                          : Text(m.name[0].toUpperCase(), style: AppTheme.titleMd.copyWith(fontSize: 16)),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(m.name, style: AppTheme.titleMd.copyWith(fontSize: 15)),
                          const SizedBox(height: 2),
                          Text(
                            isPaid ? 'Payment received' : 'Pending collection',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                              color: isPaid ? const Color(0xFF166534) : const Color(0xFF991B1B),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      '₹${contributionAmount.toStringAsFixed(0)}',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: isPaid ? const Color(0xFF166534) : AppTheme.onBackground,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}
