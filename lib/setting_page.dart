import 'package:flutter/material.dart';
import 'app_state.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) {
        return Scaffold(
          appBar: AppBar(title: const Text('Settings')),
          body: ListView(
            children: [
              SwitchListTile(
                secondary: const Icon(Icons.dark_mode_outlined),
                title: const Text('Dark mode'),
                value: appState.darkMode,
                onChanged: appState.setDarkMode,
              ),
              SwitchListTile(
                secondary: const Icon(Icons.straighten),
                title: const Text('Use miles'),
                subtitle: const Text('Show distances in mi instead of km'),
                value: appState.useMiles,
                onChanged: appState.setUseMiles,
              ),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.delete_outline),
                title: const Text('Clear ride history'),
                subtitle: Text('${appState.history.length} saved trips'),
                onTap: () async {
                  final ok = await askConfirm(context, 'Clear history?',
                      'This removes all saved trips.');
                  if (ok) appState.clearHistory();
                },
              ),
              ListTile(
                leading: const Icon(Icons.restore),
                title: const Text('Reset garage'),
                subtitle: const Text('Restore the default bikes'),
                onTap: () async {
                  final ok = await askConfirm(context, 'Reset garage?',
                      'Your added bikes will be removed and the default bikes restored.');
                  if (ok) appState.resetBikes();
                },
              ),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.info_outline),
                title: const Text('About RoadEZ!'),
                onTap: () => showAboutDialog(
                  context: context,
                  applicationName: 'RoadEZ!',
                  applicationVersion: '1.0.0',
                  children: const [
                    Text('Route distances, durations and ratings are approximate.'),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}