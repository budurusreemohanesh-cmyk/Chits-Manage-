import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/providers/groups_provider.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/models/group.dart';

class CreateGroupScreen extends ConsumerStatefulWidget {
  const CreateGroupScreen({super.key});

  @override
  ConsumerState<CreateGroupScreen> createState() => _CreateGroupScreenState();
}

class _CreateGroupScreenState extends ConsumerState<CreateGroupScreen> {
  final _nameController = TextEditingController();
  final _amountController = TextEditingController();
  final _membersController = TextEditingController(text: '10');
  final _durationController = TextEditingController(text: '10');

  Future<void> _submit() async {
    final name = _nameController.text.trim();
    final amount = double.tryParse(_amountController.text) ?? 0;
    final members = int.tryParse(_membersController.text) ?? 0;
    final duration = int.tryParse(_durationController.text) ?? 0;
    
    if (name.isEmpty || amount <= 0 || members <= 0 || duration <= 0) return;

    final group = Group(
      name: name,
      amount: amount,
      totalMembers: members,
      durationMonths: duration,
    );

    await ref.read(groupsProvider.notifier).createGroup(group);
    if (mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.only(top: 60, left: 24, right: 24, bottom: 32),
            decoration: const BoxDecoration(
              color: AppTheme.primaryContainer,
              borderRadius: BorderRadius.only(bottomLeft: Radius.circular(32), bottomRight: Radius.circular(32)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GestureDetector(
                  onTap: () => context.pop(),
                  child: const Icon(Icons.arrow_back_ios_new_rounded, color: AppTheme.onPrimary, size: 20),
                ),
                const SizedBox(height: 32),
                Text('NEW FUND CREATION', style: AppTheme.labelMd.copyWith(color: AppTheme.secondaryContainer, letterSpacing: 1.5, fontSize: 10, fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                Text('Group Setup', style: AppTheme.displayMd.copyWith(color: AppTheme.onPrimary, fontSize: 32)),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  _buildInputField(label: 'Group Name', controller: _nameController, icon: Icons.badge_rounded),
                  const SizedBox(height: 16),
                  _buildInputField(label: 'Total Pool Amount', controller: _amountController, icon: Icons.attach_money_rounded, isNumber: true),
                  const SizedBox(height: 16),
                  _buildInputField(label: 'Member Count', controller: _membersController, icon: Icons.people_alt_rounded, isNumber: true),
                  const SizedBox(height: 16),
                  _buildInputField(label: 'Duration (Months)', controller: _durationController, icon: Icons.calendar_month_rounded, isNumber: true),
                  
                  const SizedBox(height: 48),
                  
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primaryContainer,
                        padding: const EdgeInsets.symmetric(vertical: 20),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        elevation: 4,
                        shadowColor: AppTheme.primaryContainer.withAlpha(100),
                      ),
                      onPressed: _submit,
                      child: const Text(
                        'Create Group',
                        style: TextStyle(color: AppTheme.onPrimary, fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInputField({required String label, required TextEditingController controller, required IconData icon, bool isNumber = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: AppTheme.surfaceLowest,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.surfaceHigh),
        boxShadow: [
          BoxShadow(color: AppTheme.primaryContainer.withAlpha(5), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: TextField(
        controller: controller,
        keyboardType: isNumber ? TextInputType.number : TextInputType.text,
        style: AppTheme.bodyMd.copyWith(fontWeight: FontWeight.w600, color: AppTheme.primaryContainer),
        decoration: InputDecoration(
          icon: Icon(icon, color: AppTheme.outlineVariant, size: 24),
          labelText: label,
          labelStyle: AppTheme.labelMd,
          border: InputBorder.none,
        ),
      ),
    );
  }
}
