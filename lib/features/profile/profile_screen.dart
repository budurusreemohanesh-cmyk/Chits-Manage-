import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/providers/mcp_providers.dart';
import '../../core/providers/groups_provider.dart';
import '../../core/theme/app_theme.dart';

// Profile state providers
final profileNameProvider = FutureProvider<String>((ref) async {
  return ref.watch(localDataProvider).getProfileName();
});

final notificationsEnabledProvider = FutureProvider<bool>((ref) async {
  return ref.watch(localDataProvider).getNotificationsEnabled();
});

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  @override
  Widget build(BuildContext context) {
    final profileNameAsync = ref.watch(profileNameProvider);
    final notificationsAsync = ref.watch(notificationsEnabledProvider);
    final groupsAsync = ref.watch(groupsProvider);
    
    final profileName = profileNameAsync.value ?? 'Chit Admin';
    final notificationsEnabled = notificationsAsync.value ?? true;
    final groupCount = groupsAsync.value?.length ?? 0;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Profile', style: AppTheme.headlineSm),
            const SizedBox(height: 32),

            // Profile Avatar
            Center(
              child: Column(
                children: [
                  GestureDetector(
                    onTap: () => _editName(context, profileName),
                    child: Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        color: AppTheme.primaryContainer,
                        shape: BoxShape.circle,
                        boxShadow: AppTheme.ambientShadow,
                      ),
                      child: Center(
                        child: Text(
                          profileName.isNotEmpty ? profileName[0].toUpperCase() : 'A',
                          style: const TextStyle(color: AppTheme.onPrimary, fontSize: 32, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  GestureDetector(
                    onTap: () => _editName(context, profileName),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(profileName, style: AppTheme.titleMd),
                        const SizedBox(width: 8),
                        const Icon(Icons.edit_rounded, color: AppTheme.outlineVariant, size: 16),
                      ],
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text('Administrator', style: AppTheme.bodyMd.copyWith(color: AppTheme.outlineVariant)),
                ],
              ),
            ),

            const SizedBox(height: 32),

            // Stats
            Row(
              children: [
                Expanded(child: _buildProfileStat('Groups', '$groupCount', Icons.groups_rounded)),
                const SizedBox(width: 12),
                Expanded(child: _buildProfileStat('Role', 'Admin', Icons.admin_panel_settings_rounded)),
              ],
            ),

            const SizedBox(height: 32),

            // Settings Section
            const Text('SETTINGS', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: AppTheme.outlineVariant, letterSpacing: 1.5)),
            const SizedBox(height: 16),

            // Notifications toggle
            _buildToggleTile(
              icon: Icons.notifications_rounded,
              title: 'Notifications',
              subtitle: notificationsEnabled ? 'Alerts enabled' : 'Alerts disabled',
              value: notificationsEnabled,
              onChanged: (val) async {
                await ref.read(localDataProvider).setNotificationsEnabled(val);
                ref.invalidate(notificationsEnabledProvider);
              },
            ),

            // Edit name
            _buildActionTile(
              icon: Icons.badge_rounded,
              title: 'Display Name',
              subtitle: profileName,
              onTap: () => _editName(context, profileName),
            ),

            // Language
            _buildActionTile(
              icon: Icons.language_rounded,
              title: 'Language',
              subtitle: 'English',
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Only English is available currently')),
                );
              },
            ),

            const SizedBox(height: 24),
            const Text('DATA', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: AppTheme.outlineVariant, letterSpacing: 1.5)),
            const SizedBox(height: 16),

            _buildActionTile(
              icon: Icons.delete_sweep_rounded,
              title: 'Clear All Data',
              subtitle: 'Reset app to fresh state',
              isDestructive: true,
              onTap: () => _showClearDataDialog(context),
            ),

            const SizedBox(height: 24),
            const Text('ABOUT', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: AppTheme.outlineVariant, letterSpacing: 1.5)),
            const SizedBox(height: 16),

            _buildActionTile(
              icon: Icons.info_outline_rounded,
              title: 'About Chit App',
              subtitle: 'Version 1.0.0',
              onTap: () {
                showAboutDialog(
                  context: context,
                  applicationName: 'Chit Fund Manager',
                  applicationVersion: '1.0.0',
                  applicationLegalese: '© 2025 Chit App',
                  children: [
                    const SizedBox(height: 16),
                    const Text('A modern chit fund management application. Manage groups, track payments, conduct draws, and view history.'),
                  ],
                );
              },
            ),

            _buildActionTile(
              icon: Icons.help_outline_rounded,
              title: 'How to Use',
              subtitle: 'Quick guide',
              onTap: () => _showHowToUse(context),
            ),

            const SizedBox(height: 80),
          ],
        ),
      ),
    );
  }

  void _editName(BuildContext context, String currentName) {
    final controller = TextEditingController(text: currentName);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.surfaceLowest,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Edit Display Name', style: AppTheme.titleMd),
        content: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          decoration: BoxDecoration(
            color: AppTheme.surfaceLow,
            borderRadius: BorderRadius.circular(12),
          ),
          child: TextField(
            controller: controller,
            autofocus: true,
            style: AppTheme.bodyMd.copyWith(fontWeight: FontWeight.w600),
            decoration: const InputDecoration(
              icon: Icon(Icons.person_rounded, color: AppTheme.outlineVariant),
              border: InputBorder.none,
              hintText: 'Your name',
            ),
          ),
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
            onPressed: () async {
              final name = controller.text.trim();
              if (name.isNotEmpty) {
                await ref.read(localDataProvider).setProfileName(name);
                ref.invalidate(profileNameProvider);
              }
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('Save', style: TextStyle(color: AppTheme.onPrimary, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  void _showClearDataDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.surfaceLowest,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Clear All Data', style: AppTheme.titleMd),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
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
                      'This will permanently delete ALL groups, members, draws, payments, and profile data. This cannot be undone.',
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
            onPressed: () async {
              await ref.read(localDataProvider).clearAllData();
              ref.invalidate(groupsProvider);
              ref.invalidate(profileNameProvider);
              ref.invalidate(notificationsEnabledProvider);
              if (ctx.mounted) Navigator.pop(ctx);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('All data cleared. Restart app for fresh seed data.', style: TextStyle(color: Colors.white)),
                    backgroundColor: Color(0xFF991B1B),
                  ),
                );
              }
            },
            child: const Text('Clear Everything', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  void _showHowToUse(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.surfaceLowest,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('How to Use', style: AppTheme.titleMd),
        content: const SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _HowToStep(number: '1', title: 'Create a Group', desc: 'Tap the Create button to start a new chit fund group.'),
              _HowToStep(number: '2', title: 'Add Members', desc: 'Open a group and tap "Add" to register members.'),
              _HowToStep(number: '3', title: 'Track Payments', desc: 'Tap Payments to toggle paid/unpaid per member.'),
              _HowToStep(number: '4', title: 'Run a Draw', desc: 'Tap Draw to randomly select a winner from eligible members.'),
              _HowToStep(number: '5', title: 'View History', desc: 'Check past draws and winners in Draw History.'),
              _HowToStep(number: '6', title: 'Delete Groups', desc: 'Long press any group card to delete it.'),
            ],
          ),
        ),
        actions: [
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryContainer,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Got it!', style: TextStyle(color: AppTheme.onPrimary, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileStat(String title, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surfaceLowest,
        borderRadius: BorderRadius.circular(16),
        boxShadow: AppTheme.ambientShadow,
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppTheme.primaryContainer.withAlpha(15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: AppTheme.primaryContainer, size: 20),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(value, style: AppTheme.titleMd.copyWith(fontSize: 18)),
              Text(title, style: AppTheme.labelMd),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildToggleTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surfaceLowest,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.surfaceHigh),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppTheme.surfaceLow,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: AppTheme.primaryContainer, size: 20),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTheme.titleMd.copyWith(fontSize: 14)),
                const SizedBox(height: 2),
                Text(subtitle, style: AppTheme.labelMd),
              ],
            ),
          ),
          Switch(
            value: value,
            activeThumbColor: AppTheme.onPrimary,
            activeTrackColor: AppTheme.secondaryContainer,
            inactiveThumbColor: AppTheme.outlineVariant,
            inactiveTrackColor: AppTheme.surfaceLow,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }

  Widget _buildActionTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    bool isDestructive = false,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isDestructive ? const Color(0xFFFEF2F2) : AppTheme.surfaceLowest,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: isDestructive ? const Color(0xFFFECACA) : AppTheme.surfaceHigh),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: isDestructive ? const Color(0xFFFCA5A5) : AppTheme.surfaceLow,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: isDestructive ? const Color(0xFF991B1B) : AppTheme.primaryContainer, size: 20),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppTheme.titleMd.copyWith(fontSize: 14, color: isDestructive ? const Color(0xFF991B1B) : AppTheme.onBackground)),
                  const SizedBox(height: 2),
                  Text(subtitle, style: AppTheme.labelMd),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: isDestructive ? const Color(0xFF991B1B) : AppTheme.outlineVariant, size: 20),
          ],
        ),
      ),
    );
  }
}

class _HowToStep extends StatelessWidget {
  final String number;
  final String title;
  final String desc;

  const _HowToStep({required this.number, required this.title, required this.desc});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: AppTheme.primaryContainer,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Center(
              child: Text(number, style: const TextStyle(color: AppTheme.onPrimary, fontSize: 14, fontWeight: FontWeight.bold)),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTheme.titleMd.copyWith(fontSize: 14)),
                const SizedBox(height: 2),
                Text(desc, style: AppTheme.labelMd.copyWith(fontSize: 12)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
