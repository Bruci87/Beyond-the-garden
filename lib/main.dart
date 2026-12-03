import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:beyondtgarden/core/config/supabase_config.dart';
import 'package:beyondtgarden/features/estufa/view/estufa_view.dart';
import 'package:beyondtgarden/features/estufa/viewmodel/estufa_viewmodel.dart';
import 'package:beyondtgarden/features/perfil/view/perfil_view.dart';
import 'package:beyondtgarden/features/perfil/viewmodel/perfil_viewmodel.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  assert(
    SupabaseConfig.isConfigured,
    'Defina SUPABASE_URL e SUPABASE_ANON_KEY com --dart-define-from-file=supabase.env.json',
  );
  await Supabase.initialize(
    url: SupabaseConfig.url,
    anonKey: SupabaseConfig.anonKey,
  );
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => EstufaViewModel()),
        ChangeNotifierProvider(create: (_) => PerfilViewModel()),
      ],
      child: const BeyondtGardenApp(),
    ),
  );
}

class BeyondtGardenApp extends StatelessWidget {
  const BeyondtGardenApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'BeyondtGarden',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.green),
        useMaterial3: true,
      ),
      home: const MainNavigationScreen(),
    );
  }
}

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // IndexedStack mantém o estado de cada aba (ex.: edições não salvas no Perfil).
      body: IndexedStack(
        index: _selectedIndex,
        children: const [EstufaView(), PerfilView()],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.eco_outlined),
            selectedIcon: Icon(Icons.eco),
            label: 'Estufa',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Perfil',
          ),
        ],
      ),
    );
  }
}