import os

file_path = 'lib/main.dart'
with open(file_path, 'r', encoding='utf-8') as f:
    content = f.read()

# Add imports
imports = '''
import 'package:easy_localization/easy_localization.dart';
'''
content = content.replace('import \'package:flutter/material.dart\';', 'import \'package:flutter/material.dart\';\n' + imports)

# Add EasyLocalization initialization
init_block = '''
  await EasyLocalization.ensureInitialized();
'''
content = content.replace('await MedMeshIntegrationService.instance.initialize();', 'await MedMeshIntegrationService.instance.initialize();\n' + init_block)

# Wrap runApp
app_run = '''  runApp(
    EasyLocalization(
      supportedLocales: const [
        Locale('en'),
        Locale('hi'),
        Locale('kn'),
      ],
      path: 'assets/translations',
      fallbackLocale: const Locale('en'),
      child: const ProviderScope(
        child: ChiguruApp(),
      ),
    ),
  );'''
content = content.replace('''  runApp(
    const ProviderScope(
      child: ChiguruApp(),
    ),
  );''', app_run)

# Add localization delegates to MaterialApp
material_app = '''      child: MaterialApp(
        title: 'Chiguru',
        localizationsDelegates: context.localizationDelegates,
        supportedLocales: context.supportedLocales,
        locale: context.locale,
        debugShowCheckedModeBanner: false,'''
content = content.replace('''      child: MaterialApp(
        title: 'Chiguru',
        debugShowCheckedModeBanner: false,''', material_app)

with open(file_path, 'w', encoding='utf-8') as f:
    f.write(content)

print('Updated main.dart')
