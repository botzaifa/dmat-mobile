import 'package:material_ui/material_ui.dart';

import 'services/storage_service.dart';
import 'theme/app_theme.dart';
import 'ui/screens/splash_screen.dart';
import 'ui/shell/app_shell.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const DmatBootstrapApp());
}

class DmatBootstrapApp extends StatefulWidget {
  const DmatBootstrapApp({super.key});

  @override
  State<DmatBootstrapApp> createState() => _DmatBootstrapAppState();
}

class _DmatBootstrapAppState extends State<DmatBootstrapApp> {
  StorageService? _storage;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    final results = await Future.wait([
      StorageService.init(),
      Future<void>.delayed(const Duration(milliseconds: 950)),
    ]);
    if (!mounted) return;
    setState(() {
      _storage = results.first as StorageService;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'dMAT Practice',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      home: AnimatedSwitcher(
        duration: const Duration(milliseconds: 360),
        switchInCurve: Curves.easeOut,
        switchOutCurve: Curves.easeIn,
        child: _storage == null
            ? const SplashScreen(key: ValueKey('splash'))
            : AppShell(key: const ValueKey('shell'), storage: _storage!),
      ),
    );
  }
}

class DmatPracticeApp extends StatelessWidget {
  const DmatPracticeApp({super.key, required this.storage});
  final StorageService storage;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'dMAT Practice',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      home: AppShell(storage: storage),
    );
  }
}
