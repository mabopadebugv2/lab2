import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'app_state.dart';
import 'route_data.dart';
import 'route_map.dart'; // fetchRoadPath

class NavigationPage extends StatefulWidget {
  final RideRoute route;
  final String vehicle;
  const NavigationPage({super.key, required this.route, required this.vehicle});

  @override
  State<NavigationPage> createState() => _NavigationPageState();
}

class _NavigationPageState extends State<NavigationPage> {
  static const _baseKmh = 60.0; // simulated riding speed
  final _map = MapController();
  final _dist = const Distance();
  Timer? _timer;

  bool _mapReady = false;
  List<LatLng>? _path;
  List<double> _cum = []; // cumulative metres along the path
  double _total = 0;
  double _travelled = 0;
  int _seg = 0;

  bool _running = true;
  bool _follow = true;
  bool _finished = false;
  int _multiplier = 50;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _map.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    List<LatLng> path;
    try {
      path = await fetchRoadPath(widget.route);
    } catch (e) {
      debugPrint('NAV ROUTE ERROR: $e');
      _error = 'Could not load road route, using approximate path';
      path = widget.route.points.map((p) => LatLng(p.$1, p.$2)).toList();
    }
    if (!mounted) return;

    final cum = <double>[0];
    for (var i = 1; i < path.length; i++) {
      cum.add(cum.last + _dist(path[i - 1], path[i]));
    }

    setState(() {
      _path = path;
      _cum = cum;
      _total = cum.last;
    });

    _timer = Timer.periodic(const Duration(milliseconds: 200), (_) => _tick());
  }

  void _tick() {
    if (!_running || _finished || _path == null || !mounted) return;

    final step = (_baseKmh * 1000 / 3600) * 0.2 * _multiplier;
    _travelled = min(_total, _travelled + step);
    while (_seg < _path!.length - 2 && _cum[_seg + 1] <= _travelled) {
      _seg++;
    }
    setState(() {});

    if (_follow && _mapReady) {
      _map.move(_pos, _map.camera.zoom);
    }
    if (_travelled >= _total) _arrive();
  }

  LatLng get _pos {
    final p = _path!;
    if (_seg >= p.length - 1) return p.last;
    final segLen = _cum[_seg + 1] - _cum[_seg];
    final t = segLen <= 0
        ? 0.0
        : ((_travelled - _cum[_seg]) / segLen).clamp(0.0, 1.0);
    final a = p[_seg], b = p[_seg + 1];
    return LatLng(
      a.latitude + (b.latitude - a.latitude) * t,
      a.longitude + (b.longitude - a.longitude) * t,
    );
  }

  double get _bearingRad {
    final p = _path!;
    if (_seg >= p.length - 1) return 0;
    return _dist.bearing(p[_seg], p[_seg + 1]) * pi / 180;
  }

  void _toggleFollow() {
    setState(() => _follow = !_follow);
    if (!_mapReady || _path == null) return;
    if (_follow) {
      _map.move(_pos, 13);
    } else {
      _map.fitCamera(CameraFit.bounds(
        bounds: LatLngBounds.fromPoints(_path!),
        padding: const EdgeInsets.all(40),
      ));
    }
  }

  Future<void> _arrive() async {
    if (_finished) return;
    _finished = true;
    _timer?.cancel();
    appState.addHistory(widget.route, widget.vehicle);
    if (!mounted) return;
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: const Text('You have arrived!'),
        content: Text(
            '${widget.route.name} is complete.\nThe trip was saved to History.'),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Done'),
          ),
        ],
      ),
    );
    if (mounted) Navigator.popUntil(context, (r) => r.isFirst);
  }

  Future<void> _endTrip() async {
    if (_finished) {
      Navigator.popUntil(context, (r) => r.isFirst);
      return;
    }
    final ok = await askConfirm(context, 'End navigation?',
        'The trip will not be saved to History.');
    if (ok && mounted) Navigator.popUntil(context, (r) => r.isFirst);
  }

  // ---------- formatting ----------
  String _fmtKm(double km) => appState.useMiles
      ? '${(km * 0.621371).toStringAsFixed(1)} mi'
      : '${km.toStringAsFixed(1)} km';

  String _fmtSpeed() => appState.useMiles
      ? '${(_baseKmh * 0.621371).toStringAsFixed(0)} mph'
      : '${_baseKmh.toStringAsFixed(0)} km/h';

  String _fmtDuration(double secs) {
    final m = (secs / 60).round();
    final h = m ~/ 60;
    final mm = m % 60;
    return h > 0 ? '$h h $mm min' : '$mm min';
  }

  // ---------- UI ----------
  @override
  Widget build(BuildContext context) {
    final path = _path;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _endTrip();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.route.name),
          leading: IconButton(
            icon: const Icon(Icons.close),
            onPressed: _endTrip,
          ),
        ),
        body: path == null
            ? const Center(child: CircularProgressIndicator())
            : Column(
          children: [
            Expanded(child: _buildMap(path)),
            _buildPanel(context),
          ],
        ),
      ),
    );
  }

  Widget _buildMap(List<LatLng> path) {
    final pos = _pos;
    final done = [...path.sublist(0, _seg + 1), pos];
    final left = [pos, ...path.sublist(min(_seg + 1, path.length - 1))];

    return Stack(
      children: [
        FlutterMap(
          mapController: _map,
          options: MapOptions(
            initialCenter: path.first,
            initialZoom: 13,
            onMapReady: () => _mapReady = true,
          ),
          children: [
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'com.example.lab2',
            ),
            PolylineLayer(
              polylines: [
                Polyline(points: done, strokeWidth: 6, color: Colors.grey),
                Polyline(
                    points: left,
                    strokeWidth: 6,
                    color: Colors.blue.shade700),
              ],
            ),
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
                  child: const Icon(Icons.flag, color: Colors.red, size: 36),
                ),
                Marker(
                  point: pos,
                  width: 44,
                  height: 44,
                  child: Transform.rotate(
                    angle: _bearingRad,
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.blue.shade700,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 3),
                      ),
                      child: const Icon(Icons.navigation,
                          color: Colors.white, size: 24),
                    ),
                  ),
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
        Positioned(
          left: 12,
          right: 12,
          top: 12,
          child: Material(
            elevation: 3,
            borderRadius: BorderRadius.circular(12),
            color: Theme.of(context).colorScheme.surface,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: Row(
                children: [
                  const Icon(Icons.flag, color: Colors.red),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'To ${widget.route.end}',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                  ),
                  Text(
                    widget.vehicle,
                    style: TextStyle(
                        color: Theme.of(context).colorScheme.onSurface),
                  ),
                ],
              ),
            ),
          ),
        ),
        if (_error != null)
          Positioned(
            left: 12,
            right: 12,
            top: 70,
            child: Container(
              padding: const EdgeInsets.all(6),
              color: Colors.black54,
              child: Text(_error!,
                  style: const TextStyle(color: Colors.white, fontSize: 12)),
            ),
          ),
      ],
    );
  }

  Widget _buildPanel(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final remainingM = max(0.0, _total - _travelled);
    final secsLeft = remainingM / (_baseKmh * 1000 / 3600);
    final progress = _total == 0 ? 0.0 : _travelled / _total;

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        boxShadow: const [BoxShadow(blurRadius: 8, color: Colors.black26)],
      ),
      child: SafeArea(
        top: false,
        child: DefaultTextStyle.merge(
          style: TextStyle(color: scheme.onSurface),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              LinearProgressIndicator(
                value: progress,
                minHeight: 8,
                borderRadius: BorderRadius.circular(4),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _stat('Remaining', _fmtKm(remainingM / 1000)),
                  _stat('Time left', _fmtDuration(secsLeft)),
                  _stat('Speed', _fmtSpeed()),
                ],
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  const Text('Sim speed'),
                  for (final m in const [1, 10, 50, 200])
                    ChoiceChip(
                      label: Text('×$m'),
                      selected: _multiplier == m,
                      onSelected: (_) => setState(() => _multiplier = m),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: FilledButton.tonalIcon(
                      onPressed: () => setState(() => _running = !_running),
                      icon: Icon(_running ? Icons.pause : Icons.play_arrow),
                      label: Text(_running ? 'Pause' : 'Resume'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _toggleFollow,
                      icon: Icon(_follow ? Icons.zoom_out_map : Icons.my_location),
                      label: Text(_follow ? 'Overview' : 'Follow'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                          backgroundColor: Colors.red.shade600),
                      onPressed: _endTrip,
                      icon: const Icon(Icons.stop),
                      label: const Text('End'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _stat(String label, String value) {
    return Column(
      children: [
        Text(label, style: const TextStyle(fontSize: 12)),
        const SizedBox(height: 2),
        Text(value,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
      ],
    );
  }
}