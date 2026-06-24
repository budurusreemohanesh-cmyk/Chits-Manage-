import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../theme/app_theme.dart';

class MainScaffold extends StatelessWidget {
  final Widget child;

  const MainScaffold({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final String location = GoRouterState.of(context).uri.path;
    int currentIndex = 0;
    if (location.startsWith('/groups')) currentIndex = 1;
    if (location.startsWith('/reports')) currentIndex = 2;
    if (location.startsWith('/profile')) currentIndex = 3;

    return Scaffold(
      backgroundColor: AppTheme.background,
      body: child,
      floatingActionButton: Container(
        height: 56,
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: FloatingActionButton.extended(
          onPressed: () => context.push('/create_group'),
          backgroundColor: AppTheme.primaryContainer,
          elevation: 4,
          icon: const Icon(Icons.add_circle_outline, color: Colors.white),
          label: const Text('Create', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: BottomAppBar(
        color: AppTheme.surfaceLowest,
        shape: const CircularNotchedRectangle(),
        notchMargin: 8.0,
        child: Container(
          height: 60,
          padding: const EdgeInsets.symmetric(horizontal: 8.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildTabItem(
                context,
                icon: Icons.home_rounded,
                label: 'Home',
                isSelected: currentIndex == 0,
                onTap: () => context.go('/'),
              ),
              _buildTabItem(
                context,
                icon: Icons.groups_rounded,
                label: 'Groups',
                isSelected: currentIndex == 1,
                onTap: () => context.go('/groups'),
              ),
              const SizedBox(width: 48), // Space for FAB
              _buildTabItem(
                context,
                icon: Icons.insert_chart_rounded,
                label: 'Reports',
                isSelected: currentIndex == 2,
                onTap: () => context.go('/reports'),
              ),
              _buildTabItem(
                context,
                icon: Icons.person_rounded,
                label: 'Profile',
                isSelected: currentIndex == 3,
                onTap: () => context.go('/profile'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTabItem(BuildContext context, {required IconData icon, required String label, required bool isSelected, required VoidCallback onTap}) {
    final color = isSelected ? AppTheme.primaryContainer : Colors.grey.shade400;
    return InkWell(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: 26),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 10,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
            ),
          )
        ],
      ),
    );
  }
}
