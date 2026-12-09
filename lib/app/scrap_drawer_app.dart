import 'package:flutter/material.dart';

import 'app_shell.dart';

class ScrapDrawerApp extends StatelessWidget {
  const ScrapDrawerApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Scrap Drawer',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xff8e5f7d)),
          useMaterial3: true,
        ),
        home: const AppShell(),
      );
}
