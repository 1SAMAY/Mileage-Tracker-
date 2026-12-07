import 'package:flutter/material.dart';
import 'data/database.dart';
import 'models/fuel_calculation.dart';
import 'models/trip.dart';
import 'models/vehicle.dart';
import 'screens/app_screens.dart';

void main() => runApp(const FuelTrackApp());

class FuelTrackApp extends StatefulWidget {
  const FuelTrackApp({super.key});
  @override
  State<FuelTrackApp> createState() => _FuelTrackAppState();
}

class _FuelTrackAppState extends State<FuelTrackApp> {
  bool dark = true;
  bool loaded = false;
  void toggleTheme() { setState(() => dark = !dark); db.setSetting('dark', (!dark).toString()); }
  @override void initState() { super.initState(); db.setting('dark').then((v) { if (mounted && v != null) setState(() { dark = v == 'true'; loaded = true; }); else if (mounted) setState(() => loaded = true); }); }
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'FuelTrack', debugShowCheckedModeBanner: false, themeMode: dark ? ThemeMode.dark : ThemeMode.light,
    theme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xff0878d1), brightness: Brightness.light), useMaterial3: true),
    darkTheme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xff00d5ff), brightness: Brightness.dark, surface: const Color(0xff151c27)), scaffoldBackgroundColor: const Color(0xff090d14), useMaterial3: true),
    home: !loaded ? const Scaffold(body: Center(child: CircularProgressIndicator())) : MainShell(onTheme: toggleTheme, dark: dark, key: ValueKey(dark)));
}

class MainShell extends StatefulWidget {
  const MainShell({super.key, required this.onTheme, required this.dark});
  final VoidCallback onTheme; final bool dark;
  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int index = 0;
  void refresh() => setState(() {});
  @override
  Widget build(BuildContext context) {
    final pages = [Dashboard(onOpen: (i) => setState(() => index = i)), Calculator(onSaved: refresh), History(onChanged: refresh), Vehicles(onChanged: refresh), Analytics()];
    return Scaffold(body: SafeArea(child: IndexedStack(index: index, children: pages)),
      bottomNavigationBar: NavigationBar(selectedIndex: index, onDestinationSelected: (i) => setState(() => index = i), destinations: const [
        NavigationDestination(icon: Icon(Icons.space_dashboard_outlined), selectedIcon: Icon(Icons.space_dashboard), label: 'Home'),
        NavigationDestination(icon: Icon(Icons.speed), label: 'Calculate'), NavigationDestination(icon: Icon(Icons.receipt_long), label: 'History'),
        NavigationDestination(icon: Icon(Icons.directions_car_outlined), label: 'Vehicles'), NavigationDestination(icon: Icon(Icons.insights), label: 'Insights')]),
      floatingActionButton: index == 0 ? FloatingActionButton.extended(onPressed: () => setState(() => index = 1), icon: const Icon(Icons.add), label: const Text('New calculation')) : null);
  }
}


