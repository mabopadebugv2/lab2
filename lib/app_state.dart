import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'route_data.dart';

class Bike {
  final String id;
  final String name;
  final String brand;
  final int cc;
  final String plate;
  final String? image; // asset path, null = no photo

  const Bike({
    required this.id,
    required this.name,
    this.brand = '',
    this.cc = 0,
    this.plate = '',
    this.image,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'brand': brand,
    'cc': cc,
    'plate': plate,
    'image': image,
  };

  factory Bike.fromJson(Map<String, dynamic> j) => Bike(
    id: j['id'] as String,
    name: j['name'] as String,
    brand: (j['brand'] ?? '') as String,
    cc: (j['cc'] ?? 0) as int,
    plate: (j['plate'] ?? '') as String,
    image: j['image'] as String?,
  );
}

class HistoryEntry {
  final String routeName, start, end, duration, vehicle;
  final double distanceKm, rating;
  final DateTime date;

  const HistoryEntry({
    required this.routeName,
    required this.start,
    required this.end,
    required this.duration,
    required this.vehicle,
    required this.distanceKm,
    required this.rating,
    required this.date,
  });

  Map<String, dynamic> toJson() => {
    'routeName': routeName,
    'start': start,
    'end': end,
    'duration': duration,
    'vehicle': vehicle,
    'distanceKm': distanceKm,
    'rating': rating,
    'date': date.toIso8601String(),
  };

  factory HistoryEntry.fromJson(Map<String, dynamic> j) => HistoryEntry(
    routeName: j['routeName'] as String,
    start: j['start'] as String,
    end: j['end'] as String,
    duration: j['duration'] as String,
    vehicle: j['vehicle'] as String,
    distanceKm: (j['distanceKm'] as num).toDouble(),
    rating: (j['rating'] as num).toDouble(),
    date: DateTime.parse(j['date'] as String),
  );
}

const _defaultBikes = [
  Bike(id: 'd1', name: 'NazaBlade', image: 'assets/photo.jpg'),
  Bike(id: 'd2', name: 'Ysuku', image: 'assets/ysuku.jpg'),
  Bike(id: 'd3', name: 'RsxWinner', image: 'assets/winner.jpg'),
  Bike(id: 'd4', name: 'ADV', image: 'assets/adv.jpg'),
];

class AppState extends ChangeNotifier {
  SharedPreferences? _prefs;
  List<Bike> bikes = [];
  List<HistoryEntry> history = []; // newest first
  bool darkMode = false;
  bool useMiles = false;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    _prefs = prefs;
    darkMode = prefs.getBool('darkMode') ?? false;
    useMiles = prefs.getBool('useMiles') ?? false;

    try {
      final b = prefs.getString('bikes');
      bikes = b == null
          ? List.of(_defaultBikes)
          : [
        for (final e in jsonDecode(b) as List)
          Bike.fromJson(e as Map<String, dynamic>)
      ];
    } catch (_) {
      bikes = List.of(_defaultBikes);
    }

    try {
      final h = prefs.getString('history');
      history = h == null
          ? []
          : [
        for (final e in jsonDecode(h) as List)
          HistoryEntry.fromJson(e as Map<String, dynamic>)
      ];
    } catch (_) {
      history = [];
    }
  }

  void _save() {
    final p = _prefs;
    if (p == null) return;
    p.setString('bikes', jsonEncode(bikes.map((b) => b.toJson()).toList()));
    p.setString(
        'history', jsonEncode(history.map((h) => h.toJson()).toList()));
    p.setBool('darkMode', darkMode);
    p.setBool('useMiles', useMiles);
  }

  void _commit() {
    _save();
    notifyListeners();
  }

  void addBike(Bike b) {
    bikes.add(b);
    _commit();
  }

  void removeBike(String id) {
    bikes.removeWhere((b) => b.id == id);
    _commit();
  }

  void resetBikes() {
    bikes = List.of(_defaultBikes);
    _commit();
  }

  void addHistory(RideRoute r, String vehicle) {
    history.insert(
      0,
      HistoryEntry(
        routeName: r.name,
        start: r.start,
        end: r.end,
        duration: r.duration,
        vehicle: vehicle,
        distanceKm: r.distanceKm,
        rating: r.rating,
        date: DateTime.now(),
      ),
    );
    _commit();
  }

  void removeHistory(HistoryEntry e) {
    history.remove(e);
    _commit();
  }

  void clearHistory() {
    history.clear();
    _commit();
  }

  void setDarkMode(bool v) {
    darkMode = v;
    _commit();
  }

  void setUseMiles(bool v) {
    useMiles = v;
    _commit();
  }
}

final appState = AppState();

// ---------- helpers ----------
String formatDistance(double km) => appState.useMiles
    ? '${(km * 0.621371).toStringAsFixed(0)} mi'
    : '${km.toStringAsFixed(0)} km';

Color cardColor(BuildContext context) =>
    Theme.of(context).colorScheme.surface.withValues(alpha: 0.9);
class AppCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry? margin;
  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(10),
    this.margin,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      margin: margin,
      padding: padding,
      decoration: BoxDecoration(
        color: scheme.surface.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(16),
      ),
      child: DefaultTextStyle.merge(
        style: TextStyle(color: scheme.onSurface),
        child: IconTheme.merge(
          data: IconThemeData(color: scheme.onSurface),
          child: child,
        ),
      ),
    );
  }
}

Future<bool> askConfirm(BuildContext context, String title, String body) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title),
      content: Text(body),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel')),
        FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Confirm')),
      ],
    ),
  );
  return ok == true;
}

class BikeImage extends StatelessWidget {
  final String? path;
  final double width;
  final double height;
  final double radius;
  const BikeImage({
    super.key,
    this.path,
    this.width = 70,
    this.height = 70,
    this.radius = 12,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: path == null
          ? Container(
        width: width,
        height: height,
        color: Colors.blueGrey.shade100,
        child: const Icon(Icons.two_wheeler,
            size: 32, color: Colors.blueGrey),
      )
          : Image.asset(path!, width: width, height: height, fit: BoxFit.cover),
    );
  }
}