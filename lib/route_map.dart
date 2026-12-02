import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';
import 'route_data.dart';

// Passed at run time with --dart-define=ORS_API_KEY=your_token
const orsApiKey = String.fromEnvironment('ORS_API_KEY');

Future<List<LatLng>> fetchRoadPath(RideRoute r) async {
  if (orsApiKey.isEmpty) {
    throw Exception('ORS_API_KEY not set (missing --dart-define)');
  }

  final coords = [
    for (final p in r.points) [p.$2, p.$1] // ORS wants [lng, lat]
  ];

  final res = await http.post(
    Uri.parse(
        'https://api.heigit.org/openrouteservice/v2/directions/driving-car/geojson'),
    headers: {
      'Authorization': orsApiKey,
      'Content-Type': 'application/json',
    },
    body: jsonEncode({
      'coordinates': coords,
      // waypoints are approximate, so let ORS snap them to any nearby road
      'radiuses': List.filled(coords.length, -1),
    }),
  );

  if (res.statusCode != 200) {
    throw Exception('ORS ${res.statusCode}: ${res.body}');
  }

  final data = jsonDecode(res.body);
  final line = data['features'][0]['geometry']['coordinates'] as List;
  return [
    for (final c in line)
      LatLng((c[1] as num).toDouble(), (c[0] as num).toDouble())
  ];
}

class RouteMap extends StatefulWidget {
  final RideRoute route;
  final double height;
  const RouteMap({super.key, required this.route, this.height = 320});

  @override
  State<RouteMap> createState() => _RouteMapState();
}

class _RouteMapState extends State<RouteMap> {
  final _mapController = MapController();
  bool _mapReady = false;
  List<LatLng>? _path;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _mapController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final p = await fetchRoadPath(widget.route);
      if (!mounted) return;
      setState(() => _path = p);
    } catch (e) {
      debugPrint('ROUTES ERROR: $e');
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        // fallback: straight lines between the waypoints
        _path = widget.route.points.map((p) => LatLng(p.$1, p.$2)).toList();
      });
    }
    WidgetsBinding.instance.addPostFrameCallback((_) => _fit());
  }

  void _fit() {
    final path = _path;
    if (!_mapReady || path == null || path.length < 2) return;
    _mapController.fitCamera(
      CameraFit.bounds(
        bounds: LatLngBounds.fromPoints(path),
        padding: const EdgeInsets.all(40),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final path = _path;
    final first = widget.route.points.first;

    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: SizedBox(
        height: widget.height,
        child: Stack(
          children: [
            FlutterMap(
              mapController: _mapController,
              options: MapOptions(
                initialCenter: LatLng(first.$1, first.$2),
                initialZoom: 8,
                onMapReady: () {
                  _mapReady = true;
                  _fit();
                },
              ),
              children: [
                TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.example.lab2',
                ),
                if (path != null)
                  PolylineLayer(
                    polylines: [
                      Polyline(
                        points: path,
                        strokeWidth: 5,
                        color: Colors.blue.shade700,
                      ),
                    ],
                  ),
                if (path != null && path.isNotEmpty)
                  MarkerLayer(
                    markers: [
                      Marker(
                        point: path.first,
                        width: 40,
                        height: 40,
                        child: const Icon(Icons.location_on,
                            color: Colors.green, size: 40),
                      ),
                      Marker(
                        point: path.last,
                        width: 40,
                        height: 40,
                        child: const Icon(Icons.location_on,
                            color: Colors.red, size: 40),
                      ),
                    ],
                  ),
                RichAttributionWidget(
                  attributions: [
                    TextSourceAttribution('© OpenStreetMap contributors'),
                  ],
                ),
              ],
            ),
            if (path == null)
              const Center(child: CircularProgressIndicator()),
            if (_error != null)
              Positioned(
                left: 8,
                right: 8,
                top: 8,
                child: Container(
                  padding: const EdgeInsets.all(6),
                  color: Colors.black54,
                  child: const Text(
                    'Could not load road route, showing approximate path',
                    style: TextStyle(color: Colors.white, fontSize: 12),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}