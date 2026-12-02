import 'dart:math';
import 'package:flutter/material.dart';
import 'route_data.dart';
import 'route_map.dart';
import 'app_state.dart';
import 'navigation_page.dart';


// ---------- Phase 2: choose the route ----------
class RoutePage extends StatefulWidget {
  final String vehicle;
  final String? image;
  const RoutePage({super.key, required this.vehicle, this.image});

  @override
  State<RoutePage> createState() => _RoutePageState();
}

class _RoutePageState extends State<RoutePage> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final q = _query.toLowerCase();
    final filtered = routes
        .where((r) =>
    r.name.toLowerCase().contains(q) ||
        r.start.toLowerCase().contains(q) ||
        r.end.toLowerCase().contains(q))
        .toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Choose your route')),
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset('assets/bg.jpg', fit: BoxFit.cover),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  // Selected ride at the top
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: cardColor(context),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      children: [
                        BikeImage(path: widget.image),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Your ride',
                                  style: TextStyle(fontSize: 12)),
                              Text(
                                widget.vehicle,
                                style: const TextStyle(
                                    fontSize: 22, fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Search bar
                  TextField(
                    onChanged: (v) => setState(() => _query = v),
                    decoration: InputDecoration(
                      hintText: 'Search route, start or destination',
                      prefixIcon: const Icon(Icons.search),
                      filled: true,
                      fillColor: cardColor(context),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Route boxes
                  Expanded(
                    child: filtered.isEmpty
                        ? const Center(
                      child: Text(
                        'No routes found',
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            shadows: [
                              Shadow(color: Colors.black, blurRadius: 6)
                            ]),
                      ),
                    )
                        : ListView.separated(
                      itemCount: filtered.length,
                      separatorBuilder: (_, __) =>
                      const SizedBox(height: 12),
                      itemBuilder: (context, i) => RouteCard(
                        route: filtered[i],
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => RouteDetailPage(
                                route: filtered[i],
                                vehicle: widget.vehicle,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class RouteCard extends StatelessWidget {
  final RideRoute route;
  final VoidCallback onTap;
  const RouteCard({super.key, required this.route, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: cardColor(context),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            RouteThumbnail(points: route.points, size: 90),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(route.name,
                      style: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text('${route.start} → ${route.end}',
                      style: const TextStyle(fontSize: 12)),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.star, color: Colors.amber, size: 16),
                      Text(' ${route.rating}'),
                      const SizedBox(width: 12),
                      Text(formatDistance(route.distanceKm)),
                    ],
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right),
          ],
        ),
      ),
    );
  }
}

// ---------- Route detail ----------
class RouteDetailPage extends StatelessWidget {
  final RideRoute route;
  final String vehicle;
  const RouteDetailPage(
      {super.key, required this.route, required this.vehicle});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(route.name)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Map with the road route
            SizedBox(
              width: double.infinity,
              child: RouteMap(route: route),
            ),
            const SizedBox(height: 16),
            Text(route.name,
                style:
                const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text('${route.start} → ${route.end}'),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _stat(Icons.straighten, 'Distance',
                    formatDistance(route.distanceKm)),
                _stat(Icons.schedule, 'Duration', route.duration),
                _stat(Icons.star, 'Rating', '${route.rating}'),
              ],
            ),
            const SizedBox(height: 16),
            Text(route.description, style: const TextStyle(fontSize: 16)),
            const SizedBox(height: 8),
            Text('Riding: $vehicle',
                style: const TextStyle(fontStyle: FontStyle.italic)),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: FilledButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          NavigationPage(route: route, vehicle: vehicle),
                    ),
                  );
                },
                child: const Text('Choose this route',
                    style: TextStyle(fontSize: 18)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _stat(IconData icon, String label, String value) {
    return Column(
      children: [
        Icon(icon, size: 28),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(fontSize: 12)),
        Text(value,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
      ],
    );
  }
}

// ---------- Zoomed-out route icon ----------
class RouteThumbnail extends StatelessWidget {
  final List<(double, double)> points;
  final double size;
  const RouteThumbnail({super.key, required this.points, required this.size});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: size,
        height: size,
        color: const Color(0xFFE3EDDD),
        child: CustomPaint(painter: _RoutePainter(points)),
      ),
    );
  }
}

class _RoutePainter extends CustomPainter {
  final List<(double, double)> points;
  _RoutePainter(this.points);

  @override
  void paint(Canvas canvas, Size size) {
    if (points.length < 2) return;

    final lats = points.map((p) => p.$1);
    final lngs = points.map((p) => p.$2);
    final minLat = lats.reduce(min), maxLat = lats.reduce(max);
    final minLng = lngs.reduce(min), maxLng = lngs.reduce(max);

    final kx = cos(((minLat + maxLat) / 2) * pi / 180);
    final w = max((maxLng - minLng) * kx, 0.0001);
    final h = max(maxLat - minLat, 0.0001);

    final pad = size.width * 0.15;
    final scale = min((size.width - 2 * pad) / w, (size.height - 2 * pad) / h);
    final offX = (size.width - w * scale) / 2;
    final offY = (size.height - h * scale) / 2;

    Offset toPt((double, double) p) => Offset(
      offX + (p.$2 - minLng) * kx * scale,
      offY + (maxLat - p.$1) * scale,
    );

    final path = Path()..moveTo(toPt(points.first).dx, toPt(points.first).dy);
    for (final p in points.skip(1)) {
      final o = toPt(p);
      path.lineTo(o.dx, o.dy);
    }

    final outline = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.07
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final line = Paint()
      ..color = Colors.blue.shade700
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.035
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(path, outline);
    canvas.drawPath(path, line);

    final r = size.width * 0.045;
    canvas.drawCircle(toPt(points.first), r, Paint()..color = Colors.green);
    canvas.drawCircle(toPt(points.last), r, Paint()..color = Colors.red);
  }

  @override
  bool shouldRepaint(covariant _RoutePainter old) => old.points != points;
}