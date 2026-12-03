import 'package:chiguru_app_interface/core/widgets/chiguru_clay_kit.dart';
import 'package:chiguru_app_interface/features/dashboard/presentation/screens/patient_dashboard_screen.dart';
import 'package:chiguru_app_interface/features/features_hub/presentation/screens/features_hub_screen.dart';
import 'package:chiguru_app_interface/features/health_records/presentation/screens/health_records_screen.dart';
import 'package:chiguru_shared/chiguru_shared.dart';
import 'package:flutter/material.dart';

class PatientShellScreen extends StatefulWidget {
  const PatientShellScreen({super.key});

  @override
  State<PatientShellScreen> createState() => _PatientShellScreenState();
}

class _PatientShellScreenState extends State<PatientShellScreen> {
  int _selectedIndex = 1; // Default to Features Hub

  final List<Widget> _widgetOptions = <Widget>[
    const PatientDashboardScreen(),
    FeaturesHubScreen(),
    const HealthRecordsScreen(),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final dark = ChiguruClay.isDark(context);

    return ChiguruClayScaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: _widgetOptions,
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        minimum: const EdgeInsets.fromLTRB(16, 4, 16, 12),
        child: ChiguruClayCard(
          radius: 26,
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _ClayNavItem(
                icon: Icons.analytics_outlined,
                activeIcon: Icons.analytics_rounded,
                label: 'Dashboard',
                selected: _selectedIndex == 0,
                dark: dark,
                onTap: () => _onItemTapped(0),
              ),
              _ClayNavItem(
                icon: Icons.apps_outlined,
                activeIcon: Icons.apps_rounded,
                label: 'Features',
                selected: _selectedIndex == 1,
                dark: dark,
                onTap: () => _onItemTapped(1),
              ),
              _ClayNavItem(
                icon: Icons.folder_copy_outlined,
                activeIcon: Icons.folder_copy_rounded,
                label: 'Records',
                selected: _selectedIndex == 2,
                dark: dark,
                onTap: () => _onItemTapped(2),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ClayNavItem extends StatelessWidget {
  const _ClayNavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.selected,
    required this.dark,
    required this.onTap,
  });

  final IconData icon;
  final IconData activeIcon;
  final String label;
  final bool selected;
  final bool dark;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final activeColor = ChiguruTheme.emeraldPrimary;
    final inactiveColor = dark
        ? Colors.white.withValues(alpha: 0.62)
        : ChiguruTheme.inkSecondary;

    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOut,
          padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 10),
          decoration: selected
              ? ChiguruClay.insetWellDecoration(
                  context,
                  radius: 18,
                  tint: activeColor,
                )
              : null,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                selected ? activeIcon : icon,
                size: 21,
                color: selected ? activeColor : inactiveColor,
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                    color: selected ? activeColor : inactiveColor,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
