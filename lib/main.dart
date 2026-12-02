import 'dart:async';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'app_state.dart';
import 'history_page.dart';
import 'rides_page.dart';
import 'route_pages.dart';
import 'setting_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await appState.load();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) {
        return MaterialApp(
          title: 'RoadEZ!',
          theme: ThemeData(
            colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
            useMaterial3: true,
          ),
          darkTheme: ThemeData(
            colorScheme: ColorScheme.fromSeed(
              seedColor: Colors.blue,
              brightness: Brightness.dark,
            ),
            useMaterial3: true,
          ),
          themeMode: appState.darkMode ? ThemeMode.dark : ThemeMode.light,
          home: const MainShell(),
        );
      },
    );
  }
}

// ---------- Bottom navigation ----------
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  final _pages = const [
    HomePage(),
    RidesPage(),
    HistoryPage(),
    SettingsPage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _index, children: _pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.two_wheeler_outlined),
            selectedIcon: Icon(Icons.two_wheeler),
            label: 'Rides',
          ),
          NavigationDestination(
            icon: Icon(Icons.history),
            selectedIcon: Icon(Icons.history_toggle_off),
            label: 'History',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings),
            label: 'Settings',
          ),
        ],
      ),
    );
  }
}

// ---------- Home ----------
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('RoadEZ!')),
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Background
          Image.asset(
            'assets/bg.jpg',
            fit: BoxFit.cover,
          ),

          // Content on top
          SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  // Frosted glass header
                  ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.25),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.4),
                          ),
                        ),
                        child: DefaultTextStyle.merge(
                          style: const TextStyle(color: Colors.black87),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: const [
                              Text(
                                'RoadEZ!',
                                style: TextStyle(fontSize: 50),
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(Icons.wb_sunny,
                                          color: Colors.orange, size: 28),
                                      SizedBox(width: 6),
                                      Text('32°C',
                                          style: TextStyle(fontSize: 20)),
                                    ],
                                  ),
                                  SizedBox(height: 4),
                                  LiveDateTime(),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  const Text(
                    'Welcome to your personalized road trip!',
                    style: TextStyle(
                      fontFamily: 'Pacifico',
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      fontStyle: FontStyle.italic,
                      color: Colors.white,
                      letterSpacing: 2,
                      shadows: [
                        Shadow(
                            color: Colors.black,
                            blurRadius: 6,
                            offset: Offset(2, 2)),
                      ],
                    ),
                  ),

                  const SizedBox(height: 40),

                  // Swipeable bike picker + GO button
                  const VehiclePicker(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class VehiclePicker extends StatefulWidget {
  const VehiclePicker({super.key});

  @override
  State<VehiclePicker> createState() => _VehiclePickerState();
}

class _VehiclePickerState extends State<VehiclePicker> {
  final _controller = PageController(viewportFraction: 0.8);
  int _current = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) {
        final bikes = appState.bikes;

        if (bikes.isEmpty) {
          return Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: cardColor(context),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Text(
              'Your garage is empty.\nAdd a bike in the Rides tab to start planning.',
              textAlign: TextAlign.center,
            ),
          );
        }

        // a bike was removed while we were on a later page
        if (_current >= bikes.length) {
          _current = bikes.length - 1;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (_controller.hasClients) _controller.jumpToPage(_current);
          });
        }

        return Column(
          children: [
            const Text(
              'Choose your ride',
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: Colors.white,
                shadows: [
                  Shadow(
                      color: Colors.black,
                      blurRadius: 6,
                      offset: Offset(2, 2)),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Swipeable pictures
            SizedBox(
              height: 260,
              child: PageView.builder(
                controller: _controller,
                itemCount: bikes.length,
                onPageChanged: (i) => setState(() => _current = i),
                itemBuilder: (context, i) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: BikeImage(
                      path: bikes[i].image,
                      width: double.infinity,
                      height: 260,
                      radius: 24,
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 12),

            // Bike name
            Text(
              bikes[_current].name,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w600,
                color: Colors.white,
                shadows: [
                  Shadow(
                      color: Colors.black,
                      blurRadius: 6,
                      offset: Offset(2, 2)),
                ],
              ),
            ),
            const SizedBox(height: 8),

            // Dots
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(bikes.length, (i) {
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  width: i == _current ? 20 : 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: i == _current ? Colors.white : Colors.white54,
                    borderRadius: BorderRadius.circular(4),
                  ),
                );
              }),
            ),
            const SizedBox(height: 24),

            // Go button
            SizedBox(
              width: 200,
              height: 50,
              child: FilledButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => RoutePage(
                        vehicle: bikes[_current].name,
                        image: bikes[_current].image,
                      ),
                    ),
                  );
                },
                child: const Text('GO', style: TextStyle(fontSize: 20)),
              ),
            ),
          ],
        );
      },
    );
  }
}

class LiveDateTime extends StatefulWidget {
  const LiveDateTime({super.key});

  @override
  State<LiveDateTime> createState() => _LiveDateTimeState();
}

class _LiveDateTimeState extends State<LiveDateTime> {
  late DateTime _now;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _now = DateTime.now().toUtc().add(const Duration(hours: 8));
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      setState(
              () => _now = DateTime.now().toUtc().add(const Duration(hours: 8)));
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(
          DateFormat('EEE, d MMM yyyy').format(_now),
          style: const TextStyle(fontSize: 14),
        ),
        Text(
          DateFormat('hh:mm:ss a').format(_now),
          style: const TextStyle(fontSize: 14),
        ),
      ],
    );
  }
}