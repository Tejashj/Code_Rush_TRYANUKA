import 'package:chiguru_shared/chiguru_shared.dart';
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
      theme: ChiguruTheme.lightTheme,
      darkTheme: ClinicalTheme.darkTheme(),
      themeMode: ThemeMode.dark,
      home: const CommandShell(),
    );
  }
}
