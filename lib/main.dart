import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';
import 'providers/prepare_emergency_provider.dart';
import 'providers/sos_provider.dart';
import 'repository/safe_assist_repository.dart';
import 'screens/contacts_screen.dart';
import 'screens/home_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/setup_screen.dart';
import 'services/location_service.dart';
import 'services/siren_service.dart';
import 'theme/app_colors.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final repository = SafeAssistRepository();
  await repository.initialize();

  final locationService = LocationService();
  final sirenService = SirenService();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: repository),
        ChangeNotifierProvider(
          create: (_) => SosProvider(
            repo: repository,
            locationService: locationService,
            sirenService: sirenService,
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => PrepareEmergencyProvider(repo: repository),
        ),
      ],
      child: const SafeAssistApp(),
    ),
  );
}

class SafeAssistApp extends StatelessWidget {
  const SafeAssistApp({super.key});

  @override
  Widget build(BuildContext context) {
    final hasCompletedSetup = context.select<SafeAssistRepository, bool>(
      (r) => r.appSettings.hasCompletedSetup,
    );
    final themeMode = context.select<SafeAssistRepository, ThemeMode>(
      (r) => r.themeMode,
    );

    return MaterialApp(
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeMode,
      title: 'SafeAssist',
      debugShowCheckedModeBanner: false,
      home: hasCompletedSetup ? const MainShellScreen() : const SetupScreen(),
    );
  }
}

class MainShellScreen extends StatefulWidget {
  const MainShellScreen({super.key});

  @override
  State<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends State<MainShellScreen> {
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final repo = context.read<SafeAssistRepository>();
      if (!repo.appSettings.hasRequestedInitialPermissions) {
        await [Permission.location, Permission.notification].request();
        await repo.setHasRequestedInitialPermissions(true);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final pages = [
      HomeScreen(
        onOpenContactsTab: () => setState(() => _selectedIndex = 1),
      ),
      const ContactsScreen(),
      const ProfileScreen(),
      const SettingsScreen(),
    ];

    return Scaffold(
      body: IndexedStack(index: _selectedIndex, children: pages),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(color: p.borderSubtle, width: 1.5),
          ),
        ),
        child: NavigationBar(
          selectedIndex: _selectedIndex,
          onDestinationSelected: (idx) => setState(() => _selectedIndex = idx),
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home_rounded),
              label: 'Home',
            ),
            NavigationDestination(
              icon: Icon(Icons.call_outlined),
              selectedIcon: Icon(Icons.call_rounded),
              label: 'Contacts',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline_rounded),
              selectedIcon: Icon(Icons.person_rounded),
              label: 'My Info',
            ),
            NavigationDestination(
              icon: Icon(Icons.settings_outlined),
              selectedIcon: Icon(Icons.settings_rounded),
              label: 'Settings',
            ),
          ],
        ),
      ),
    );
  }
}