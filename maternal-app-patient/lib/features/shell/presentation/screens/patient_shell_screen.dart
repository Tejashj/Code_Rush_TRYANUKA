import 'package:flutter/material.dart';
import 'package:chiguru_app_interface/features/dashboard/presentation/screens/patient_dashboard_screen.dart';
import 'package:chiguru_app_interface/features/features_hub/presentation/screens/features_hub_screen.dart';
import 'package:chiguru_app_interface/features/health_records/presentation/screens/health_records_screen.dart';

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
    final theme = Theme.of(context);

    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: _widgetOptions,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: theme.colorScheme.primary.withOpacity(0.3),
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: BottomNavigationBar(
          backgroundColor: theme.colorScheme.primary,
          elevation: 0,
          items: const <BottomNavigationBarItem>[
            BottomNavigationBarItem(
              icon: Icon(Icons.analytics_outlined),
              activeIcon: Icon(Icons.analytics_rounded),
              label: 'Dashboard',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.apps_outlined),
              activeIcon: Icon(Icons.apps_rounded),
              label: 'Features',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.folder_copy_outlined),
              activeIcon: Icon(Icons.folder_copy_rounded),
              label: 'Records',
            ),
          ],
          currentIndex: _selectedIndex,
          selectedItemColor: theme.colorScheme.surface,
          unselectedItemColor: theme.colorScheme.secondary,
          showUnselectedLabels: true,
          type: BottomNavigationBarType.fixed,
          onTap: _onItemTapped,
        ),
      ),
    );
  }
}
