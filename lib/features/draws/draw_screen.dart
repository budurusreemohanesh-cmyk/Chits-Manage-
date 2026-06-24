import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/providers/draw_provider.dart';
import '../../core/providers/members_provider.dart';
import '../../core/providers/groups_provider.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/models/member.dart';
import 'package:intl/intl.dart';

class DrawScreen extends ConsumerStatefulWidget {
  final String groupId;

  const DrawScreen({super.key, required this.groupId});

  @override
  ConsumerState<DrawScreen> createState() => _DrawScreenState();
}

class _DrawScreenState extends ConsumerState<DrawScreen> with SingleTickerProviderStateMixin {
  bool _isSpinning = false;
  String _currentSpinName = '...';
  Timer? _spinTimer;
  Member? _localWinner;
  late AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _spinTimer?.cancel();
    _pulseController.dispose();
    super.dispose();
  }

  void _executeDraw(List<Member> members) async {
    final eligible = members.where((m) => !m.hasReceived).toList();
    if (eligible.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No eligible members. All have already received.')),
      );
      return;
    }

    setState(() {
      _isSpinning = true;
      _localWinner = null;
    });

    final random = Random();
    _spinTimer = Timer.periodic(const Duration(milliseconds: 80), (timer) {
      if (!mounted) return;
      setState(() {
        _currentSpinName = eligible[random.nextInt(eligible.length)].name;
      });
    });

    try {
      await ref.read(drawProvider.notifier).generateWinner(groupId: widget.groupId);
      await Future.delayed(const Duration(milliseconds: 2500));

      if (!mounted) return;

      final actualWinner = ref.read(drawProvider).value;
      _spinTimer?.cancel();

      setState(() {
        _isSpinning = false;
        _localWinner = actualWinner;
      });
    } catch (e) {
      _spinTimer?.cancel();
      if (!mounted) return;
      setState(() {
        _isSpinning = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Draw Failed: $e', style: const TextStyle(color: Colors.white))));
    }
  }

  @override
  Widget build(BuildContext context) {
    final membersAsync = ref.watch(membersProvider(widget.groupId));
    final groupsAsync = ref.watch(groupsProvider);
    final group = groupsAsync.value?.firstWhere((g) => g.id == widget.groupId, orElse: () => groupsAsync.value!.first);
    final totalPool = (group?.amount ?? 0) * (group?.totalMembers ?? 0);

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('Lucky Draw', style: AppTheme.headlineSm),
        backgroundColor: AppTheme.background,
        elevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(color: AppTheme.primaryContainer),
      ),
      body: SafeArea(
        child: membersAsync.when(
          loading: () => const Center(child: CircularProgressIndicator(color: AppTheme.secondaryContainer)),
          error: (err, stack) => Center(child: Text('Failed to load: $err', style: AppTheme.bodyMd.copyWith(color: Colors.red))),
          data: (members) {
            final eligibleCount = members.where((m) => !m.hasReceived).length;

            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Info Bar
                  if (_localWinner == null && !_isSpinning)
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppTheme.surfaceLowest,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppTheme.surfaceHigh),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Prize Pool', style: AppTheme.labelMd),
                              const SizedBox(height: 4),
                              Text('₹${NumberFormat('#,###').format(totalPool)}', style: AppTheme.headlineSm),
                            ],
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text('Eligible', style: AppTheme.labelMd),
                              const SizedBox(height: 4),
                              Text('$eligibleCount / ${members.length}', style: AppTheme.headlineSm),
                            ],
                          ),
                        ],
                      ),
                    ),

                  const Spacer(),

                  // Spinning State
                  if (_isSpinning)
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        AnimatedBuilder(
                          animation: _pulseController,
                          builder: (context, child) {
                            return Transform.scale(
                              scale: 1.0 + (_pulseController.value * 0.1),
                              child: const Icon(Icons.casino_rounded, size: 48, color: AppTheme.secondaryContainer),
                            );
                          },
                        ),
                        const SizedBox(height: 32),
                        Text('GENERATING WINNER...', style: AppTheme.labelMd.copyWith(letterSpacing: 2, color: AppTheme.secondaryContainer)),
                        const SizedBox(height: 16),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(vertical: 32),
                          decoration: BoxDecoration(
                            color: AppTheme.primaryContainer,
                            borderRadius: BorderRadius.circular(24),
                            boxShadow: [BoxShadow(color: AppTheme.primaryContainer.withAlpha(50), blurRadius: 40, offset: const Offset(0, 20))],
                          ),
                          child: Text(
                            _currentSpinName,
                            textAlign: TextAlign.center,
                            style: AppTheme.displayMd.copyWith(color: AppTheme.onPrimary, fontSize: 36),
                          ),
                        ),
                      ],
                    ),

                  // Winner Confirmed
                  if (_localWinner != null && !_isSpinning)
                    _buildWinnerCard(_localWinner!, totalPool),

                  // Standby State
                  if (_localWinner == null && !_isSpinning)
                    Column(
                      children: [
                        Icon(Icons.casino_rounded, size: 100, color: AppTheme.surfaceHigh),
                        const SizedBox(height: 24),
                        Text('Ready to Draw', style: AppTheme.headlineSm.copyWith(color: AppTheme.outlineVariant)),
                        const SizedBox(height: 8),
                        Text(eligibleCount > 0 ? '$eligibleCount eligible members' : 'No eligible members', style: AppTheme.labelMd),
                      ],
                    ),

                  const Spacer(),

                  // Actions
                  if (_localWinner == null && !_isSpinning)
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: eligibleCount > 0 ? AppTheme.primaryContainer : AppTheme.surfaceHigh,
                        padding: const EdgeInsets.symmetric(vertical: 20),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        elevation: eligibleCount > 0 ? 4 : 0,
                      ),
                      onPressed: eligibleCount > 0 ? () => _executeDraw(members) : null,
                      child: Text(
                        'EXECUTE RANDOM DRAW',
                        style: AppTheme.labelMd.copyWith(
                          color: eligibleCount > 0 ? AppTheme.onPrimary : AppTheme.outlineVariant,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.5,
                        ),
                      ),
                    ),

                  if (_localWinner != null && !_isSpinning)
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.secondaryContainer,
                        padding: const EdgeInsets.symmetric(vertical: 20),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        elevation: 0,
                      ),
                      onPressed: () => context.pop(),
                      child: Text(
                        'DONE',
                        style: AppTheme.labelMd.copyWith(color: AppTheme.onSecondaryContainer, fontWeight: FontWeight.bold, letterSpacing: 1.5),
                      ),
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildWinnerCard(Member winner, double totalPool) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: AppTheme.primaryContainer,
        borderRadius: BorderRadius.circular(32),
        boxShadow: [
          BoxShadow(color: AppTheme.secondaryContainer.withAlpha(50), blurRadius: 60, offset: const Offset(0, 20))
        ],
        border: Border.all(color: AppTheme.secondaryContainer.withAlpha(100), width: 1),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: AppTheme.secondaryContainer.withAlpha(30), shape: BoxShape.circle),
            child: const Icon(Icons.emoji_events_rounded, color: AppTheme.secondaryContainer, size: 48),
          ),
          const SizedBox(height: 24),
          Text('CONFIRMED WINNER', style: AppTheme.labelMd.copyWith(color: AppTheme.secondaryContainer, letterSpacing: 2, fontSize: 10)),
          const SizedBox(height: 8),
          Text(winner.name, textAlign: TextAlign.center, style: AppTheme.displayMd.copyWith(color: AppTheme.onPrimary, fontSize: 36)),
          const SizedBox(height: 32),
          const Divider(color: AppTheme.outlineVariant, height: 1),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Prize Pool', style: AppTheme.labelMd.copyWith(color: AppTheme.outlineVariant)),
                  const SizedBox(height: 4),
                  Text('₹${NumberFormat('#,###').format(totalPool)}', style: AppTheme.titleMd.copyWith(color: AppTheme.onPrimary)),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text('Status', style: AppTheme.labelMd.copyWith(color: AppTheme.outlineVariant)),
                  const SizedBox(height: 4),
                  Text('Confirmed ✓', style: AppTheme.titleMd.copyWith(color: AppTheme.secondaryContainer)),
                ],
              ),
            ],
          )
        ],
      ),
    );
  }
}
