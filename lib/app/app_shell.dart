import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/localization/generated/app_localizations.dart';
import '../features/dashboard/presentation/home_screen.dart';
import '../features/players/presentation/players_screen.dart';
import '../features/sessions/presentation/sessions_screen.dart';
import '../features/settings/presentation/settings_screen.dart';
import 'providers.dart';

class AppShell extends ConsumerStatefulWidget {
  const AppShell({super.key});

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final settings = ref.watch(settingsProvider);
    final pages = const [
      HomeScreen(),
      SessionsScreen(),
      PlayersScreen(),
      SettingsScreen(),
    ];
    return Stack(
      children: [
        Scaffold(
          body: pages[_index],
          bottomNavigationBar: NavigationBar(
            selectedIndex: _index,
            onDestinationSelected: (value) => setState(() => _index = value),
            destinations: [
              NavigationDestination(
                icon: const Icon(Icons.home_outlined),
                label: l10n.navHome,
              ),
              NavigationDestination(
                icon: const Icon(Icons.view_list_outlined),
                label: l10n.navSessions,
              ),
              NavigationDestination(
                icon: const Icon(Icons.people_outline),
                label: l10n.navPlayers,
              ),
              NavigationDestination(
                icon: const Icon(Icons.settings_outlined),
                label: l10n.navSettings,
              ),
            ],
          ),
        ),
        if (!settings.onboardingDone)
          Material(
            color: Colors.black54,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Card(
                  margin: const EdgeInsets.all(24),
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.onboardingTitle,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 8),
                        Text(l10n.onboardingBody),
                        const SizedBox(height: 16),
                        Align(
                          alignment: AlignmentDirectional.centerEnd,
                          child: FilledButton(
                            onPressed: () => ref
                                .read(settingsProvider.notifier)
                                .completeOnboarding(),
                            child: Text(l10n.onboardingContinue),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
