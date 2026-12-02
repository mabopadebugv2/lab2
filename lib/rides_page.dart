import 'package:flutter/material.dart';
import 'app_state.dart';

const List<String?> _photoOptions = [
  null,
  'assets/photo.jpg',
  'assets/ysuku.jpg',
  'assets/winner.jpg',
  'assets/adv.jpg',
];

// Colors for this page only, switched by the dark mode setting
Color get _bg =>
    appState.darkMode ? const Color(0xEB1E2430) : const Color(0xE6FFFFFF);
Color get _fg => appState.darkMode ? Colors.white : Colors.black87;

class RidesPage extends StatelessWidget {
  const RidesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Rides')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          builder: (_) => const _AddBikeSheet(),
        ),
        icon: const Icon(Icons.add),
        label: const Text('Add bike'),
      ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset('assets/bg.jpg', fit: BoxFit.cover),
          ListenableBuilder(
            listenable: appState,
            builder: (context, _) {
              final bikes = appState.bikes;

              if (bikes.isEmpty) {
                return Center(
                  child: Container(
                    margin: const EdgeInsets.all(24),
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: _bg,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text(
                      'Your garage is empty.\nTap "Add bike" to add one.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: _fg),
                    ),
                  ),
                );
              }

              return ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
                itemCount: bikes.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (context, i) {
                  final bike = bikes[i];
                  final details = [
                    if (bike.brand.isNotEmpty) bike.brand,
                    if (bike.cc > 0) '${bike.cc} cc',
                    if (bike.plate.isNotEmpty) bike.plate,
                  ].join(' • ');

                  return Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: _bg,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      children: [
                        BikeImage(path: bike.image),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                bike.name,
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: _fg,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                details.isEmpty ? 'No details yet' : details,
                                style: TextStyle(
                                  fontSize: 13,
                                  color: _fg,
                                  fontStyle: details.isEmpty
                                      ? FontStyle.italic
                                      : FontStyle.normal,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: Icon(Icons.delete_outline, color: _fg),
                          onPressed: () async {
                            final ok = await askConfirm(context, 'Remove bike?',
                                'Remove ${bike.name} from your garage?');
                            if (ok) appState.removeBike(bike.id);
                          },
                        ),
                      ],
                    ),
                  );
                },
              );
            },
          ),
        ],
      ),
    );
  }
}

class _AddBikeSheet extends StatefulWidget {
  const _AddBikeSheet();

  @override
  State<_AddBikeSheet> createState() => _AddBikeSheetState();
}

class _AddBikeSheetState extends State<_AddBikeSheet> {
  final _name = TextEditingController();
  final _brand = TextEditingController();
  final _cc = TextEditingController();
  final _plate = TextEditingController();
  String? _image;
  bool _nameError = false;

  @override
  void dispose() {
    _name.dispose();
    _brand.dispose();
    _cc.dispose();
    _plate.dispose();
    super.dispose();
  }

  void _save() {
    final name = _name.text.trim();
    if (name.isEmpty) {
      setState(() => _nameError = true);
      return;
    }
    appState.addBike(Bike(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      name: name,
      brand: _brand.text.trim(),
      cc: int.tryParse(_cc.text.trim()) ?? 0,
      plate: _plate.text.trim().toUpperCase(),
      image: _image,
    ));
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 16,
        bottom: MediaQuery.of(context).viewInsets.bottom + 16,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Add a bike',
                style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 12),
            TextField(
              controller: _name,
              decoration: InputDecoration(
                labelText: 'Name *',
                errorText: _nameError ? 'Please enter a name' : null,
              ),
              onChanged: (_) {
                if (_nameError) setState(() => _nameError = false);
              },
            ),
            TextField(
              controller: _brand,
              decoration: const InputDecoration(labelText: 'Brand / model'),
            ),
            TextField(
              controller: _cc,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Engine size (cc)'),
            ),
            TextField(
              controller: _plate,
              decoration: const InputDecoration(labelText: 'Plate number'),
            ),
            const SizedBox(height: 12),
            const Text('Photo'),
            const SizedBox(height: 8),
            SizedBox(
              height: 64,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  for (final p in _photoOptions)
                    GestureDetector(
                      onTap: () => setState(() => _image = p),
                      child: Container(
                        margin: const EdgeInsets.only(right: 8),
                        padding: const EdgeInsets.all(3),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: _image == p
                                ? Theme.of(context).colorScheme.primary
                                : Colors.transparent,
                            width: 2,
                          ),
                        ),
                        child: BikeImage(
                            path: p, width: 52, height: 52, radius: 10),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: FilledButton(
                onPressed: _save,
                child: const Text('Add bike'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}