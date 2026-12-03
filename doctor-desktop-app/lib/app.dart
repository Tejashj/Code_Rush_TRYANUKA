import 'package:flutter/material.dart';
import 'core/theme/clinical_theme.dart';
import 'features/shell/command_shell.dart';

class ChiguruDoctorDesktopApp extends StatelessWidget {
  const ChiguruDoctorDesktopApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Chiguru PHC Doctor Command Center',
      debugShowCheckedModeBanner: false,
      theme: ClinicalTheme.darkTheme(),
      home: const CommandShell(),
    );
  }
}
