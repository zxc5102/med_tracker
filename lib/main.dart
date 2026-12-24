import 'package:flutter/material.dart';
import 'screens/today_screen.dart';
import 'screens/meds_screen.dart';

void main() => runApp(const MedApp());

class MedApp extends StatelessWidget {
  const MedApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Трекер лекарств',
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.teal),
      home: const Root(),
    );
  }
}

class Root extends StatefulWidget {
  const Root({super.key});
  @override
  State<Root> createState() => _RootState();
}

class _RootState extends State<Root> {
  int _idx = 0;
  final _pages = const [TodayScreen(), MedsScreen()];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_idx],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _idx,
        onDestinationSelected: (i) => setState(() => _idx = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.today), label: 'Сегодня'),
          NavigationDestination(icon: Icon(Icons.medication), label: 'Лекарства'),
        ],
      ),
    );
  }
}