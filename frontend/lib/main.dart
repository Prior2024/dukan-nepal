import 'package:flutter/material.dart';
import 'theme.dart';
import 'screens/role_selection.dart';  // ← Correct import

void main() {
  runApp(const DukanApp());
}

class DukanApp extends StatelessWidget {
  const DukanApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Dukan Nepal',
      theme: nepalTheme,
      home: const RoleSelectionScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}